<?php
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

// Get member_id from request
$member_id = $_GET['member_id'];

// Validate input
if (empty($member_id)) {
    echo json_encode(["success" => false, "message" => "Member ID is required."]);
    exit;
}

// Fetch suggested workouts for the member
$sql = "SELECT * FROM workout_templates WHERE member_id = ?"; // Use your actual table name and columns
$stmt = $conn->prepare($sql);
$stmt->bind_param("i", $member_id);
$stmt->execute();
$result = $stmt->get_result();

$workouts = [];
while ($row = $result->fetch_assoc()) {
    $workouts[] = $row;
}

// Return the workouts as JSON
echo json_encode($workouts);

// Close connections
$stmt->close();
$conn->close();
?>
