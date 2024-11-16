<?php
header('Content-Type: application/json');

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
    die(json_encode(["success" => false, "message" => "Connection failed: " . $conn->connect_error]));
}

// Check if the user is logged in
if (!isset($_SESSION['coach_id'])) {
    echo json_encode(["success" => false, "message" => "User not logged in."]);
    exit;
}

// Fetch the coach_id from the session
$coach_id = $_SESSION['coach_id'];

// Prepare and execute the query
$sql = "SELECT username, email, birthday, sex, specialty FROM coach WHERE coach_id = ?";
$stmt = $conn->prepare($sql);
$stmt->bind_param("i", $coach_id);
$stmt->execute();
$result = $stmt->get_result();

// Check if the coach exists
if ($result->num_rows > 0) {
    $coach_data = $result->fetch_assoc();
    echo json_encode(["success" => true, "data" => $coach_data]);
} else {
    echo json_encode(["success" => false, "message" => "No coach found."]);
}

// Close the connection
$stmt->close();
$conn->close();
?>
