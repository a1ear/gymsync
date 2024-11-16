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

// Ensure coach_id is provided
if (!isset($_GET['coach_id'])) {
    echo json_encode(array("error" => "Coach ID is required."));
    exit;
}

$coach_id = intval($_GET['coach_id']); // Ensure coach_id is treated as an integer

// Prepare the SQL statement to fetch workout templates for the coach, including 'sets'
$sql = "SELECT template_id, name, reps, sets, timesPerWeek, notes, coach_id, member_id, status 
        FROM workout_templates 
        WHERE coach_id = ?";
$stmt = $conn->prepare($sql);

if ($stmt === false) {
    echo json_encode(array("error" => "Failed to prepare statement: " . $conn->error));
    exit;
}

$stmt->bind_param("i", $coach_id);
$stmt->execute();
$result = $stmt->get_result();

// Fetch all workout templates for the coach
$templates = array();
while ($row = $result->fetch_assoc()) {
    $templates[] = $row;
}

// Return the JSON response with 'sets' included
echo json_encode($templates);

// Close the statement and connection
$stmt->close();
$conn->close();
?>
