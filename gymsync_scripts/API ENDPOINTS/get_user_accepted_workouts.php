<?php
header('Content-Type: application/json');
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

// Check connection
if ($conn->connect_error) {
    die(json_encode(array("error" => "Connection failed: " . $conn->connect_error)));
}

// Ensure member_id is provided
if (!isset($_GET['member_id'])) {
    echo json_encode(array("error" => "Member ID is required."));
    exit;
}

$member_id = intval($_GET['member_id']); // Ensure member_id is treated as an integer

// Prepare the SQL statement to fetch accepted workouts for the member
$sql = "SELECT wt.template_id, wt.name, wt.reps, wt.sets, wt.timesPerWeek, wt.notes
        FROM workout_templates wt 
        WHERE wt.member_id = ? AND wt.status = 'accepted'"; // Filter by accepted status
$stmt = $conn->prepare($sql);

if ($stmt === false) {
    echo json_encode(array("error" => "Failed to prepare statement: " . $conn->error));
    exit;
}

$stmt->bind_param("i", $member_id);
$stmt->execute();
$result = $stmt->get_result();

// Fetch all accepted workouts for the member
$workouts = array();
while ($row = $result->fetch_assoc()) {
    $workouts[] = $row;
}

// Return the JSON response with data or a message if no workouts are found
if (empty($workouts)) {
    echo json_encode(array("success" => false, "message" => "No accepted workouts found."));
} else {
    echo json_encode(array("success" => true, "data" => $workouts));
}

// Close the statement and connection
$stmt->close();
$conn->close();
?>
