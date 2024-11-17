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

// Check connection
if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

// Check if form data is submitted
if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $username = trim($_POST['username']);
    $password = trim($_POST['password']);

    // Prepare queries for user roles
    $queries = [
        'admin' => "SELECT admin_id AS user_id, password, role FROM admin WHERE username = ?",
        'manager' => "
            SELECT gm.manager_id AS user_id, gm.username, gm.password, 'manager' AS role
            FROM gym_manager gm
            WHERE gm.username = ?"
    ];

    $user_found = false;

    foreach ($queries as $role => $query) {
        $stmt = $conn->prepare($query);

        // Check if the query preparation is successful
        if ($stmt === false) {
            // If not, print an error and the query
            echo "Error in preparing statement for role: $role - " . $conn->error . "<br>";
            continue;  // Skip this role and proceed with the next
        }

        $stmt->bind_param("s", $username);
        $stmt->execute();
        $result = $stmt->get_result();

        if ($result->num_rows > 0) {
            $row = $result->fetch_assoc();
            $hashed_password = $row['password'];

            if (password_verify($password, $hashed_password)) {
                // Set session variables
                $_SESSION['loggedin'] = true;
                $_SESSION['username'] = $username;
                $_SESSION['role'] = $row['role']; // 'admin' or 'manager'
                $_SESSION['user_id'] = $row['user_id'];

                // Redirect based on role
                $redirect_page = $role === 'admin' ? 'admin_homepage.php?page=main_dashboard' : 'home_page.php?page=main_dashboard';
                header("Location: $redirect_page");
                $user_found = true;
                break;
            }
        }
    }

    // If no user found after loop
    if (!$user_found) {
        echo "<script>alert('Invalid username or password');</script>";
    }

    // Close the statement for the last iteration (if any)
    if ($stmt !== false) {
        $stmt->close();
    }
}

// Close the database connection
$conn->close();
?>
