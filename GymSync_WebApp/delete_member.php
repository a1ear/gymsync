<?php
// Database connection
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

// Check if member_id is provided in the URL
if (isset($_GET['member_id'])) {
    $member_id = $_GET['member_id'];

    // SQL query to delete the member from the member table
    $sql = "DELETE FROM member WHERE member_id = ?";
    
    // Prepare the statement
    if ($stmt = $conn->prepare($sql)) {
        $stmt->bind_param("i", $member_id);
        
        // Execute the statement
        if ($stmt->execute()) {
            // Redirect to member_dashboard.php after deletion
            header("Location: home_page.php?page=member_dashboard");
            exit();
        } else {
            echo "Error deleting member: " . $conn->error;
        }
        
        $stmt->close();
    } else {
        echo "Error preparing query: " . $conn->error;
    }
} else {
    echo "Invalid request.";
}

// Close the connection
$conn->close();
?>
