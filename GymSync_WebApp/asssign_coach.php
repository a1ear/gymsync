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

// Get data from the form
$member_id = $_POST['member_id'];
$coach_id = $_POST['coach_id'];

// Update the member's coach
$update_sql = "UPDATE member SET coach_id = ? WHERE user_id = ?";
$stmt = $conn->prepare($update_sql);
$stmt->bind_param("ii", $coach_id, $member_id);

if ($stmt->execute()) {
    // Optionally, you can redirect back to the member dashboard
    header("Location: member_dashboard.php?success=1");
    exit();
} else {
    echo "Error: " . $stmt->error;
}

// Close the statement and connection
$stmt->close();
$conn->close();
?>
