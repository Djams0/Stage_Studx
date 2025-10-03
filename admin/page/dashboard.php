<?php
session_start();
include(__DIR__ . '/../includes/db.php');

if (!isset($_SESSION['admin_id'])) {
    header("Location: signin.php");
    exit();
}

// Récupération des infos de l'admin connecté
$admin_nom = $_SESSION['admin_nom'] ?? 'Admin';
$admin_prenom = $_SESSION['admin_prenom'] ?? '';

$error_message = "";
$success_message = "";

function logAdminAction($admin_nom, $admin_prenom, $action, $details) {
    $logFile = __DIR__ . '/../logs/admin_actions.log';
    $timestamp = date("Y-m-d H:i:s");
    $logMessage = "[$timestamp] $admin_nom $admin_prenom - ACTION: $action - DETAILS: $details\n";
    
    file_put_contents($logFile, $logMessage, FILE_APPEND);
}

// Récupération des catégories
try {
    $stmt = $pdo->query("SELECT * FROM media_categories ORDER BY created_at DESC");
    $categories = $stmt->fetchAll(PDO::FETCH_ASSOC);
} catch (PDOException $e) {
    $error_message = "Erreur de base de données : " . $e->getMessage();
}

// Gestion des actions (ajout, modification, suppression)
if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $action = $_POST['action'] ?? '';
    $category_name = trim($_POST["category_name"] ?? '');

    if (empty($category_name)) {
        $error_message = "Le nom de la catégorie ne peut pas être vide.";
    } elseif (strlen($category_name) > 200) {
        $error_message = "Le nom de la catégorie est trop long (max 200 caractères).";
    } else {
        try {
            if ($action === "add") {
                $stmt = $pdo->prepare("INSERT INTO media_categories (category_name) VALUES (:category_name)");
                $stmt->execute(['category_name' => $category_name]);
                $success_message = "Catégorie ajoutée avec succès.";

                logAdminAction($admin_nom, $admin_prenom, "Ajout", "Catégorie '$category_name' ajoutée");

            } elseif ($action === "edit") {
                $new_name = trim($_POST["new_category_name"] ?? '');
                if (empty($new_name)) {
                    $error_message = "Le nouveau nom ne peut pas être vide.";
                } else {
                    $stmt = $pdo->prepare("UPDATE media_categories SET category_name = :new_name WHERE category_name = :old_name");
                    $stmt->execute(['new_name' => $new_name, 'old_name' => $category_name]);
                    if ($stmt->rowCount() > 0) {
                        $success_message = "Catégorie modifiée avec succès.";
                        logAdminAction($admin_nom, $admin_prenom, "Modification", "Catégorie '$category_name' renommée en '$new_name'");
                    } else {
                        $error_message = "Aucune catégorie trouvée avec ce nom.";
                    }
                }

            } elseif ($action === "delete") {
                $stmt = $pdo->prepare("DELETE FROM media_categories WHERE category_name = :category_name");
                $stmt->execute(['category_name' => $category_name]);
                if ($stmt->rowCount() > 0) {
                    $success_message = "Catégorie supprimée définitivement.";
                    logAdminAction($admin_nom, $admin_prenom, "Suppression", "Catégorie '$category_name' supprimée");
                } else {
                    $error_message = "Aucune catégorie trouvée avec ce nom.";
                }
            }

            header("Refresh: 2; URL=dashboard.php");

        } catch (PDOException $e) {
            $error_message = "Erreur SQL : " . $e->getMessage();
            logAdminAction($admin_nom, $admin_prenom, "Erreur", $error_message);
        }
    }
}
?>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard Admin</title>
    <style>
        body { font-family: Arial, sans-serif; background: #f4f4f4; margin: 0; padding: 0; text-align: center; }
        .container { width: 50%; margin: 50px auto; background: white; padding: 20px; border-radius: 8px; box-shadow: 0px 0px 10px rgba(0,0,0,0.1); }
        h1 { color: #333; }
        .btn { display: inline-block; padding: 10px 15px; margin: 10px; background: #007bff; color: white; border: none; border-radius: 5px; cursor: pointer; text-decoration: none; }
        .btn:hover { background: #0056b3; }
        .category-list { list-style: none; padding: 0; }
        .category-list li { background: #ddd; padding: 10px; margin: 5px 0; border-radius: 5px; cursor: pointer; }
        .category-list li:hover { background: #bbb; }
        form { margin-top: 20px; }
        input[type="text"] { padding: 10px; width: 80%; margin-right: 5px; border: 1px solid #ddd; border-radius: 5px; }
        button { padding: 10px; border: none; border-radius: 5px; cursor: pointer; }
        .add-btn { background: #28a745; color: white; }
        .add-btn:hover { background: #218838; }
        .edit-btn { background: #ffc107; color: black; }
        .edit-btn:hover { background: #e0a800; }
        .delete-btn { background: #dc3545; color: white; }
        .delete-btn:hover { background: #c82333; }
        .error { color: red; font-size: 14px; margin-bottom: 10px; }
        .success { color: green; font-size: 14px; margin-bottom: 10px; }
    </style>
</head>
<body>

<div class="container">
    <h1>Bienvenue, <?= htmlspecialchars($admin_prenom . ' ' . $admin_nom) ?> !</h1>
    <h2>Gestion des catégories</h2>

    <?php if (!empty($error_message)): ?>
        <p class="error"><?= htmlspecialchars($error_message) ?></p>
    <?php endif; ?>

    <?php if (!empty($success_message)): ?>
        <p class="success"><?= htmlspecialchars($success_message) ?></p>
    <?php endif; ?>

    <ul class="category-list">
        <?php foreach ($categories as $category): ?>
            <li onclick="redirectToCategory(<?= $category['category_id'] ?>)">
                <?= htmlspecialchars($category['category_name']) ?>
            </li>
        <?php endforeach; ?>
    </ul>

    <h3>Ajouter une catégorie</h3>
    <form method="POST">
        <input type="hidden" name="action" value="add">
        <input type="text" name="category_name" placeholder="Nom de la catégorie" required>
        <button type="submit" class="add-btn">Ajouter</button>
    </form>

    <h3>Modifier une catégorie</h3>
    <form method="POST">
        <input type="hidden" name="action" value="edit">
        <input type="text" name="category_name" placeholder="Nom actuel de la catégorie" required>
        <input type="text" name="new_category_name" placeholder="Nouveau nom" required>
        <button type="submit" class="edit-btn">Modifier</button>
    </form>

    <h3>Supprimer une catégorie</h3>
    <form method="POST" onsubmit="return confirmDelete()">
        <input type="hidden" name="action" value="delete">
        <input type="text" name="category_name" placeholder="Nom exact de la catégorie" required>
        <button type="submit" class="delete-btn">Supprimer</button>
    </form>

    <div style="margin-top: 20px;">
        <a href="manage_users.php" class="btn">Gérer les utilisateurs</a>
        <a href="historique.php" class="btn">Historique général</a>
        <a href="logout.php" class="btn" style="background: red;">Déconnexion</a>
    </div>
</div>

<script>
function redirectToCategory(id) {
    window.location.href = "category.php?id=" + id;
}

function confirmDelete() {
    return confirm("Êtes-vous sûr de vouloir supprimer cette catégorie ? Cette action est définitive et sera enregistrée.");
}
</script>

</body>
</html>
