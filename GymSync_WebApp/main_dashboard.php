<?php
// Start the session at the very beginning of the PHP file
session_start();

// Check if the user is logged in
if (!isset($_SESSION['loggedin']) || $_SESSION['loggedin'] !== true) {
    // If not logged in, redirect to the login page
    header("Location: login.php");
    exit();
}

// Set default values if the session variables aren't set
$username = isset($_SESSION['username']) ? htmlspecialchars($_SESSION['username']) : "User";
$gym_name = isset($_SESSION['gym_name']) ? htmlspecialchars($_SESSION['gym_name']) : "Gym";
$role = isset($_SESSION['role']) ? htmlspecialchars($_SESSION['role']) : "Manager"; // Assuming this is set on login

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

// Database connection configuration
$servername = "gymsync.helioho.st"; // Your MySQL server hostname
$username_db = "gymsync_aved"; // MySQL username
$password_db = "Gymsync10"; // MySQL password
$database = "gymsync_database.gymsync"; // MySQL database name

// Create connection
$conn = new mysqli($servername, $username_db, $password_db, $database);

// Check connection
if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

// Query to count total active members
$sql_members = "SELECT COUNT(*) AS total_members FROM member WHERE status = 'active'";
$result_members = $conn->query($sql_members);

// Initialize total_members
$total_members = 0;

if ($result_members) {
    $row_members = $result_members->fetch_assoc();
    $total_members = $row_members['total_members'];
}

// Query to count total coaches
$sql_coaches = "SELECT COUNT(*) AS total_coaches FROM coach";
$result_coaches = $conn->query($sql_coaches);

// Initialize total_coaches
$total_coaches = 0;

if ($result_coaches) {
    $row_coaches = $result_coaches->fetch_assoc();
    $total_coaches = $row_coaches['total_coaches'];
}

// Close the database connection
$conn->close();
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Main Dashboard</title>
    <link rel="stylesheet" href="stylesheet/style_dashboard.css">
</head>
<body>
    <!-- Card Container -->
    <div class="card-container">
        <!-- Welcome Card -->
        <div class="card welcome-card">
            <h3>Welcome Manager <?php echo $username; ?>, This is the dashboard!</h3>
            <p>We're glad to have you back. Explore the dashboard to manage your gym effectively.</p>
        </div>

        <!-- Total Members Card -->
        <div class="card">
            <h3>Total of Members</h3>
            <p class="active-members"><?php echo $total_members; ?> Active Members</p>
        </div>

        <!-- Total Coaches Card -->
        <div class="card">
            <h3>Total of Coaches</h3>
            <p class="active-coaches"><?php echo $total_coaches; ?> Coaches Available</p>
        </div>

        <!-- Reports & Analytics Card -->
        <div class="card">
            <h3>Member Progress</h3>
            <p>Access detailed Member Progress for all members.</p>
            <a href="home_page.php?page=view_progress">View Progress</a>
        </div>
    </div>

</body>
</html>
