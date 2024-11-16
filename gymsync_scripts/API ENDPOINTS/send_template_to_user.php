<?php
// send_template_to_user.php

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
    die("Connection failed: " . $conn->connect_error);
}

// Get data from the request
$template_id = $_POST['template_id'];
$member_id = $_POST['member_id']; // Use member_id instead of client_id

// Validate input
if (empty($template_id) || empty($member_id)) {
    echo json_encode(["success" => false, "message" => "Template ID and Member ID are required."]);
    exit;
}

// Insert the template into the user's assigned templates
$sql = "INSERT INTO workout_templates (template_id, member_id) VALUES (?, ?)";
$stmt = $conn->prepare($sql);
$stmt->bind_param("ii", $template_id, $member_id);

if ($stmt->execute()) {
    echo json_encode(["success" => true, "message" => "Template sent successfully!"]);
} else {
    echo json_encode(["success" => false, "message" => "Error: " . $stmt->error]);
}

// Close connections
$stmt->close();
$conn->close();
?>
