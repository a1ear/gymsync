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

// Check connection
if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

// Check if form is submitted
if ($_SERVER["REQUEST_METHOD"] == "POST") {
    // Ensure all required fields are set
    if (isset($_POST['username'], $_POST['email'], $_POST['password'], $_POST['contactnumber'])) {
        // Retrieve and sanitize form data
        $username = htmlspecialchars($_POST['username']);
        $email = filter_var($_POST['email'], FILTER_SANITIZE_EMAIL);
        $password = password_hash($_POST['password'], PASSWORD_BCRYPT); // Secure password hashing
        $contactnumber = htmlspecialchars($_POST['contactnumber']); // Added contact number

        // Automatically assign a default gym name
        $defaultGymName = "Default Gym"; // Replace with the desired default name

        // Insert gym record first
        $sql_gym = "INSERT INTO gyms (gym_name) VALUES (?)";
        $stmt_gym = $conn->prepare($sql_gym);
        $stmt_gym->bind_param("s", $defaultGymName);

        if ($stmt_gym->execute()) {
            // Get the ID of the newly inserted gym
            $gym_id = $stmt_gym->insert_id;

            // Now insert the gym manager with contact number
            $sql_manager = "INSERT INTO gym_manager (username, email, password, contact_number, gym_id) 
                            VALUES (?, ?, ?, ?, ?)";
            $stmt_manager = $conn->prepare($sql_manager);
            $stmt_manager->bind_param("ssssi", $username, $email, $password, $contactnumber, $gym_id);

            if ($stmt_manager->execute()) {
                echo "<script>
                        alert('Gym Owner Registered Successfully!');
                        window.location.href = 'login.php';
                      </script>";
                exit;
            } else {
                echo "Error adding gym manager: " . $conn->error;
            }
        } else {
            echo "Error adding gym: " . $conn->error;
        }
    } else {
        echo "All fields are required.";
    }
}

// Close the database connection
$conn->close();
?>
