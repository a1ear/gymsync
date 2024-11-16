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

// Get coach_id from the request
$coach_id = isset($_GET['coach_id']) ? intval($_GET['coach_id']) : 0; // Default to 0 if not provided

if ($coach_id > 0) {
    // Prepare the SQL statement to fetch active members assigned to the coach
    $query = "SELECT member_id, username, goal, height, weight 
              FROM member 
              WHERE coach_id = ? AND status = 'active'"; // Filter by active status
    $stmt = $conn->prepare($query);
    
    // Bind the coach_id parameter to the statement
    $stmt->bind_param("i", $coach_id); // Use the provided coach_id
    $stmt->execute();
    $result = $stmt->get_result();

    $members = []; // Array to hold members data
    while ($row = $result->fetch_assoc()) {
        $members[] = [
            'member_id' => $row['member_id'],
            'username' => $row['username'],
            'goal' => $row['goal'],
            'height' => $row['height'],
            'weight' => $row['weight'],
        ];
    }

    // Return members data
    echo json_encode(['success' => true, 'data' => $members]);
} else {
    // If coach_id is invalid
    echo json_encode(['success' => false, 'data' => [], 'message' => 'Invalid coach ID']);
}

// Close the database connection
$conn->close();
?>
