<?php
session_start();
include(__DIR__ . '/../includes/db.php');

if (!isset($_SESSION['admin_id'])) {
    header("Location: signin.php");
    exit();
}

// Vérifier si un ID de catégorie est fourni
if (!isset($_GET['id']) || empty($_GET['id'])) {
    die("ID de catégorie invalide.");
}

$category_id = intval($_GET['id']);

// Récupérer le nom de la catégorie
$stmt = $pdo->prepare("SELECT category_name FROM media_categories WHERE category_id = ?");
$stmt->execute([$category_id]);
$category = $stmt->fetch(PDO::FETCH_ASSOC);

if (!$category) {
    die("Catégorie introuvable.");
}

// Récupérer tous les médias de cette catégorie
$stmt = $pdo->prepare("SELECT * FROM media WHERE category_id = ? ORDER BY created_at DESC");
$stmt->execute([$category_id]);
$medias = $stmt->fetchAll(PDO::FETCH_ASSOC);

?>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Catégorie - <?= htmlspecialchars($category['category_name']) ?></title>
    <link rel="stylesheet" href="styles.css">
</head>
<style>
    body {
        font-family: Arial, sans-serif;
        margin: 0;
        padding: 0;
        background-color: #f4f4f4;
        text-align: center;
    }

    header {
        background: #222;
        color: #fff;
        padding: 15px;
        display: flex;
        justify-content: space-between;
        align-items: center;
    }

    .btn {
        background: #28a745;
        color: white;
        padding: 10px 15px;
        text-decoration: none;
        border-radius: 5px;
    }

    .media-container {
        display: flex;
        flex-wrap: wrap;
        justify-content: center;
        padding: 20px;
    }

    .media-card {
        background: white;
        border-radius: 8px;
        margin: 15px;
        padding: 15px;
        width: 250px;
        box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
    }

    .media-card img {
        max-width: 100%;
        border-radius: 5px;
    }

    .media-card h3 {
        margin: 10px 0;
    }

    .media-card p {
        font-size: 14px;
        color: #555;
    }

    .media-card .btn {
        display: inline-block;
        margin-top: 10px;
    }

</style>
<body>

    <header>
        <h1>Médias - <?= htmlspecialchars(ucfirst($category['category_name'])) ?></h1>
        <a href="add_media.php?category_id=<?= $category_id ?>" class="btn">➕ Ajouter</a>
    </header>

    <div class="media-container">
        <?php if (empty($medias)) : ?>
            <p>Aucun média trouvé dans cette catégorie.</p>
        <?php else : ?>
            <?php foreach ($medias as $media) : ?>
                <div class="media-card">
                    <img src="<?= htmlspecialchars($media['primary_image_url']) ?>" alt="<?= htmlspecialchars($media['title']) ?>">
                    <h3><?= htmlspecialchars($media['title']) ?></h3>
                    <p><?= nl2br(htmlspecialchars(substr($media['description'], 0, 100))) ?>...</p>
                    <a href="detail.php?id=<?= $media['media_id'] ?>" class="btn">Voir plus</a>
                </div>
            <?php endforeach; ?>
        <?php endif; ?>
    </div>

</body>
</html>
