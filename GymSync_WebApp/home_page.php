<?php
$page = isset($_GET['page']) ? $_GET['page'] : 'gymowner_dashboard'; // Default page is 'gymowner_dashboard'
?>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Gym Homepage</title>
  
  <!-- Link to Font Awesome -->
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
  <link rel="stylesheet" href="stylesheet/style_homepage.css">
</head>
<body>
  <div class="container">
    <!-- The sidebar -->
    <div class="sidebar">
        <!-- Logo placed above the dashboard links -->
        <img src="images/gym_sync_logo.png" alt="Gym Sync Logo" class="logo">
        
        <!-- Line separator -->
        <hr class="separator">

        <a href="?page=main_dashboard" class="<?= $page === 'main_dashboard' ? 'active' : '' ?>"><i class="fas fa-home"></i> Dashboard</a>
        <a href="?page=member_dashboard" class="<?= $page === 'member_dashboard' ? 'active' : '' ?>"><i class="fas fa-users"></i> Members</a>
        <a href="?page=coach_dashboard" class="<?= $page === 'coach_dashboard' ? 'active' : '' ?>"><i class="fas fa-user-plus"></i> Coach</a>
        <a href="?page=logout" class="<?= $page === 'logout' ? 'active' : '' ?>"><i class="fas fa-sign-out-alt"></i> Log Out</a>
    </div>
    
    <div class="content">
      <?php
      // Switch case to display the appropriate content based on the 'page' parameter
      switch($page) {
          case 'main_dashboard':
              include('main_dashboard.php');
              break;
          case 'member_dashboard':
              include('member_dashboard.php');
              break;
          case 'coach_dashboard':
              include('coach_dashboard.php');
              break;
          case 'logout':
              include('logout.php');
              break;
          case 'view_progress':
              include('view_progress.php');
              break;
          default:
              echo "<h2>Page not found</h2>";
      }
      ?>
    </div>
  </div>
</body>
</html>
