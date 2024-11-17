<?php
// Start the session only if it's not already started
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

// Check if admin is logged in
if (!isset($_SESSION['admin_loggedin']) || $_SESSION['admin_loggedin'] !== true) {
    header("Location: login_admin.php");
    exit();
}

// Get the page and gym ID parameters
$page = isset($_GET['page']) ? htmlspecialchars($_GET['page']) : 'admin_dashboard'; // Default to admin_dashboard
$gym_id = isset($_GET['gym_id']) ? intval($_GET['gym_id']) : null; // Ensure gym_id is an integer if set
?>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Admin Homepage</title>
  
  <!-- Font Awesome for icons -->
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
  
  <!-- Custom CSS -->
  <link rel="stylesheet" href="stylesheet/style_homepage.css">
</head>
<body>
  <div class="container">
    <!-- Sidebar -->
    <div class="sidebar">
        <img src="images/gym_sync_logo.png" alt="Gym Sync Logo" class="logo">
        <hr class="separator">

        <a href="?page=admin_dashboard" class="<?= $page === 'admin_dashboard' ? 'active' : '' ?>"><i class="fas fa-home"></i> Dashboard</a>
        <a href="?page=member_dashboard" class="<?= $page === 'member_dashboard' ? 'active' : '' ?>"><i class="fas fa-users"></i> Members</a>
        <a href="?page=coach_dashboard" class="<?= $page === 'coach_dashboard' ? 'active' : '' ?>"><i class="fas fa-chalkboard-teacher"></i> Coaches</a>
        <a href="?page=gym_manager" class="<?= $page === 'gym_manager' ? 'active' : '' ?>"><i class="fas fa-dumbbell"></i> Gym Management</a>
        <a href="?page=gym_add" class="<?= $page === 'gym_add' ? 'active' : '' ?>"><i class="fas fa-plus-circle"></i> Add Gym</a>
        <a href="?page=logout" class="<?= $page === 'logout' ? 'active' : '' ?>"><i class="fas fa-sign-out-alt"></i> Log Out</a>
    </div>
    
    <!-- Main Content -->
    <div class="content">
      <?php
      // Dynamic page inclusion
      switch ($page) {
          case 'admin_dashboard':
              include 'admin_dashboard.php';
              break;
          case 'member_dashboard':
              include 'member_dashboard.php';
              break;
          case 'coach_dashboard':
              include 'coach_dashboard.php';
              break;
          case 'gym_manager':
              include 'gym_manager.php';
              break;
          case 'gym_add': // New case for the gym_add page
              include 'gym_add.php';
              break;
          case 'edit_gym':
              if ($gym_id) {
                  include 'edit_gym.php';
              } else {
                  echo "<h2>Gym ID not provided</h2>";
              }
              break;
          case 'add_new_gym':
              include 'add_new_gym.php';
              break;
          case 'view_progress':
              include 'view_progress.php';
              break;
          case 'logout':
              include 'logout.php';
              break;
          default:
              echo "Debugging: Current Page - $page<br>";
              echo "<h2>Page not found</h2>";
      }
      ?>
    </div>
  </div>
</body>
</html>
