<?php
session_start();
include(__DIR__ . '/../includes/db.php');

if (!isset($_SESSION['admin_id'])) {
    header("Location: signin.php");
    exit();
}

$admin_nom = $_SESSION['admin_nom'] ?? 'Admin';
$admin_prenom = $_SESSION['admin_prenom'] ?? '';

function logAdminAction($admin_nom, $admin_prenom, $action, $details) {
    $logFile = __DIR__ . '/../logs/admin_actions.log';
    $timestamp = date("Y-m-d H:i:s");
    $logMessage = "[$timestamp] $admin_nom $admin_prenom - ACTION: $action - DETAILS: $details\n";
    
    file_put_contents($logFile, $logMessage, FILE_APPEND);
}

if (!isset($_GET['id']) || empty($_GET['id'])) {
    die("ID du média manquant.");
}

$media_id = intval($_GET['id']);
$success_message = "";
$error_message = "";

// Gestion des actions (modifier/supprimer)
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (isset($_POST['edit']) && $_POST['type'] == 'media') {
        $id = intval($_POST['id']);
        $title = $_POST['title'];
        $subtitle = $_POST['subtitle'];
        $description = $_POST['description'];
        $production = $_POST['production'];
        $director = $_POST['director'];
        $release_date = $_POST['release_date'];
        $visible = intval($_POST['visible']);
        $age_limit = intval($_POST['age_limit']);
        $movie_slider_tagline = $_POST['movie_slider_tagline'] ?? '';
        $select_quality = $_POST['select_quality'] ?? '';
        $imdb_score = floatval($_POST['imdb_score']);
        $movie_range = intval($_POST['movie_range']);
        $language = $_POST['language'];
        $primary_image_url = $_POST['primary_image_url'];
        $primary_url = $_POST['primary_url'];
    
        try {
            $pdo->beginTransaction();
    
            // Suppression des genres existants pour ce média
            $pdo->prepare("DELETE FROM media_genres WHERE media_id = ?")->execute([$id]);
    
            // Ajout des nouveaux genres sélectionnés
            if (!empty($_POST['genres'])) {
                foreach ($_POST['genres'] as $genre_id) {
                    $pdo->prepare("INSERT INTO media_genres (media_id, genre_id) VALUES (?, ?)")->execute([$id, $genre_id]);
                }
            }
    
            // Ajout d'un nouveau genre si nécessaire
            if (!empty($_POST['new_genre'])) {
                $new_genre = trim($_POST['new_genre']);
                $stmt = $pdo->prepare("INSERT INTO genres (genre_name) VALUES (?)");
                $stmt->execute([$new_genre]);
                $new_genre_id = $pdo->lastInsertId();
                $pdo->prepare("INSERT INTO media_genres (media_id, genre_id) VALUES (?, ?)")->execute([$id, $new_genre_id]);
            }
    
            // Mise à jour des informations du média
            $query = $pdo->prepare("UPDATE media SET 
                title = ?, subtitle = ?, description = ?, production = ?, director = ?, release_date = ?, visible = ?, 
                age_limit = ?, movie_slider_tagline = ?, select_quality = ?, imdb_score = ?, movie_range = ?, language = ?, 
                primary_image_url = ?, primary_url = ? WHERE media_id = ?");
            $query->execute([$title, $subtitle, $description, $production, $director, $release_date, $visible, 
                $age_limit, $movie_slider_tagline, $select_quality, $imdb_score, $movie_range, $language, 
                $primary_image_url, $primary_url, $id]);

    
            $pdo->commit();
            $success_message = "Média mis à jour avec succès.";
            logAdminAction($admin_nom, $admin_prenom, "Modification", "Média ID $id modifié ($title)");
        } catch (Exception $e) {
            $pdo->rollBack();
            $error_message = "Erreur lors de la mise à jour : " . $e->getMessage();
            logAdminAction($admin_nom, $admin_prenom, "Erreur", $error_message);
        }
    }
    
    if (isset($_POST['add_episode'])) {
        $title = $_POST['episode_title'] ?? null;
        $release_date = $_POST['release_date'] ?? null;
        $episode_number = intval($_POST['episode_number'] ?? 0);
        $video_url = $_POST['episode_url'] ?? null;
        $season_id = intval($_POST['season_id'] ?? 0);    
        
        // Vérifier si la saison sélectionnée est "Nouvelle Saison"
        if ($season_id == 0) {
            try {
                $pdo->beginTransaction();
    
                // Trouver le dernier numéro de saison
                $query = $pdo->prepare("SELECT MAX(season_number) as last_season FROM seasons WHERE media_id = ?");
                $query->execute([$media_id]);
                $last_season = $query->fetch(PDO::FETCH_ASSOC)['last_season'] ?? 0;
    
                // Créer une nouvelle saison
                $new_season_number = $last_season + 1;
                $stmt = $pdo->prepare("INSERT INTO seasons (media_id, title, season_number, release_date) VALUES (?, ?, ?, NOW())");
                $stmt->execute([$media_id, "Saison " . $new_season_number, $new_season_number]);
                $season_id = $pdo->lastInsertId();
    
                $pdo->commit();
            } catch (Exception $e) {
                $pdo->rollBack();
                $error_message = "Erreur lors de la création de la saison : " . $e->getMessage();
            }
        }
    
        // Insérer le nouvel épisode dans la saison correcte
        $query = $pdo->prepare("INSERT INTO episodes (season_id, title, release_date, episode_number, video_url) VALUES (?, ?, ?, ?, ?)");
        if ($query->execute([$season_id, $title, $release_date, $episode_number, $video_url])) {
            $success_message = "Épisode ajouté avec succès.";
            logAdminAction($admin_nom, $admin_prenom, "nouvel episode", "Média ID $title episode N $episode_number");
        } else {
            $error_message = "Erreur lors de l'ajout de l'épisode.";
        }
    }    

    if (isset($_POST['edit'])) {
        $type = $_POST['type'];
        $id = intval($_POST['id']);
        $title = $_POST['title'];

        switch ($type) {
            case 'season':
                $query = $pdo->prepare("UPDATE seasons SET title = ? WHERE season_id = ?");
                $query->execute([$title, $id]);
                break;
                
            case 'episode':
            $description = $_POST['description'] ?? ''; 
            $video_url = $_POST['video_url'] ?? ''; 

            $query = $pdo->prepare("UPDATE episodes SET title = ?, description = ?, video_url = ? WHERE episode_id = ?");
            
            if ($query->execute([$title, $description, $video_url, $id])) {
                $success_message = "Épisode modifié avec succès.";
                logAdminAction($admin_nom, $admin_prenom, "Modification", "Episode $title");
            } else {
                $error_message = "Erreur lors de la modification.";
                logAdminAction($admin_nom, $admin_prenom, "Modification", "A essayer de modifier episode $title");
            }
            break;

        }
    }

    if (isset($_POST['delete'])) {
        $type = $_POST['type'];
        $id = intval($_POST['id']);
    
        try {
            $pdo->beginTransaction();
    
            switch ($type) {
                case 'media':
                    // Suppression des épisodes liés aux saisons avant de supprimer le média
                    $pdo->prepare("DELETE FROM episodes WHERE season_id IN (SELECT season_id FROM seasons WHERE media_id = ?)")->execute([$id]);
                    $pdo->prepare("DELETE FROM seasons WHERE media_id = ?")->execute([$id]);
                    $pdo->prepare("DELETE FROM media WHERE media_id = ?")->execute([$id]);
                    logAdminAction($admin_nom, $admin_prenom, "Suppression", "Média ID $id supprimé");
                    break;
    
                case 'season':
                    // Suppression des épisodes liés avant la saison
                    $pdo->prepare("DELETE FROM episodes WHERE season_id = ?")->execute([$id]);
                    $pdo->prepare("DELETE FROM seasons WHERE season_id = ?")->execute([$id]);
                    logAdminAction($admin_nom, $admin_prenom, "Suppression", "Saison ID $id supprimée");
                    break;
    
                case 'episode':
                    $pdo->prepare("DELETE FROM episodes WHERE episode_id = ?")->execute([$id]);
                    logAdminAction($admin_nom, $admin_prenom, "Suppression", "Épisode ID $id supprimé");
                    break;
            }
    
            $pdo->commit();
            $success_message = ucfirst($type) . " supprimé avec succès.";
        } catch (Exception $e) {
            $pdo->rollBack();
            $error_message = "Erreur lors de la suppression : " . $e->getMessage();
            logAdminAction($admin_nom, $admin_prenom, "Erreur", $error_message);
        }
    }
    
    
}

// Récupération des infos du média
$query = $pdo->prepare("SELECT * FROM media WHERE media_id = ?");
$query->execute([$media_id]);
$media = $query->fetch(PDO::FETCH_ASSOC);

if (!$media) {
    die("Média introuvable.");
}

// Récupération des saisons et épisodes
$query = $pdo->prepare("SELECT * FROM seasons WHERE media_id = ? ORDER BY season_number ASC");
$query->execute([$media_id]);
$seasons = $query->fetchAll(PDO::FETCH_ASSOC);

$episodes = [];
foreach ($seasons as $season) {
    $query = $pdo->prepare("SELECT * FROM episodes WHERE season_id = ? ORDER BY episode_number ASC");
    $query->execute([$season['season_id']]);
    $episodes[$season['season_id']] = $query->fetchAll(PDO::FETCH_ASSOC);
}
?>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Détails du Média</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <script>
        function confirmDelete(type, id) {
            if (confirm("Êtes-vous sûr de vouloir supprimer " + type + " ? Cette action est irréversible.")) {
                if (confirm("Dernière confirmation : êtes-vous absolument certain ?")) {
                    document.getElementById("delete-type").value = type;
                    document.getElementById("delete-id").value = id;
                    document.getElementById("delete-form").submit();
                }
            }
        }

        function showEditMediaForm(
            id, title, subtitle, description, production, director, releaseDate, visible, ageLimit, 
            movieSliderTagline, selectQuality, imdbScore, movieRange, language, genres, 
            primaryImageUrl, primaryUrl
        ) {
            document.getElementById("edit-form").style.display = "block";
            document.getElementById("edit-title").innerText = "Modifier le Média : " + title;
            document.getElementById("edit-id").value = id;
            document.getElementById("edit-type").value = "media";

            // Afficher les champs spécifiques aux médias
            document.getElementById("media-fields").style.display = "block";
            document.getElementById("season-fields").style.display = "none";
            document.getElementById("episode-fields").style.display = "none";

            // Remplissage des champs médias
            document.getElementById("edit-name").value = title;
            document.getElementById("edit-subtitle").value = subtitle;
            document.getElementById("edit-description").value = description;
            document.getElementById("edit-production").value = production;
            document.getElementById("edit-director").value = director;
            document.getElementById("edit-release-date").value = releaseDate;
            document.getElementById("edit-visible").value = visible;
            document.getElementById("edit-age-limit").value = ageLimit;
            document.getElementById("edit-movie-slider-tagline").value = movieSliderTagline;
            document.getElementById("edit-select-quality").value = selectQuality;
            document.getElementById("edit-imdb-score").value = imdbScore;
            document.getElementById("edit-movie-range").value = movieRange;
            document.getElementById("edit-language").value = language;
            document.getElementById("edit-primary-image-url").value = primaryImageUrl;
            document.getElementById("edit-primary-url").value = primaryUrl;

            // Sélection des genres
            let genreSelect = document.getElementById("edit-genres");
            let genreArray = JSON.parse(genres);
            for (let option of genreSelect.options) {
                option.selected = genreArray.includes(option.value);
            }

        }

        function showEditSeasonForm(id, title, releaseDate, seasonNumber) {
            document.getElementById("edit-form").style.display = "block";
            document.getElementById("edit-title").innerText = "Modifier la Saison : " + title;
            document.getElementById("edit-id").value = id;
            document.getElementById("edit-type").value = "season";

            // Afficher uniquement les champs des saisons
            document.getElementById("media-fields").style.display = "none";
            document.getElementById("season-fields").style.display = "block";
            document.getElementById("episode-fields").style.display = "none";

            // Remplissage des champs saison
            document.getElementById("edit-name").value = title;
            document.getElementById("edit-release-date").value = releaseDate;
            document.getElementById("edit-season-number").value = seasonNumber;
        }

        function showEditEpisodeForm(id, title, description, releaseDate, episodeNumber, videoUrl) {
            document.getElementById("edit-form").style.display = "block";
            document.getElementById("edit-title").innerText = "Modifier l'Épisode : " + title;
            document.getElementById("edit-id").value = id;
            document.getElementById("edit-type").value = "episode";

            // Afficher uniquement les champs des épisodes
            document.getElementById("media-fields").style.display = "none";
            document.getElementById("season-fields").style.display = "none";
            document.getElementById("episode-fields").style.display = "block";

            // Préremplir les champs avec les valeurs existantes
            document.getElementById("edit-name").value = title;
            document.getElementById("edit-description").value = description; // Ajout de la description
            document.getElementById("edit-release-date").value = releaseDate;
            document.getElementById("edit-episode-number").value = episodeNumber;
            document.getElementById("edit-video-url").value = videoUrl;
        }

        function closeEditForm() {
            document.getElementById("edit-form").style.display = "none";
        }

        function showAddEpisodeForm() {
            document.getElementById("add-episode-form").style.display = "block";
        }

        function closeAddEpisodeForm() {
            document.getElementById("add-episode-form").style.display = "none";
        }
</script>
    <style>
        header {
            background-color:rgb(159, 110, 255); /* Bleu */
            padding: 10px 20px;
            border-radius: 5px;
            margin-bottom: 25px;
        }

        .add-episode-button {
            background: #28a745; /* Vert */
            color: white;
            padding: 10px 15px;
            font-size: 16px;
            font-weight: bold;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            transition: background 0.3s ease-in-out;
            margin-left: auto; /* Pousse le bouton vers la droite */
        }

        .add-episode-button:hover {
            background: #218838; /* Vert plus foncé */
        }

        nav {
            display: flex;
            align-items: center;
            justify-content: space-between; /* Pour séparer le lien retour et le bouton */
            width: 100%;
        }

        nav a {
            text-decoration: none;
            color: white;
            font-size: 24px;
            font-weight: bold;
            padding: 5px 10px;
            border-radius: 5px;
            transition: background 0.3s ease;
        }

        nav a:hover {
            background: rgba(255, 255, 255, 0.2);
        }



        body {
            font-family: Arial, sans-serif;
            margin: 0;
            padding: 20px;
            background: #f8f9fa;
            color: #333;
        }

        .container {
            max-width: 800px;
            margin: auto;
            background: white;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 4px 10px rgba(0, 0, 0, 0.1);
        }

        h1, h2, h3, h4 {
            text-align: center;
            color: #007bff;
        }

        .button {
            display: inline-block;
            padding: 10px 15px;
            margin: 5px;
            cursor: pointer;
            border: none;
            border-radius: 5px;
            font-size: 14px;
            transition: background 0.3s ease-in-out;
        }

        .edit {
            background: #ff9800;
            color: white;
        }

        .edit:hover {
            background: #e68900;
        }

        .delete {
            background: #dc3545;
            color: white;
        }

        .delete:hover {
            background: #c82333;
        }

        .season, .episode {
            border-bottom: 1px solid #ddd;
            padding: 10px;
            background: #f1f1f1;
            border-radius: 5px;
            margin-bottom: 10px;
        }

        .episode {
            padding-left: 20px;
        }

        .modal {
            display: none;
            position: fixed;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            background: white;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.3);
            width: 90%;
            max-width: 500px;
            text-align: center;
            max-height: 80vh; /* Limite la hauteur */
            overflow-y: auto; /* Active le scroll si besoin */
        }


        .modal h2 {
            margin-bottom: 15px;
        }

        .modal form {
            display: flex;
            flex-direction: column;
        }

        .modal label {
            text-align: left;
            margin-top: 10px;
            font-weight: bold;
        }

        .modal input, .modal textarea {
            width: 100%;
            padding: 8px;
            margin-top: 5px;
            border: 1px solid #ddd;
            border-radius: 5px;
        }

        .modal button {
            margin-top: 15px;
            padding: 10px;
            font-size: 16px;
        }

        button[type="submit"] {
            background: #28a745;
            color: white;
        }

        button[type="submit"]:hover {
            background: #218838;
        }

        button[type="button"] {
            background: #6c757d;
            color: white;
        }

        button[type="button"]:hover {
            background: #5a6268;
        }
    </style>
</head>
<header>
    <nav>
            <a href="dashboard.php" class="back-button">
                <i class="fas fa-arrow-left"></i> Retour
            </a>
        <button class="add-episode-button" onclick="showAddEpisodeForm()">+ Ajouter un Épisode</button>
    </nav>
</header>
<body>

<div class="container">
    <?php if ($success_message): ?><p style="color: green;"><?= $success_message ?></p><?php endif; ?>
    <?php if ($error_message): ?><p style="color: red;"><?= $error_message ?></p><?php endif; ?>

    <h1><?= htmlspecialchars($media['title']) ?></h1>
    <p><?= nl2br(htmlspecialchars($media['description'])) ?></p>
    <button class="edit" onclick="showEditMediaForm(
         
        <?= $media['media_id'] ?>, 
        '<?= addslashes($media['title'] ?? '') ?>',
        '<?= addslashes($media['subtitle'] ?? '') ?>',
        '<?= addslashes($media['description'] ?? '') ?>',
        '<?= addslashes($media['production'] ?? '') ?>',
        '<?= addslashes($media['director'] ?? '') ?>',
        '<?= $media['release_date'] ?>',
        '<?= $media['visible'] ?>',
        '<?= $media['age_limit'] ?>',
        '<?= addslashes($media['movie_slider_tagline'] ?? '') ?>',
        '<?= addslashes($media['select_quality'] ?? '') ?>',
        '<?= $media['imdb_score'] ?>',
        '<?= $media['movie_range'] ?>',
        '<?= addslashes($media['language'] ?? '') ?>',
        <?= json_encode(isset($media['genres']) ? explode(',', $media['genres']) : []) ?>,
        '<?= addslashes($media['primary_image_url']) ?>',
        '<?= addslashes($media['primary_url']) ?>'
    )">Modifier</button>


    <button class="delete" onclick="confirmDelete('media', <?= $media_id ?>)">Supprimer</button>

    <?php foreach ($seasons as $season): ?>
        <div class="season">
            <h3><?= htmlspecialchars($season['title'] ?? '') ?></h3>
            <button class="edit" onclick="showEditSeasonForm(
                 
                <?= $season['season_id'] ?>, 
                '<?= addslashes($season['title'] ?? '') ?>', 
                '<?= addslashes($season['description'] ?? '') ?>', 
                '<?= $season['release_date'] ?>', 
                ''
            )">Modifier</button>
            <button class="delete" onclick="confirmDelete('season', <?= $season['season_id'] ?>)">Supprimer</button>

            <h4>Épisodes</h4>
            <?php foreach ($episodes[$season['season_id']] as $episode): ?>
                <div class="episode">
                    <strong><?= htmlspecialchars($episode['title'] ?? '') ?></strong>
                    <button class="edit" onclick="showEditEpisodeForm(
                        <?= $episode['episode_id'] ?>, 
                        '<?= addslashes($episode['title'] ?? '') ?>', 
                        '<?= addslashes($episode['description'] ?? '') ?>', 
                        '<?= $episode['release_date'] ?>', 
                        '<?= $episode['episode_number'] ?>', 
                        '<?= addslashes($episode['video_url'] ?? '') ?>'
                    )">Modifier</button>

                    <button class="delete" onclick="confirmDelete('episode', <?= $episode['episode_id'] ?>)">Supprimer</button>
                </div>
            <?php endforeach; ?>
        </div>
    <?php endforeach; ?>
</div>

<!-- Formulaires cachés -->
<form id="delete-form" method="POST">
    <input type="hidden" name="delete" value="1">
    <input type="hidden" name="type" id="delete-type">
    <input type="hidden" name="id" id="delete-id">
</form>

<!-- Formulaire d'édition -->
<div id="edit-form" class="modal">
    <h2 id="edit-title">Modifier un Élément</h2>
    <form method="POST">
        <input type="hidden" name="edit" value="1">
        <input type="hidden" name="id" id="edit-id">
        <input type="hidden" name="type" id="edit-type">

        <label for="edit-name">Titre</label>
        <input type="text" name="title" id="edit-name" value="<?= htmlspecialchars($media['title'] ?? '') ?>" required>

        <!-- Champs spécifiques aux médias -->
        <div id="media-fields">
            <label for="edit-subtitle">Sous-titre</label>
            <input type="text" name="subtitle" id="edit-subtitle" value="<?= htmlspecialchars($media['subtitle'] ?? '') ?>">
            <br>
            <label for="edit-description">Description</label>
            <textarea name="description" id="edit-description" required><?= htmlspecialchars($media['description'] ?? '') ?></textarea>
            <br>
            <label for="edit-production">Production</label>
            <input type="text" name="production" id="edit-production" value="<?= htmlspecialchars($media['production'] ?? '') ?>">
            <br>
            <label for="edit-director">Réalisateur</label>
            <input type="text" name="director" id="edit-director" value="<?= htmlspecialchars($media['director'] ?? '') ?>">
            <br>
            <label for="edit-release-date">Date de sortie</label>
            <input type="date" name="release_date" id="edit-release-date">
            <br>
            <label for="edit-visible">Visible</label>
            <select name="visible" id="edit-visible">
                <option value="1">Oui</option>
                <option value="0">Non</option>
            </select>
            <br>
            <label for="edit-age-limit">Âge limite</label>
            <input type="number" name="age_limit" id="edit-age-limit" value="<?= htmlspecialchars($media['age_limit'] ?? '') ?>" require>
            <br>
            <label for="edit-imdb-score">IMDB Score</label>
            <input type="number" step="0.1" name="imdb_score" id="edit-imdb-score" value="<?= htmlspecialchars($media['imdb_score'] ?? '') ?>">
            <br>
            <label for="edit-movie-range">Durée (min)</label>
            <input type="number" name="movie_range" id="edit-movie-range" value="<?= htmlspecialchars($media['movie_range'] ?? '') ?>">
            <br>
            <label for="edit-language">Langue</label>
            <input type="text" name="language" id="edit-language" value="<?= htmlspecialchars($media['language'] ?? '') ?>">
            <br>
            <!-- <label for="edit-genres">Genres</label>
            <select name="genres[]" id="edit-genres" multiple>
                <?php foreach ($all_genres as $genre): ?>
                    <option value="<?= $genre['genre_id'] ?>">
                        <?= htmlspecialchars($genre['genre_name']) ?>
                    </option>
                <?php endforeach; ?>
            </select> -->
            <br>
            <label for="edit-primary-image-url">Image principale</label>
            <input type="text" name="primary_image_url" id="edit-primary-image-url" value="<?= htmlspecialchars($media['primary_image_url'] ?? '') ?>" require>
            <br>
            <label for="edit-primary-url">URL principale</label>
            <input type="text" name="primary_url" id="edit-primary-url" value="<?= htmlspecialchars($media['primary_url'] ?? '') ?>" require>
            <br>
            <label for="edit-select-quality">Qualité</label>
            <select name="select_quality" id="edit-select-quality">
                <option value="<?= htmlspecialchars($media['select_quality'] ?? '') ?>" selected disabled>Choisissez une qualité</option>
                <option value="SD">SD</option>
                <option value="HD">HD</option>
                <option value="Full HD">Full HD</option>
                <option value="4K">4K</option>
                <option value="1080p">1080p</option>
                <option value="720p">720p</option>
                <option value="480p">480p</option>
            </select>
        </div>

        <!-- Champs spécifiques aux saisons -->
        <div id="season-fields" style="display:none;">
            <label for="edit-season-number">Numéro de saison</label>
            <input type="number" name="season_number" id="edit-season-number" value="<?= htmlspecialchars($media['season_number'] ?? '') ?>">
        </div>

        <!-- Champs spécifiques aux épisodes -->
        <div id="episode-fields" style="display:none;">
            <label for="edit-episode-number">Numéro d'épisode</label>
            <input type="number" name="episode_number" id="edit-episode-number" value="<?= htmlspecialchars($media['episode_number'] ?? '') ?>">
            <br>
            <!-- <label for="edit-description">Description</label>
            <textarea name="description" id="edit-description"><?= htmlspecialchars($episode['description'] ?? '') ?></textarea> -->
            <br>
            <label for="edit-video-url">URL de la vidéo</label>
            <input type="text" name="video_url" id="edit-video-url" value="<?= htmlspecialchars($episode['video_url'] ?? '') ?>">

        </div>

        <button type="submit">Enregistrer</button>
        <button type="button" onclick="closeEditForm()">Annuler</button>
    </form>
</div>

<div id="add-episode-form" class="modal">
    <h2>Ajouter un Épisode</h2>
    <form method="POST">
        <label for="season">Choisir une Saison</label>
        <select name="season_id">
            <option value="0">Nouvelle Saison</option>
            <?php foreach ($seasons as $season): ?>
                <option value="<?= $season['season_id'] ?>"><?= htmlspecialchars($season['title']) ?></option>
            <?php endforeach; ?>
        </select>


        <label for="new-season-title">Titre de la Nouvelle Saison</label>
        <input type="text" name="title" id="new-season-title" placeholder="(Facultatif)">

        <label for="episode-title">Titre de l'Épisode</label>
        <input type="text" name="episode_title" id="episode-title" required>

        <label for="episode-description">Description</label>
        <textarea name="episode_description" id="episode-description"></textarea>

        <label for="episode-number">Numéro de l'Épisode</label>
        <input type="number" name="episode_number" id="episode-number" required>

        <label for="episode-url">URL de la Vidéo</label>
        <input type="text" name="episode_url" id="episode-url">

        <input type="hidden" name="media_id" value="<?= $media_id ?>">

        <button type="submit" name="add_episode">Ajouter l'épisode</button>
        <button type="button" onclick="closeAddEpisodeForm()">Annuler</button>
    </form>
</div>


</body>
</html>