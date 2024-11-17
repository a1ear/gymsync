<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Gym Sync Admin Login</title>
  <link rel="stylesheet" href="stylesheet/style_admin_login.css">
</head>
<body>
  <div class="login-container">
    <!-- Logo with blue 'GYM' and black box 'SYNC' -->
    <div class="logo">
      <h1><span class="blue-text">GYM</span> <span class="black-box">SYNC</span></h1>
    </div>

    <h2>ADMIN LOGIN</h2>
    
    <!-- Login Form -->
    <form id="loginForm" method="POST" action="login_admin_script.php">
      <label for="username">Username:</label>
      <input type="text" id="username" name="username" required>

      <label for="password">Password:</label>
      <input type="password" id="password" name="password" required>

      <button type="submit" class="login-btn">LOGIN</button>
    </form>

    <!-- Back to Login Link -->
    <div class="back-btn-container">
      <a href="login.php" class="back-btn">Back to Login</a>
    </div>
  </div>

  </div>
</body>
</html>
