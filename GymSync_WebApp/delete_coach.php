<?php
session_start();

// Check if the user is logged in
if (!isset($_SESSION['loggedin']) || $_SESSION['loggedin'] !== true) {
    header("Location: login.php");
    exit;
}

// Allow only admin or manager to access
$role = $_SESSION['role'] ?? '';
if (!in_array($role, ['admin', 'manager'])) {
    echo "Access denied: You do not have the required privileges.";
    exit;
}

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

// Check if coach_id is provided in the POST request
if ($_SERVER["REQUEST_METHOD"] === "POST" && isset($_POST['coach_id'])) {
    $coach_id = intval($_POST['coach_id']);
    
    // Mark the coach as deleted
    $sql_delete = "UPDATE coach SET is_deleted = 1 WHERE coach_id = ?";
    $stmt = $conn->prepare($sql_delete);
    $stmt->bind_param("i", $coach_id);

    if ($stmt->execute()) {
        // Redirect based on role
        if ($role === 'admin') {
            header("Location: admin_homepage.php?page=coach_dashboard");
        } elseif ($role === 'manager') {
            header("Location: home_page.php?page=coach_dashboard"); // Updated to match manager-side functionality
        }
        exit;
    } else {
        echo "<script>
                alert('Failed to delete coach: " . $stmt->error . "');
                window.history.back();
              </script>";
    }

    $stmt->close();
} else {
    echo "<script>
            alert('Invalid request.');
            window.history.back();
          </script>";
}

// Close database connection
$conn->close();
?>
