<?php
// Database connection
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

$servername = "gymsync.helioho.st"; // Your MySQL server hostname
$username = "gymsync_aved"; // MySQL username
$password = "Gymsync10"; // MySQL password
$database = "gymsync_database.gymsync"; // MySQL database name

$conn = new mysqli($servername, $username, $password, $database);

if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

// Check if the form was submitted
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // Get POST data
    $gym_name = $_POST['gym_name']; 
    $gym_address = $_POST['gym_address'];
    $gym_contact_number = $_POST['gym_contact_number'];
    $gym_operating_hours = $_POST['gym_operating_hours'];
    $gym_monthly_fee = $_POST['gym_monthly_fee'];

    // Validate inputs
    if (empty($gym_name) || empty($gym_address) || empty($gym_contact_number) || empty($gym_operating_hours) || empty($gym_monthly_fee)) {
        echo "All fields are required!";
        exit;
    }

    // Insert gym details into the gyms table
    $sql = "
        INSERT INTO gyms (gym_name, gym_address, gym_contact_number, gym_operating_hours, gym_monthly_fee) 
        VALUES (?, ?, ?, ?, ?)
    ";
    $stmt = $conn->prepare($sql);
    $stmt->bind_param("ssssd", $gym_name, $gym_address, $gym_contact_number, $gym_operating_hours, $gym_monthly_fee);

    if ($stmt->execute()) {
        header("Location: admin_homepage.php?page=gym_add&success=1");
        exit();
    } else {
        echo "Error adding gym: " . $conn->error;
    }
}
?>
