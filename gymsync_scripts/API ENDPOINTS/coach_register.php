<?php

// Enable CORS
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

// Database connection configuration
$servername = "joshantmagbanua.helioho.st"; // Your MySQL server hostname
$username = "joshantmagbanua_gymsync"; // MySQL username
$password = "Magbanua10"; // MySQL password
$database = "joshantmagbanua_gymsync"; // MySQL database name

// Create a connection
$conn = new mysqli($servername, $username, $password, $database);

// Check for connection error
if ($conn->connect_error) {
    die('Connection Failed: ' . $conn->connect_error);
}

// Get data from the request (POST method)
$username = $_POST['username'];
$email = $_POST['email'];
$password = password_hash($_POST['password'], PASSWORD_BCRYPT); // Hash password
$birthday = $_POST['birthday'];
$sex = $_POST['sex'];
$specialty = $_POST['specialty'];

// Validation and insertion into the database
if (!empty($username) && !empty($email) && !empty($password) && !empty($birthday) && !empty($sex) && !empty($specialty)) {
    // Prepare the SQL statement to avoid SQL injection
    $stmt = $conn->prepare("INSERT INTO coach (username, email, password, birthday, sex, specialty) VALUES (?, ?, ?, ?, ?, ?)");
    $stmt->bind_param("ssssss", $username, $email, $password, $birthday, $sex, $specialty);
    
    // Execute the query and check for success
    if ($stmt->execute()) {
        echo json_encode(["status" => "success", "message" => "Coach registered successfully"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Error registering coach"]);
    }
    $stmt->close();
} else {
    echo json_encode(["status" => "error", "message" => "All fields are required"]);
}

// Close the database connection
$conn->close();

?>
