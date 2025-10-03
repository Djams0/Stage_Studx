<?php
session_start();

// Vérifie si un administrateur est connecté
if (isset($_SESSION['admin_id'])) {
    // Récupérer les informations de l'admin
    $admin_nom = $_SESSION['admin_nom'] ?? 'Admin';
    $admin_prenom = $_SESSION['admin_prenom'] ?? '';

    // Enregistrer l'action de déconnexion dans le fichier de logs
    $logFile = __DIR__ . '/../logs/admin_actions.log';
    $timestamp = date("Y-m-d H:i:s");
    $logMessage = "[$timestamp] $admin_nom $admin_prenom - ACTION: Déconnexion - DETAILS: L'administrateur s'est déconnecté.\n";
    file_put_contents($logFile, $logMessage, FILE_APPEND);
}

// Détruire la session
session_unset();
session_destroy();

// Redirection vers la page de connexion
header("Location: signin.php");
exit();
?>
