<?php
// db.php

// Database connection details
$host = "127.0.0.1";
$dbname = "studx";
$username = "root";
$password = "";

try {
    // Create a PDO instance to connect to the database
    $pdo = new PDO("mysql:host=$host;dbname=$dbname;charset=utf8mb4", $username, $password);

    // Set PDO options to enable error handling via exceptions
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    // Set the default fetch mode to associative arrays
    $pdo->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);

    // Uncomment the following line for debugging (do not use in production)
    // echo "Database connection established successfully.";
} catch (PDOException $e) {
    // Display an error message if the connection fails
    die("Database connection error: " . $e->getMessage());
}

