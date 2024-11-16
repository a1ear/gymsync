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
    die(json_encode(array("success" => false, "error" => "Connection failed: " . $conn->connect_error)));
}

// Read input data
$data = json_decode(file_get_contents('php://input'), true);
$template_id = intval($data['template_id']);
$coach_id = intval($data['coach_id']);
$member_id = intval($data['member_id']);
$message = $conn->real_escape_string($data['message']); // Escape the message to prevent SQL injection

// Check if the template_id exists in workout_templates
$template_check_sql = "SELECT 1 FROM workout_templates WHERE template_id = ?";
$template_check_stmt = $conn->prepare($template_check_sql);
$template_check_stmt->bind_param("i", $template_id);
$template_check_stmt->execute();
$template_check_stmt->store_result();

if ($template_check_stmt->num_rows == 0) {
    echo json_encode(array("success" => false, "error" => "Template ID does not exist in workout_templates."));
    $template_check_stmt->close();
    $conn->close();
    exit();
}

$template_check_stmt->close();

// Prepare and bind the SQL statement to insert feedback
$stmt = $conn->prepare("INSERT INTO feedback (template_id, coach_id, member_id, message) VALUES (?, ?, ?, ?)");
$stmt->bind_param("iiis", $template_id, $coach_id, $member_id, $message); // Use $template_id instead of $workout_id

// Execute the statement
if ($stmt->execute()) {
    echo json_encode(array("success" => true));
} else {
    echo json_encode(array("success" => false, "error" => "Error: " . $stmt->error));
}

// Close the statement and connection
$stmt->close();
$conn->close();
?>
