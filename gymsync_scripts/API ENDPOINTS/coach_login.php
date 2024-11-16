<?php
// Enable CORS
session_start();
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
    die(json_encode(["success" => false, "message" => "Database connection failed: " . $conn->connect_error]));
}

// Get the username and password from the POST request
$username = $_POST['username'] ?? '';
$password = $_POST['password'] ?? '';

// Validate input
if (empty($username) || empty($password)) {
    die(json_encode(["success" => false, "message" => "Username and password cannot be empty."]));
}

// Query to fetch the coach
$sql = "SELECT * FROM coach WHERE username = ?";
$stmt = $conn->prepare($sql);

// Check for statement preparation error
if (!$stmt) {
    die(json_encode(["success" => false, "message" => "SQL statement preparation failed: " . $conn->error]));
}

$stmt->bind_param("s", $username);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows > 0) {
    $row = $result->fetch_assoc();
    // Verify the password
    if (password_verify($password, $row['password'])) {
        // Password matches, send back coach details and set session
        $_SESSION['coach_id'] = $row['coach_id']; // Set the coach_id in session

        echo json_encode([
            "success" => true,
            "message" => "Coach login successful",
            "coach_id" => $row['coach_id'], // Return coach_id
            "username" => $row['username'],
            "birthday" => $row['birthday'],
            "sex" => $row['sex'],
            "specialty" => $row['specialty']
        ]);
    } else {
        // Invalid password
        echo json_encode(["success" => false, "message" => "Invalid password"]);
    }
} else {
    // Username not found
    echo json_encode(["success" => false, "message" => "Invalid coach username"]);
}

$stmt->close();
$conn->close();
?>
