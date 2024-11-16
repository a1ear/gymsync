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

// Query to fetch the user
$sql = "SELECT * FROM member WHERE username = ?"; // Updated table name to 'member'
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
        // Password matches, send back user details and set session
        $_SESSION['member_id'] = $row['member_id']; // Set the member_id in session

        echo json_encode([
            "success" => true,
            "message" => "User login successful",
            "member_id" => $row['member_id'],
            "username" => $row['username'],
            "sex" => $row['sex'],       // Ensure this field exists in your database
            "email" => $row['email'],   // Ensure this field exists in your database
            "birthday" => $row['birthday'], // Ensure this field exists in your database
            "height" => $row['height'], // Ensure this field exists in your database
            "weight" => $row['weight']  // Ensure this field exists in your database
        ]);
    } else {
        // Invalid password
        echo json_encode(["success" => false, "message" => "Invalid password"]);
    }
} else {
    // Username not found
    echo json_encode(["success" => false, "message" => "Invalid username"]);
}

$stmt->close();
$conn->close();
?>
