<?php
session_start();

if ($_SERVER["REQUEST_METHOD"] === "POST") {
    // Capture POST data
    $manager_id = intval($_POST['manager_id']);
    $gym_name = trim($_POST['gym_name']);

    if (empty($manager_id) || empty($gym_name)) {
        $_SESSION['message'] = "Invalid data provided.";
        header("Location: admin_homepage.php?page=gym_manager");
        exit;
    }

    // Database connection configuration
    $servername = "gymsync.helioho.st";
    $username = "gymsync_aved";
    $password = "Gymsync10";
    $database = "gymsync_database.gymsync"; 

    // Create connection
    $conn = new mysqli($servername, $username, $password, $database);

    if ($conn->connect_error) {
        die("Database connection failed: " . $conn->connect_error);
    }

    // Get gym_id for gym_name
    $sql = "SELECT gym_id FROM gyms WHERE gym_name = ?";
    $stmt = $conn->prepare($sql);
    $stmt->bind_param("s", $gym_name);
    $stmt->execute();
    $stmt->bind_result($gym_id);
    $stmt->fetch();
    $stmt->close();

    if (!$gym_id) {
        $_SESSION['message'] = "Error: Gym not found.";
        header("Location: admin_homepage.php?page=gym_manager");
        exit;
    }

    // Update gym manager data
    $update_sql = "UPDATE gym_manager SET gym_id = ? WHERE manager_id = ?";
    $stmt = $conn->prepare($update_sql);
    $stmt->bind_param("ii", $gym_id, $manager_id);

    if ($stmt->execute()) {
        $_SESSION['message'] = "Gym Manager updated successfully!";
    } else {
        $_SESSION['message'] = "Error updating Gym Manager.";
    }

    $stmt->close();
    $conn->close();

    header("Location: admin_homepage.php?page=gym_manager");
    exit;
}
