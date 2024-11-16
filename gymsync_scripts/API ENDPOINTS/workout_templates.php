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

// Handle incoming POST request
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $data = json_decode(file_get_contents("php://input"), true);

    // Validate incoming data
    if (isset($data['name'], $data['reps'], $data['sets'], $data['timesPerWeek'], $data['notes'], $data['coach_id'], $data['member_id'])) {
        $name = trim($data['name']);
        $reps = (int)$data['reps'];
        $sets = (int)$data['sets']; // Accept sets
        $timesPerWeek = (int)$data['timesPerWeek'];
        $notes = trim($data['notes']);
        $coach_id = (int)$data['coach_id'];
        $member_id = (int)$data['member_id']; // Get the member ID

        // Check for valid values
        if ($reps < 0 || $sets < 0 || $timesPerWeek < 0 || $coach_id <= 0 || $member_id <= 0) {
            echo json_encode(array('success' => false, 'message' => 'Invalid input values.'));
            exit;
        }

        // Prepare the SQL statement to insert the template
        $stmt = $conn->prepare("INSERT INTO workout_templates (name, reps, sets, timesPerWeek, notes, coach_id, member_id, status) VALUES (?, ?, ?, ?, ?, ?, ?, 'pending')");
        if ($stmt) {
            $stmt->bind_param("siisiii", $name, $reps, $sets, $timesPerWeek, $notes, $coach_id, $member_id);
            
            if ($stmt->execute()) {
                echo json_encode(array('success' => true, 'message' => 'Workout template saved.'));
            } else {
                echo json_encode(array('success' => false, 'message' => 'Failed to save template: ' . $stmt->error));
            }
            $stmt->close();
        } else {
            echo json_encode(array('success' => false, 'message' => 'Failed to prepare SQL statement.'));
        }
    } else {
        echo json_encode(array('success' => false, 'message' => 'Invalid input data.'));
    }
} else {
    echo json_encode(array('success' => false, 'message' => 'Invalid request method.'));
}

// Close the database connection
$conn->close();
?>
