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

// Fonction de journalisation des actions des admins
function logAdminAction($admin_nom, $admin_prenom, $action, $details) {
    $logFile = __DIR__ . '/../logs/admin_actions.log';
    $timestamp = date("Y-m-d H:i:s");
    $logMessage = "[$timestamp] $admin_nom $admin_prenom - ACTION: $action - DETAILS: $details\n";
    
    file_put_contents($logFile, $logMessage, FILE_APPEND);
}

// Ajouter un administrateur/employé
if ($_SERVER["REQUEST_METHOD"] == "POST" && isset($_POST["add_user"])) {
    $nom = trim($_POST["nom"]);
    $prenom = trim($_POST["prenom"]);
    $email = strtolower(trim($_POST["email"])); // Mise en minuscule pour éviter les doublons
    $mdp = trim($_POST["mdp"]);
    $statut = $_POST["statut"];

    try {
        // Vérification des champs
        if (empty($nom) || empty($prenom) || empty($email) || empty($mdp)) {
            throw new Exception("Tous les champs sont obligatoires.");
        }

        // Vérification du format de l'email
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            throw new Exception("Adresse e-mail invalide.");
        }

        // Vérification si l'email existe déjà (insensible à la casse)
        $stmt = $pdo->prepare("SELECT id FROM admin WHERE LOWER(email) = LOWER(?)");
        $stmt->execute([$email]);
        if ($stmt->fetch()) {
            throw new Exception("Cet email est déjà utilisé. Veuillez en choisir un autre.");
        }

        // Hash du mot de passe
        $hashed_mdp = password_hash($mdp, PASSWORD_BCRYPT);

        // Insertion de l'utilisateur
        $stmt = $pdo->prepare("INSERT INTO admin (nom, prenom, email, mdp, statut) VALUES (?, ?, ?, ?, ?)");
        if (!$stmt->execute([$nom, $prenom, $email, $hashed_mdp, $statut])) {
            throw new Exception("Erreur lors de l'ajout de l'utilisateur.");
        }

        logAdminAction($admin_nom, $admin_prenom, "Ajout", "Ajout d'un $statut: $nom $prenom ($email)");
        $success_message = "Utilisateur ajouté avec succès.";
    } catch (Exception $e) {
        $error_message = $e->getMessage();
    }
}

// Supprimer un utilisateur
if (isset($_GET["delete"])) {
    $id = intval($_GET["delete"]);
    
    try {
        $stmt = $pdo->prepare("DELETE FROM admin WHERE id = ?");
        if ($stmt->execute([$id])) {
            logAdminAction($admin_nom, $admin_prenom, "Suppression", "Suppression de l'utilisateur ID $id");
            $success_message = "Utilisateur supprimé.";
        } else {
            throw new Exception("Erreur lors de la suppression.");
        }
    } catch (Exception $e) {
        $error_message = $e->getMessage();
    }
}

// Récupération des utilisateurs avec gestion des erreurs
try {
    $stmt = $pdo->query("SELECT * FROM admin ORDER BY statut DESC, nom ASC");
    $users = $stmt->fetchAll(PDO::FETCH_ASSOC);

    if ($users === false) {
        $users = []; // S'assurer que $users est un tableau vide
    }
} catch (PDOException $e) {
    $error_message = "Erreur lors de la récupération des utilisateurs: " . $e->getMessage();
    $users = [];
}
?>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <title>Gestion des utilisateurs</title>
    <style>
        header {
            background-color: rgb(159, 110, 255);
            padding: 10px 20px;
            border-radius: 5px;
            margin-bottom: 25px;
        }
        nav {
            display: flex;
            align-items: center;
            justify-content: space-between;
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
        body { font-family: Arial, sans-serif; }
        .container { width: 80%; margin: auto; }
        table { width: 100%; border-collapse: collapse; margin-top: 20px; }
        th, td { border: 1px solid #ddd; padding: 10px; text-align: left; }
        th { background-color: #f4f4f4; }
        .success { color: green; }
        .error { color: red; }
    </style>
</head>
<header>
    <nav>
        <a href="dashboard.php" class="back-button">
            <i class="fas fa-arrow-left"></i> Retour
        </a>
    </nav>
</header>
<body>

<div class="container">
    <h2>Gestion des administrateurs et employés</h2>
    <p>Connecté en tant que : <strong><?= htmlspecialchars($admin_nom . " " . $admin_prenom) ?></strong></p>

    <?php if ($error_message): ?><p class="error"><?= htmlspecialchars($error_message) ?></p><?php endif; ?>
    <?php if ($success_message): ?><p class="success"><?= htmlspecialchars($success_message) ?></p><?php endif; ?>

    <h3>Ajouter un utilisateur</h3>
    <form method="post">
        <label>Nom :</label>
        <input type="text" name="nom" required>
        <label>Prénom :</label>
        <input type="text" name="prenom" required>
        <label>Email :</label>
        <input type="email" name="email" required>
        <label>Mot de passe :</label>
        <input type="password" name="mdp" required>
        <label>Statut :</label>
        <select name="statut">
            <option value="admin">Admin</option>
            <option value="employe">Employé</option>
        </select>
        <button type="submit" name="add_user">Ajouter</button>
    </form>

    <h3>Liste des utilisateurs</h3>
    <table>
        <tr>
            <th>ID</th>
            <th>Nom</th>
            <th>Prénom</th>
            <th>Email</th>
            <th>Statut</th>
            <th>Actions</th>
        </tr>
        <?php foreach ($users as $user): ?>
            <tr>
                <td><?= $user["id"] ?></td>
                <td><?= htmlspecialchars($user["nom"]) ?></td>
                <td><?= htmlspecialchars($user["prenom"]) ?></td>
                <td><?= htmlspecialchars($user["email"]) ?></td>
                <td><?= $user["statut"] ?></td>
                <td>
                    <a href="?delete=<?= $user["id"] ?>" onclick="return confirm('Supprimer cet utilisateur ?')">🗑 Supprimer</a>
                </td>
            </tr>
        <?php endforeach; ?>
    </table>
</div>

</body>
</html>
