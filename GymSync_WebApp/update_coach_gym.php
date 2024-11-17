<?php
session_start();

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

// Database connection configuration
$servername = "gymsync.helioho.st";
$username = "gymsync_aved";
$password = "Gymsync10";
$database = "gymsync_database.gymsync";

// Create connection
$conn = new mysqli($servername, $username, $password, $database);

if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

// Handle POST request to update the gym for the coach
if ($_SERVER["REQUEST_METHOD"] == "POST" && isset($_POST['coach_id'], $_POST['gym_id'])) {
    $coach_id = intval($_POST['coach_id']);
    $gym_id = intval($_POST['gym_id']);

    // Update coach's gym_id
    $sql_update_coach = "UPDATE coach SET gym_id = ? WHERE coach_id = ?";
    $stmt_update_coach = $conn->prepare($sql_update_coach);
    $stmt_update_coach->bind_param("ii", $gym_id, $coach_id);

    if ($stmt_update_coach->execute()) {
        $_SESSION['success_message'] = 'Gym updated successfully!'; // Set success message in session
    } else {
        $_SESSION['error_message'] = 'Failed to update coach gym: ' . $stmt_update_coach->error; // Set error message in session
    }

    // Redirect back to the coach dashboard page
    header("Location: coach_dashboard.php");
    exit();
}

// Close database connection
$conn->close();
?>
