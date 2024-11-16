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

// Check if member_id is set in GET request
if (!isset($_GET['member_id'])) {
    echo json_encode(['success' => false, 'message' => 'member_id parameter is missing.']);
    exit; // Stop execution if member_id is not provided
}

$member_id = $_GET['member_id'];

// Prepare and execute the query
$stmt = $conn->prepare("SELECT workout_date, weight, workouts_per_day FROM user_progress WHERE member_id = ?");
if ($stmt === false) {
    die(json_encode(['success' => false, 'message' => 'Failed to prepare SQL statement.']));
}

$stmt->bind_param("i", $member_id);
$stmt->execute();
$result = $stmt->get_result();

$data = [];
while ($row = $result->fetch_assoc()) {
    $data[] = $row;
}

// Return data in JSON format
header('Content-Type: application/json');
echo json_encode(['success' => true, 'data' => $data]);

// Close the connections
$stmt->close();
$conn->close();
?>