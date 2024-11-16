<?php
header('Content-Type: application/json');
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
    die(json_encode(array("error" => "Connection failed: " . $conn->connect_error)));
}

// Ensure required data is provided
$data = json_decode(file_get_contents("php://input"), true);
if (!isset($data['template_id']) || !isset($data['action'])) {
    echo json_encode(array("error" => "Template ID and action are required."));
    exit;
}

$template_id = intval($data['template_id']);
$action = $data['action']; // Can be 'accept' or 'reject'

// Prepare SQL statement based on action
if ($action === 'accept') {
    $status = 'accepted';
} elseif ($action === 'reject') {
    $status = 'rejected';
} else {
    echo json_encode(array("error" => "Invalid action."));
    exit;
}

// Update the status of the workout template
$sql = "UPDATE workout_templates SET status = ? WHERE template_id = ?";
$stmt = $conn->prepare($sql);

if ($stmt === false) {
    echo json_encode(array("error" => "Failed to prepare statement: " . $conn->error));
    exit;
}

$stmt->bind_param("si", $status, $template_id);
if ($stmt->execute()) {
    echo json_encode(array("success" => true, "message" => "Workout template status updated successfully."));
} else {
    echo json_encode(array("error" => "Failed to update status: " . $stmt->error));
}

// Close the statement and connection
$stmt->close();
$conn->close();
?>
