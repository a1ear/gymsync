<?php
header('Content-Type: application/json');
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET");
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

// Get member_id from query string
$member_id = isset($_GET['member_id']) ? intval($_GET['member_id']) : 0;

if ($member_id <= 0) {
    die(json_encode(array("success" => false, "error" => "Invalid member ID.")));
}

// Prepare the SQL statement to fetch feedback
$stmt = $conn->prepare("
    SELECT f.feedback_id, f.message, f.coach_id, f.template_id, wt.name AS template_name, c.username 
    FROM feedback f
    JOIN workout_templates wt ON f.template_id = wt.template_id
    JOIN coach c ON f.coach_id = c.coach_id
    WHERE f.member_id = ?
");
$stmt->bind_param("i", $member_id);

// Execute the statement
$stmt->execute();
$result = $stmt->get_result();

// Fetch all feedback
$feedbacks = [];
while ($row = $result->fetch_assoc()) {
    $feedbacks[] = [
        "id" => $row['feedback_id'],
        "coach_id" => $row['coach_id'],
        "template_id" => $row['template_id'],
        "template_name" => $row['template_name'],
        "username" => $row['username'], // Use username instead of coach_username
        "message" => $row['message'],
    ];
}

// Return the feedback as JSON
echo json_encode($feedbacks);

// Close the statement and connection
$stmt->close();
$conn->close();
?>
