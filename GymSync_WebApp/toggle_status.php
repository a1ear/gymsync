<?php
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

if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

if ($_SERVER["REQUEST_METHOD"] === "POST" && isset($_POST['member_id'], $_POST['current_status'])) {
    $member_id = intval($_POST['member_id']);
    $current_status = $_POST['current_status'];

    $new_status = ($current_status === 'active') ? 'inactive' : 'active';

    $update_status_sql = "UPDATE member SET status = ? WHERE member_id = ?";
    $stmt = $conn->prepare($update_status_sql);
    $stmt->bind_param("si", $new_status, $member_id);

    if ($stmt->execute()) {
        echo json_encode(['success' => true, 'status' => $new_status]);
    } else {
        echo json_encode(['success' => false, 'error' => $conn->error]);
    }
    $stmt->close();
}
$conn->close();
?>
