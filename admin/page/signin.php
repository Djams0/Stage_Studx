<?php
session_start();
include(__DIR__ . '/../includes/db.php');

if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $email = trim($_POST["email"]);
    $password = trim($_POST["password"]);

    // ✅ Vérification de l'accès temporaire
    if ($email === "admin@admin.ad" && $password === "admin@123@test") {
        $_SESSION['admin_id'] = 9999; // ID fictif pour l'admin temporaire
        $_SESSION['admin_nom'] = "Admin";
        $_SESSION['admin_prenom'] = "Temp";
        header("Location: dashboard.php");
        exit();
    }

    if (!empty($email) && !empty($password)) {
        $stmt = $pdo->prepare("SELECT * FROM admin WHERE email = :email AND statut = 'admin'");
        $stmt->execute(['email' => $email]);
        $user = $stmt->fetch(PDO::FETCH_ASSOC);

        if ($user && password_verify($password, $user['mdp'])) {
            $_SESSION['admin_id'] = $user['id'];
            $_SESSION['admin_nom'] = $user['nom'];
            $_SESSION['admin_prenom'] = $user['prenom'];
            header("Location: dashboard.php");
            exit();
        } else {
            $error = "Email ou mot de passe incorrect.";
        }
    } else {
        $error = "Veuillez remplir tous les champs.";
    }
}
?>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Connexion Admin</title>
    <style>
        body { font-family: Arial, sans-serif; background: #f4f4f4; display: flex; justify-content: center; align-items: center; height: 100vh; }
        .container { background: white; padding: 20px; border-radius: 8px; box-shadow: 0px 0px 10px 0px rgba(0,0,0,0.1); width: 350px; }
        input { width: 100%; padding: 10px; margin: 10px 0; border: 1px solid #ddd; border-radius: 5px; }
        button { width: 100%; padding: 10px; background: #28a745; color: white; border: none; border-radius: 5px; cursor: pointer; }
        button:hover { background: #218838; }
        .error { color: red; font-size: 14px; text-align: center; }
    </style>
</head>
<body>

<div class="container">
    <h2>Connexion Admin</h2>
    <?php if (isset($error)) echo "<p class='error'>$error</p>"; ?>
    <form id="loginForm" method="POST">
        <input type="email" name="email" placeholder="Email" required>
        <input type="password" name="password" placeholder="Mot de passe" required>
        <button type="submit">Se connecter</button>
    </form>
</div>

<script>
document.getElementById("loginForm").onsubmit = function(event) {
    let email = document.querySelector('input[name="email"]').value;
    let password = document.querySelector('input[name="password"]').value;
    if (email.trim() === "" || password.trim() === "") {
        event.preventDefault();
        alert("Veuillez remplir tous les champs !");
    }
};
</script>

</body>
</html>
