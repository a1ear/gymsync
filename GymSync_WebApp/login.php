<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Gym Sync Login</title>
  <link rel="stylesheet" href="stylesheet/style_login.css">
</head>
<body>
  <div class="login-container">
    <!-- Logo with blue 'GYM' and black box 'SYNC' -->
    <div class="logo">
      <h1><span class="blue-text">GYM</span> <span class="black-box">SYNC</span></h1>
    </div>

    <h2>GYM MANAGER LOGIN</h2>
    
    <!-- Login Form -->
    <form id="loginForm" method="POST" action="login_script.php">
      <label for="username">Username:</label>
      <input type="text" id="username" name="username" required>

      <label for="password">Password:</label>
      <input type="password" id="password" name="password" required>

      <button type="submit" class="login-btn">LOGIN</button>
    </form>

    <!-- Links Section (Register & Admin Links) -->
    <div class="links">
      <a href="gymowner_registration.php">Register</a> | <a href="login_admin.php">Admin</a>
    </div>

  </div>
</body>
</html>
