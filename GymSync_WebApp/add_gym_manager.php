<?php
// Database connection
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

// Handle form submission to add a gym manager
if ($_SERVER["REQUEST_METHOD"] == "POST") {
    if (isset($_POST['username'], $_POST['email'], $_POST['password'], $_POST['contact_number'])) {
        $username = htmlspecialchars($_POST['username']);
        $email = filter_var($_POST['email'], FILTER_SANITIZE_EMAIL);
        $password = password_hash($_POST['password'], PASSWORD_BCRYPT);
        $contact_number = htmlspecialchars($_POST['contact_number']);

        // Insert gym manager without gym_id
        $sql_manager = "INSERT INTO gym_manager (username, email, password, contact_number) 
                        VALUES (?, ?, ?, ?)";
        $stmt = $conn->prepare($sql_manager);
        $stmt->bind_param("ssss", $username, $email, $password, $contact_number);

        if ($stmt->execute()) {
            echo "<script>
                    alert('Gym Manager added successfully!');
                    window.location.href = 'gym_manager.php';
                  </script>";
            exit;
        } else {
            echo "<script>
                    alert('Error adding gym manager: " . $conn->error . "');
                    window.location.href = 'gym_manager.php';
                  </script>";
        }
        $stmt->close();
    } else {
        echo "<script>
                alert('All fields are required.');
                window.location.href = 'gym_manager.php';
              </script>";
    }
}

$conn->close();
?>
