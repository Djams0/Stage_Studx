<?php
session_start();
include(__DIR__ . '/../includes/db.php');

if (!isset($_SESSION['admin_id'])) {
    header("Location: signin.php");
    exit();
}

$success_message = "";
$error_message = "";

// Vérification de l'ID de catégorie
if (!isset($_GET['category_id']) || empty($_GET['category_id'])) {
    die("ID de catégorie manquant.");
}

$category_id = intval($_GET['category_id']);

// Récupération des informations de la catégorie
$stmt = $pdo->prepare("SELECT * FROM media_categories WHERE category_id = :category_id");
$stmt->execute([':category_id' => $category_id]);
$category = $stmt->fetch(PDO::FETCH_ASSOC);

if (!$category) {
    die("Catégorie invalide.");
}

// Ajout d'un genre
if ($_SERVER["REQUEST_METHOD"] == "POST" && isset($_POST['add_genre'])) {
    $new_genre = trim($_POST['new_genre'] ?? '');

    if (!empty($new_genre)) {
        try {
            $stmt = $pdo->prepare("INSERT INTO genres (genre_name) VALUES (:genre_name)");
            $stmt->execute([':genre_name' => $new_genre]);
            $new_genre_id = $pdo->lastInsertId();
            echo json_encode(["success" => true, "id" => $new_genre_id, "name" => $new_genre]);
        } catch (Exception $e) {
            echo json_encode(["success" => false, "error" => $e->getMessage()]);
        }
    } else {
        echo json_encode(["success" => false, "error" => "Le nom du genre ne peut pas être vide."]);
    }
    exit();
}

// Ajout d'un média
if ($_SERVER["REQUEST_METHOD"] == "POST" && isset($_POST['add_media'])) {
    $title = trim($_POST['title'] ?? '');
    $subtitle = trim($_POST['subtitle'] ?? '');
    $description = trim($_POST['description'] ?? '');
    $production = trim($_POST['production'] ?? '');
    $director = trim($_POST['director'] ?? '');
    $release_date = $_POST['release_date'] ?? null;
    $visible = isset($_POST['visible']) ? 1 : 0;
    $age_limit = intval($_POST['age_limit'] ?? 0);
    $movie_slider_tagline = trim($_POST['movie_slider_tagline'] ?? '');
    $select_quality = trim($_POST['select_quality'] ?? '');
    $imdb_score = floatval($_POST['imdb_score'] ?? 0);
    $movie_range = trim($_POST['movie_range'] ?? '');
    $language = trim($_POST['language'] ?? '');
    $genres = $_POST['genres'] ?? [];
    $primary_image_url = trim($_POST['primary_image_url'] ?? '');
    $primary_url = trim($_POST['primary_url'] ?? '');

    if (empty($title) || empty($description) || empty($production) || empty($director)) {
        $error_message = "Veuillez remplir tous les champs obligatoires.";
    } else {
        try {
            $pdo->beginTransaction();
            $sql = "INSERT INTO media (title, subtitle, description, production, director, release_date, category_id, 
                    visible, age_limit, movie_slider_tagline, select_quality, imdb_score, movie_range, language, 
                    primary_image_url, primary_url) 
                    VALUES (:title, :subtitle, :description, :production, :director, :release_date, :category_id, 
                    :visible, :age_limit, :movie_slider_tagline, :select_quality, :imdb_score, :movie_range, :language, 
                    :primary_image_url, :primary_url)";

            $stmt = $pdo->prepare($sql);
            $stmt->execute([
                ':title' => $title,
                ':subtitle' => $subtitle,
                ':description' => $description,
                ':production' => $production,
                ':director' => $director,
                ':release_date' => $release_date,
                ':category_id' => $category_id,
                ':visible' => $visible,
                ':age_limit' => $age_limit,
                ':movie_slider_tagline' => $movie_slider_tagline,
                ':select_quality' => $select_quality,
                ':imdb_score' => $imdb_score,
                ':movie_range' => $movie_range,
                ':language' => $language,
                ':primary_image_url' => $primary_image_url,
                ':primary_url' => $primary_url
            ]);

            $media_id = $pdo->lastInsertId();

            if (!empty($genres)) {
                $genre_stmt = $pdo->prepare("INSERT INTO media_genres (media_id, genre_id) VALUES (:media_id, :genre_id)");
                foreach ($genres as $genre_id) {
                    $genre_stmt->execute([':media_id' => $media_id, ':genre_id' => intval($genre_id)]);
                }
            }

            $pdo->commit();
            $success_message = "Média ajouté avec succès.";
        } catch (Exception $e) {
            $pdo->rollBack();
            $error_message = "Erreur lors de l'ajout du média : " . $e->getMessage();
        }
    }
}

// Récupération de la liste des genres
$genres_list = $pdo->query("SELECT * FROM genres ORDER BY genre_name ASC")->fetchAll(PDO::FETCH_ASSOC);
?>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <title>Ajouter un Média</title>
    <style>
        header {
            background-color:rgb(159, 110, 255); /* Bleu */
            padding: 10px 20px;
            border-radius: 5px;
            margin-bottom: 25px;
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
            margin: 20px;
            background-color: #f4f4f4;
        }
        .container {
            width: 50%;
            margin: auto;
            background: white;
            padding: 20px;
            box-shadow: 0px 0px 10px rgba(0, 0, 0, 0.1);
        }
        input, textarea, select {
            width: 100%;
            margin-bottom: 10px;
            padding: 8px;
        }

        /* Aligner correctement les cases à cocher avec le texte */
        .checkbox-container {
            gap: 8px; /* Espacement entre la case et le texte */
            margin-bottom: 3px;
        }

        .checkbox-container input[type="checkbox"] {
            transform: translateY(27px); /* Ajuste légèrement la position */
        }

        button {
            background: #28a745;
            color: white;
            padding: 10px;
            border: none;
            cursor: pointer;
        }
        .error {
            color: red;
        }
        .success {
            color: green;
        }
    </style>
</head>
<header>
    <nav>
        <a href="category.php?id=<?= $category_id ?>" class="back-button">
            <i class="fas fa-arrow-left"></i> Retour
        </a>
    </nav>
</header>
<body>

<div class="container">
    <h2>Ajouter un Nouveau Média</h2>
    <?php if (!empty($error_message)): ?><p style="color: red;"><?= $error_message ?></p><?php endif; ?>
    <?php if (!empty($success_message)): ?><p style="color: green;"><?= $success_message ?></p><?php endif; ?>

    <form method="post">
        <input type="text" name="title" placeholder="Titre" required>
        <textarea name="description" placeholder="Description" required></textarea>
        <input type="text" name="production" placeholder="Production" required>
        <input type="text" name="director" placeholder="Réalisateur" required>
        <label>Genres :</label><br>
        <div id="genres_list">
            <?php foreach ($genres_list as $genre): ?>
                <div>
                    <input type="checkbox" name="genres[]" value="<?= $genre['genre_id']; ?>">
                    <?= htmlspecialchars($genre['genre_name']); ?>
                </div>
            <?php endforeach; ?>
        </div>
        <input type="text" name="primary_image_url" placeholder="URL de l'image">
        <input type="text" name="primary_url" placeholder="URL du média">

        <button type="submit" name="add_media">Ajouter le Média</button>
    </form>

    <h3>Ajouter un Nouveau Genre</h3>
    <input type="text" id="new_genre" placeholder="Nom du genre">
    <button type="button" onclick="addGenre()">Ajouter Genre</button>
</div>

<script>
    function addGenre() {
        let genreName = document.getElementById("new_genre").value.trim();
        if (genreName === "") {
            alert("Veuillez entrer un nom de genre.");
            return;
        }

        let formData = new FormData();
        formData.append("new_genre", genreName);
        formData.append("add_genre", "1");

        fetch("", { method: "POST", body: formData })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    let div = document.createElement("div");
                    div.innerHTML = `<input type="checkbox" name="genres[]" value="${data.id}"> ${data.name}`;
                    document.getElementById("genres_list").appendChild(div);
                    document.getElementById("new_genre").value = "";
                } else {
                    alert("Erreur : " + data.error);
                }
            })
            .catch(error => console.error("Erreur:", error));
    }
</script>

</body>
</html>