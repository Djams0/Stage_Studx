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

$logFile = "../logs/admin_actions.log";

// Vérifie si le fichier existe
if (!file_exists($logFile)) {
    die("Le fichier de logs n'existe pas.");
}

// Fonction pour parser une ligne de log
function parseLog($log) {
    preg_match('/\[(.*?)\] (.*?) - ACTION: (.*?) - DETAILS: (.*)/', $log, $matches);
    if ($matches) {
        return [
            'date' => $matches[1],
            'timestamp' => strtotime($matches[1]), // Convertir la date en timestamp
            'user' => $matches[2],
            'action' => $matches[3],
            'details' => $matches[4]
        ];
    }
    return null;
}

// Lire le fichier ligne par ligne
$logs = file($logFile, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
$parsedLogs = array_map('parseLog', $logs);

// Supprimer les entrées nulles (si un log est mal formaté)
$parsedLogs = array_filter($parsedLogs);

// Trier du plus récent au plus ancien
usort($parsedLogs, function ($a, $b) {
    return $b['timestamp'] - $a['timestamp'];
});
?>

<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <title>Logs du Système</title>
    <link rel="stylesheet" href="styles.css">
</head>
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
        background-color: #f4f4f4;
        margin: 20px;
        padding: 0;
    }

    .container {
        max-width: 800px;
        margin: auto;
        background: white;
        padding: 20px;
        border-radius: 8px;
        box-shadow: 0 0 10px rgba(0, 0, 0, 0.1);
    }

    h2 {
        text-align: center;
        color: #333;
    }

    label {
        font-weight: bold;
    }

    select {
        margin-bottom: 15px;
        padding: 5px;
    }

    table {
        width: 100%;
        border-collapse: collapse;
        margin-top: 10px;
    }

    th, td {
        border: 1px solid #ddd;
        padding: 10px;
        text-align: left;
    }

    th {
        background-color: #007BFF;
        color: white;
    }

    tr:nth-child(even) {
        background-color: #f9f9f9;
    }

    tr:hover {
        background-color: #f1f1f1;
    }

    /* Couleurs spécifiques pour chaque type d'action */
    .log-row[data-action="Ajout"] td {
        background-color: #d4edda;
    }

    .log-row[data-action="Suppression"] td {
        background-color: #f8d7da;
    }

    .log-row[data-action="Modification"] td {
        background-color: #fff3cd;
    }

</style>
<header>
    <nav>
        <a href="dashboard.php" class="back-button">
            <i class="fas fa-arrow-left"></i> Retour
        </a>
    </nav>
</header>
<body>
    <div class="container">
        <h2>Historique des Actions</h2>

        <!-- Filtrage des logs -->
        <label for="filter">Filtrer par action :</label>
        <select id="filter">
            <option value="Tous">Tous</option>
            <option value="Ajout">Ajout</option>
            <option value="Suppression">Suppression</option>
            <option value="Modification">Modification</option>
        </select>

        <table>
            <thead>
                <tr>
                    <th>Date</th>
                    <th>Utilisateur</th>
                    <th>Action</th>
                    <th>Détails</th>
                </tr>
            </thead>
            <tbody id="logTable">
                <?php foreach ($parsedLogs as $log): ?>
                    <tr class="log-row" data-action="<?= htmlspecialchars($log['action']) ?>">
                        <td><?= htmlspecialchars($log['date']) ?></td>
                        <td><?= htmlspecialchars($log['user']) ?></td>
                        <td><?= htmlspecialchars($log['action']) ?></td>
                        <td><?= htmlspecialchars($log['details']) ?></td>
                    </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>

    <script>
        document.addEventListener("DOMContentLoaded", function () {
            const filterSelect = document.getElementById("filter");
            const rows = document.querySelectorAll(".log-row");

            filterSelect.addEventListener("change", function () {
                const selectedAction = this.value;

                rows.forEach(row => {
                    if (selectedAction === "Tous" || row.dataset.action === selectedAction) {
                        row.style.display = "";
                    } else {
                        row.style.display = "none";
                    }
                });
            });
        });
    </script>

</body>
</html>