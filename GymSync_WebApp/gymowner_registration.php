<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gym Manager Registration</title>
    <link rel="stylesheet" href="stylesheet/style_gymowner_registration.css">
</head>
<body>
    <div class="container">
        <div class="logo">
            <h1><span class="blue-text">GYM</span> <span class="black-box">SYNC</span></h1>
        </div>
        
        <form class="registration-form" action="gymowner_register.php" method="POST">
            <h2>GYM OWNER REGISTRATION</h2>
            
            <label for="username">Username</label>
            <input type="text" id="username" name="username" placeholder="Enter your username" required>

            <label for="email">Email</label>
            <input type="email" id="email" name="email" placeholder="Enter your email" required>

            <label for="password">Password</label>
            <input type="password" id="password" name="password" placeholder="Enter your password" required>

            <label for="contactnumber">Gym Manager's Contact Number</label>
            <input type="text" id="contactnumber" name="contactnumber" placeholder="Enter the gym manager's contact number" required>

            <button type="submit" class="register-btn">REGISTER</button>
        </form>
    </div>
</body>
</html>
