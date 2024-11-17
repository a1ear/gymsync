<?php
// Start the session if not already started
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

// Check if the user is logged in as an admin
if (!isset($_SESSION['admin_loggedin']) || $_SESSION['admin_loggedin'] !== true) {
    // If not logged in as admin, redirect to the admin login page
    header("Location: login_admin.php");
    exit();
}

// Set default values if the session variables aren't set
$admin_username = isset($_SESSION['admin_username']) ? htmlspecialchars($_SESSION['admin_username']) : "Admin";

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
$sql_coaches = "SELECT COUNT(*) AS total_coaches FROM coach WHERE is_deleted = 0"; // Ensure non-deleted coaches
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
    <title>Admin Dashboard</title>
    <link rel="stylesheet" href="stylesheet/style_dashboard.css">
</head>
<body>
    <!-- Card Container -->
    <div class="card-container">
        <!-- Welcome Card -->
        <div class="card welcome-card">
            <h3>Welcome <?php echo $admin_username; ?> to the Admin Dashboard!</h3>
            <p>Manage gyms, coaches, and oversee gym performance.</p>
        </div>

        <!-- Total Members Card -->
        <div class="card">
            <h3>Total Members</h3>
            <p class="active-members"><?php echo $total_members; ?> Active Members</p>
        </div>

        <!-- Total Coaches Card -->
        <div class="card">
            <h3>Total Coaches</h3>
            <p class="active-coaches"><?php echo $total_coaches; ?> Coaches Available</p>
        </div>

        <!-- Reports & Analytics Card -->
        <div class="card">
            <h3>Member Progress</h3>
            <p>Access detailed Member Progress for all members.</p>
            <a href="admin_homepage.php?page=view_progress">View Progress</a>
        </div>

        <!-- Manage Gyms Card -->
        <div class="card">
            <h3>Manage Gyms</h3>
            <p>Add new gyms or view existing gyms under your administration.</p>
            <a href="manage_gyms.php">Go to Gyms</a>
        </div>
    </div>
</body>
</html>
