<?php
// Start session if not already started
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

// Check if the user is logged in
if (!isset($_SESSION['loggedin']) || $_SESSION['loggedin'] !== true) {
    header("Location: login.php");
    exit;
}

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

// Database connection configuration
$servername = "gymsync.helioho.st"; // Your MySQL server hostname
$username = "gymsync_aved"; // MySQL username
$password = "Gymsync10"; // MySQL password
$database = "gymsync_database.gymsync"; // MySQL database name

// Create connection
$conn = new mysqli($servername, $username, $password, $database);

if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

// Check if ID is passed
if (isset($_GET['id'])) {
    $manager_id = intval($_GET['id']); // Ensure `manager_id` is sanitized

    // Update `is_deleted` field
    $sql = "UPDATE gym_manager SET is_deleted = 1 WHERE manager_id = ?";
    $stmt = $conn->prepare($sql);
    $stmt->bind_param("i", $manager_id);

    if ($stmt->execute()) {
        header("Location: admin_homepage.php?page=gym_manager");
        exit;
    } else {
        echo "Error deleting manager: " . $stmt->error;
    }

    $stmt->close();
} else {
    echo "Invalid request. No ID specified.";
}

$conn->close();
?>
