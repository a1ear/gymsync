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

// Check the connection
if ($conn->connect_error) {
    die(json_encode(array('success' => false, 'message' => 'Connection failed: ' . $conn->connect_error)));
}

// Handle incoming GET request
if ($_SERVER['REQUEST_METHOD'] === 'GET') {
    $coach_id = isset($_GET['coach_id']) ? intval($_GET['coach_id']) : 0;

    if ($coach_id > 0) {
        // Adjust the SQL query according to your table structure
        $sql = "SELECT member_id, username FROM member WHERE coach_id = ?";
        $stmt = $conn->prepare($sql);
        $stmt->bind_param("i", $coach_id); // Bind the coach_id parameter
        $stmt->execute();
        $result = $stmt->get_result();

        $members = array();
        while ($row = $result->fetch_assoc()) {
            $members[] = $row; // Collect the results
        }
        echo json_encode($members);
    } else {
        echo json_encode(array('success' => false, 'message' => 'Invalid coach ID.'));
    }
} else {
    echo json_encode(array('success' => false, 'message' => 'Invalid request method.'));
}

$conn->close();
?>
