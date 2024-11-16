<?php
error_reporting(E_ALL);
ini_set('display_errors', 1);

// Enable CORS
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

// Check connection
if ($conn->connect_error) {
    die(json_encode(['success' => false, 'message' => 'Connection failed: ' . $conn->connect_error]));
}

// Get data from POST request
$member_id = $_POST['member_id'] ?? null;
$weight = $_POST['weight'] ?? null;
$workouts_per_day = $_POST['workouts_per_day'] ?? null;  // Use workouts_per_day
$workout_date = $_POST['workout_date'] ?? null;

// Check for missing parameters
if (!$member_id || !$weight || !$workouts_per_day || !$workout_date) {
    die(json_encode(['success' => false, 'message' => 'Missing required parameters.']));  // Ensure all fields are received
}

// Prepare and bind
$stmt = $conn->prepare("INSERT INTO user_progress (member_id, workout_date, weight, workouts_per_day) VALUES (?, ?, ?, ?)");
if ($stmt === false) {
    die(json_encode(['success' => false, 'message' => 'Failed to prepare SQL statement. Error: ' . $conn->error]));
}

$stmt->bind_param("isdi", $member_id, $workout_date, $weight, $workouts_per_day);  // Ensure types match

// Execute the query
if ($stmt->execute()) {
    echo json_encode(['success' => true, 'message' => 'Progress updated successfully.']);
} else {
    echo json_encode(['success' => false, 'message' => 'Error: ' . $stmt->error]);
}

// Close the connections
$stmt->close();
$conn->close();
?>
