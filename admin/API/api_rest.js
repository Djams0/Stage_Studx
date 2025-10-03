const express = require('express');
const mysql = require('mysql2');
const jwt = require('jsonwebtoken');
const bodyParser = require('body-parser');
const app = express();
const cors = require('cors');
const bcrypt = require('bcryptjs');

app.use(cors());
app.use(bodyParser.json());

// Configurer la connexion MySQL
const db = mysql.createConnection({
  host: 'localhost',
  user: 'root',
  password: '',
  database: 'studx',
});

db.connect(err => {
  if (err) throw err;
  console.log('Connecté à la base de données MySQL');
});

// Middleware pour authentification avec JWT
const authenticateToken = (req, res, next) => {
    const token = req.headers['authorization']?.split(' ')[1];
    if (!token) {
        console.log('Aucun token trouvé dans les en-têtes');
        return res.sendStatus(401); // Unauthorized
    }

    jwt.verify(token, 'SECRET_KEY', (err, user) => {
        if (err) {
        console.log('Erreur de vérification du token :', err.message);
        return res.sendStatus(403); // Forbidden
        }
        console.log('Token validé :', user);
        req.user = user;
        next();
    });
};


// ====== ROUTES ======

// Inscription utilisateur
app.post('/register', async (req, res) => {
  const { email, password, role } = req.body;
  const hashedPassword = await bcrypt.hash(password, 10);
  db.query(
    'INSERT INTO users (email, password, role) VALUES (?, ?, ?)',
    [email, hashedPassword, role],
    (err, result) => {
      if (err) return res.status(500).send(err);
      res.status(201).send('Utilisateur créé');
    }
  );
});


// Connexion utilisateur
app.post('/login', (req, res) => {
  const { email, password } = req.body;

  db.query('SELECT ID, user_login, user_pass, user_email, display_name FROM wp_users WHERE user_email = ?', [email], (err, results) => {
      if (err) {
          console.error("Erreur SQL :", err);
          return res.status(500).send({ error: "Erreur serveur" });
      }

      if (results.length === 0) {
          return res.status(401).send("Email ou mot de passe incorrect");
      }

      const user = results[0];
      const storedPassword = user.user_pass;

      // Vérification du mot de passe avec bcryptjs
      if (!bcrypt.compareSync(password, storedPassword)) { // ✅ Utilisation de bcryptjs
          return res.status(401).send("Email ou mot de passe incorrect");
      }

      // Génération du token JWT
      const token = jwt.sign({ user_id: user.ID, username: user.user_login }, 'SECRET_KEY', { expiresIn: '1h' });

      res.json({ token, user: { id: user.ID, email: user.user_email, display_name: user.display_name } });
  });
});
  
// Récupérer les profils de l'utilisateur connecté
app.get('/profiles', authenticateToken, (req, res) => {
  const userId = req.user.user_id;
  db.query('SELECT * FROM profiles WHERE user_id = ?', [userId], (err, results) => {
    if (err) return res.status(500).send(err);
    res.json(results);
  });
});

app.get('/profiles/:id', authenticateToken, (req, res) => {
  const profileId = req.params.id;
  console.log("Requête reçue pour le profil ID:", profileId);

  db.query('SELECT * FROM profiles WHERE profile_id = ?', [profileId], (err, results) => {
    if (err) {
      console.error("Erreur SQL :", err);
      return res.status(500).send({ error: "Erreur serveur" });
    }
    if (results.length === 0) {
      console.log("Aucun profil trouvé pour l'ID:", profileId);
      return res.status(404).json({ error: 'Profil non trouvé' });
    }

    console.log("Profil trouvé :", results[0]);
    res.json(results[0]);
  });
});

// Sélectionner un profil
app.post('/select-profile', authenticateToken, (req, res) => {
  const { profile_id } = req.body;
  db.query(
    'UPDATE profiles SET connected = 1 WHERE profile_id = ?',
    [profile_id],
    (err, result) => {
      if (err) return res.status(500).send(err);
      res.send('Profil sélectionné');
    }
  );
});

app.put('/profiles/:profile_id', authenticateToken, (req, res) => {
  const { profile_id } = req.params;
  const { profile_name, profile_image } = req.body;
  const userId = req.user.user_id; // Récupérer l'utilisateur connecté

  // Récupérer les valeurs actuelles du profil
  db.query(
      'SELECT profile_name, profile_image FROM profiles WHERE profile_id = ? AND user_id = ?',
      [profile_id, userId],
      (err, results) => {
          if (err) return res.status(500).send(err);
          if (results.length === 0) {
              return res.status(404).send('Profil non trouvé ou non autorisé');
          }

          // Garder les anciennes valeurs si aucune nouvelle valeur n'est fournie
          const currentProfile = results[0];
          const newName = profile_name !== undefined ? profile_name : currentProfile.profile_name;
          const newImage = profile_image !== undefined ? profile_image : currentProfile.profile_image;

          // Mettre à jour le profil avec les nouvelles ou anciennes valeurs
          db.query(
              'UPDATE profiles SET profile_name = ?, profile_image = ? WHERE profile_id = ? AND user_id = ?',
              [newName, newImage, profile_id, userId],
              (err, result) => {
                  if (err) return res.status(500).send(err);
                  if (result.affectedRows === 0) {
                      return res.status(404).send('Profil non trouvé ou non autorisé');
                  }
                  res.send('Profil mis à jour avec succès');
              }
          );
      }
  );
});


app.get('/media/:category', authenticateToken, async (req, res) => {
  const category = req.params.category;

  try {
    const [results] = await db.promise().query(
      `SELECT media.*, media_categories.category_name, 
       GROUP_CONCAT(genres.genre_name SEPARATOR ' • ') AS genres 
      FROM media 
      JOIN media_categories ON media.category_id = media_categories.category_id 
      LEFT JOIN media_genres ON media.media_id = media_genres.media_id 
      LEFT JOIN genres ON media_genres.genre_id = genres.genre_id 
      WHERE media_categories.category_name = ?
      GROUP BY media.media_id;`,
      [category]
    );

    res.json(results);
  } catch (err) {
    console.error("Erreur SQL:", err);
    res.status(500).json({ error: err.message });
  }
});

// Rechercher un média par titre
app.get('/search', authenticateToken, (req, res) => {
  const { title } = req.query;
  db.query(
    'SELECT * FROM media WHERE title LIKE ?',
    [`%${title}%`],
    (err, results) => {
      if (err) return res.status(500).send(err);
      res.json(results);
    }
  );
});

//recuperer tout les media
app.get('/media/all', authenticateToken, async (req, res) => {
  try {
    const [results] = await db.promise().query(
      `SELECT media.*, media_categories.category_name, 
       GROUP_CONCAT(genres.genre_name SEPARATOR ' • ') AS genres 
      FROM media 
      JOIN media_categories ON media.category_id = media_categories.category_id 
      LEFT JOIN media_genres ON media.media_id = media_genres.media_id 
      LEFT JOIN genres ON media_genres.genre_id = genres.genre_id 
      GROUP BY media.media_id;`
    );

    res.json(results);
  } catch (err) {
    console.error("Erreur SQL:", err);
    res.status(500).json({ error: err.message });
  }
});


// Ajouter un média aux favoris
app.post('/favorites', authenticateToken, (req, res) => {
  const { profile_id, media_id } = req.body;
  db.query(
    'SELECT * FROM favorites WHERE profile_id = ? AND media_id = ?',
    [profile_id, media_id],
    (err, results) => {
      if (err) return res.status(500).send(err);
      if (results.length > 0) {
        return res.status(400).send('Média déjà ajouter au favorites');
      }
      db.query(
        'INSERT INTO favorites (profile_id, media_id) VALUES (?, ?)',
        [profile_id, media_id],
        (err, result) => {
          if (err) return res.status(500).send(err);
          res.send('Média ajouter favorites');
        }
      );
    }
  );  
});

// Ajouter un like aux média
app.post('/likes', authenticateToken, (req, res) => {
  const { profile_id, media_id } = req.body;
  db.query(
    'SELECT * FROM likes WHERE profile_id = ? AND media_id = ?',
    [profile_id, media_id],
    (err, results) => {
      if (err) return res.status(500).send(err);
      if (results.length > 0) {
        return res.status(400).send('Média déjà liké');
      }
      db.query(
        'INSERT INTO likes (profile_id, media_id) VALUES (?, ?)',
        [profile_id, media_id],
        (err, result) => {
          if (err) return res.status(500).send(err);
          res.send('Média liké');
        }
      );
    }
  );  
});

// Récupérer la liste des favoris
app.get('/favorites/:profile_id', authenticateToken, (req, res) => {
  const { profile_id } = req.params;
  db.query(
    'SELECT media.* FROM favorites JOIN media ON favorites.media_id = media.media_id WHERE favorites.profile_id = ?',
    [profile_id],
    (err, results) => {
      if (err) return res.status(500).send(err);
      res.json(results);
    }
  );
});

// Suppression d'un favori
app.delete('/favorites/:profile_id/:media_id', authenticateToken, (req, res) => {
  const { profile_id, media_id } = req.params;
  db.query(
    'DELETE FROM favorites WHERE profile_id = ? AND media_id = ?',
    [profile_id, media_id],
    (err, results) => {
      if (err) return res.status(500).send(err);
      res.status(200).send({ message: 'Favori supprimé' });
    }
  );
});


// Ajouter à la watchlist
app.post('/watchlist', authenticateToken, (req, res) => {
  const { profile_id, media_id } = req.body;
  db.query(
    'SELECT * FROM watchlist WHERE profile_id = ? AND media_id = ?',
    [profile_id, media_id],
    (err, results) => {
      if (err) return res.status(500).send(err);
      if (results.length > 0) {
        return res.status(400).send('Média déjà ajouter a la watchlist');
      }
      db.query(
        'INSERT INTO watchlist (profile_id, media_id) VALUES (?, ?)',
        [profile_id, media_id],
        (err, result) => {
          if (err) return res.status(500).send(err);
          res.send('Média ajouter a la watchlist');
        }
      );
    }
  );  
});

// Récupérer la watchlist
app.get('/watchlist/:profile_id', authenticateToken, (req, res) => {
  const { profile_id } = req.params;
  db.query(
    'SELECT media.* FROM watchlist JOIN media ON watchlist.media_id = media.media_id WHERE watchlist.profile_id = ?',
    [profile_id],
    (err, results) => {
      if (err) return res.status(500).send(err);
      res.json(results);
    }
  );
});

// Endpoint pour récupérer les détails d'un média
app.get('/media/details/:media_id', authenticateToken, (req, res) => {
  const { media_id } = req.params;

  db.query(
    `SELECT 
      m.media_id,
      m.title AS media_title,
      m.description AS media_description,
      m.subtitle,
      m.production,
      m.director,
      m.release_date,
      m.age_limit,
      m.num_views,
      m.category_id,
      m.created_at,
      m.updated_at,
      m.movie_slider_tagline,
      m.select_quality,
      m.imdb_score,
      m.movie_range,
      m.language,
      m.primary_image_url AS primary_image,
      m.primary_url,
      GROUP_CONCAT(DISTINCT g.genre_name ORDER BY g.genre_name ASC) AS genres,
      (SELECT COUNT(*) FROM likes l WHERE l.media_id = m.media_id) AS num_likes,
      (SELECT GROUP_CONCAT(comment_text SEPARATOR ' | ') FROM comments c WHERE c.media_id = m.media_id) AS comments
    FROM media m
    LEFT JOIN media_genres mg ON m.media_id = mg.media_id
    LEFT JOIN genres g ON mg.genre_id = g.genre_id
    WHERE m.visible = 1 AND m.media_id = ?
    GROUP BY m.media_id;
    `,
    [media_id],
    (err, results) => {
      if (err) {
        console.error("Erreur SQL: ", err);
        return res.status(500).send({ error: 'Erreur serveur' });
      }
      if (results.length === 0) {
        return res.status(404).send({ error: 'Média non trouvé' });
      }
      res.json(results[0]);
    }
  );
});

// Endpoint pour récupérer les saisons et épisodes d'un média
app.get('/media/:media_id/seasons', authenticateToken, (req, res) => {
  const { media_id } = req.params;

  db.query(
    `SELECT 
      s.season_id,
      s.season_number,
      s.title AS season_title,
      s.description AS season_description,
      s.release_date AS season_release_date,
      e.episode_id,
      e.episode_number,
      e.title AS episode_title,
      e.description AS episode_description,
      e.duration,
      e.release_date AS episode_release_date,
      e.video_url AS episode_url
    FROM seasons s
    LEFT JOIN episodes e ON s.season_id = e.season_id
    WHERE s.media_id = ?
    ORDER BY s.season_number ASC, e.episode_number ASC;`,
    [media_id],
    (err, results) => {
      if (err) {
        console.error("Erreur SQL: ", err);
        return res.status(500).send({ error: 'Erreur serveur' });
      }

      // Transformer les résultats pour regrouper les épisodes par saison
      const seasons = {};
      results.forEach(row => {
        if (!seasons[row.season_id]) {
          seasons[row.season_id] = {
            season_id: row.season_id,
            season_number: row.season_number,
            season_title: row.season_title,
            season_description: row.season_description,
            season_release_date: row.season_release_date,
            episodes: []
          };
        }

        if (row.episode_id) {
          seasons[row.season_id].episodes.push({
            episode_id: row.episode_id,
            episode_number: row.episode_number,
            episode_title: row.episode_title,
            episode_description: row.episode_description,
            duration: row.duration,
            episode_release_date: row.episode_release_date,
            episode_url: row.episode_url
          });
        }
      });

      res.json(Object.values(seasons));
    }
  );
});

// ====== SERVER ======
const PORT = 3000;
app.listen(PORT, () => {
  console.log(`Serveur API REST démarré sur le port ${PORT}`);
});
