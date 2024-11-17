<?php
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

// Check the connection
if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

// Check if form data is submitted
if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $admin_user = $_POST['username'];
    $admin_pass = $_POST['password'];

    // SQL query to fetch admin data securely
    $stmt = $conn->prepare("SELECT admin_id, password, role FROM admin WHERE username = ?");
    if ($stmt === false) {
        die("MySQL prepare statement failed: " . $conn->error);
    }

    $stmt->bind_param("s", $admin_user);
    $stmt->execute();

    // Fetch result
    $result = $stmt->get_result();

    if ($result->num_rows > 0) {
        $row = $result->fetch_assoc();
        $stored_password = $row['password'];
        $role = $row['role'];

        // Compare plaintext password for admin
        if ($admin_pass === $stored_password) {
            // Set session variables for admin
            $_SESSION['loggedin'] = true;
            $_SESSION['admin_loggedin'] = true; // Specific for admin
            $_SESSION['admin_username'] = $admin_user;
            $_SESSION['role'] = $role;
            $_SESSION['admin_id'] = $row['admin_id'];

            // Redirect to admin homepage
            header("Location: admin_homepage.php?page=admin_dashboard");
            exit();
        } else {
            echo "<script>alert('Invalid username or password');</script>";
        }
    } else {
        echo "<script>alert('Invalid username or password');</script>";
    }

    $stmt->close();
}

$conn->close();
?>
