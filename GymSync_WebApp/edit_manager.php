<?php
// Start session if not already started
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

// Check if the user is logged in
if (!isset($_SESSION['loggedin']) || $_SESSION['loggedin'] !== true) {
    header("Location: login.php");
    exit;
}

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

// Check if ID is passed
if (isset($_GET['id'])) {
    $manager_id = $_GET['id'];

    // Fetch manager details, including gym_name from gyms table
    $sql = "SELECT gm.*, g.gym_name 
            FROM gym_manager gm 
            LEFT JOIN gyms g ON gm.gym_id = g.gym_id 
            WHERE gm.manager_id = $manager_id";
    $result = $conn->query($sql);

    if ($result->num_rows == 1) {
        $manager = $result->fetch_assoc();
    } else {
        echo "Manager not found.";
        exit;
    }

    // Fetch ENUM values for gym_name
    $enum_sql = "SHOW COLUMNS FROM gyms LIKE 'gym_name'";
    $enum_result = $conn->query($enum_sql);
    if ($enum_result->num_rows === 1) {
        $row = $enum_result->fetch_assoc();
        // Extract the ENUM values (e.g., 'value1','value2') and clean them
        preg_match("/^enum\((.*)\)$/", $row['Type'], $matches);
        $enum_values = array_map(function ($value) {
            return trim($value, "'");
        }, explode(",", $matches[1]));
    } else {
        echo "Unable to fetch ENUM values for gym_name.";
        exit;
    }
}

// Handle form submission
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $username = $_POST['username'];
    $email = $_POST['email'];
    $contact_number = $_POST['contact_number'];
    $gym_name = $_POST['gym_name'];

    // Update the manager with the new data
    $update_sql = "UPDATE gym_manager 
                   SET username = '$username', email = '$email', contact_number = '$contact_number', gym_id = 
                        (SELECT gym_id FROM gyms WHERE gym_name = '$gym_name' LIMIT 1) 
                   WHERE manager_id = $manager_id";

    if ($conn->query($update_sql) === TRUE) {
        // Redirect to admin_homepage.php?page=gym_manager after saving
        header("Location: admin_homepage.php?page=gym_manager");
        exit;
    } else {
        echo "Error updating record: " . $conn->error;
    }
}
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Manager</title>
    <link rel="stylesheet" href="stylesheet/style_manager.css"> <!-- Include the CSS file -->
</head>
<body>
    <h1>Edit Manager</h1>
    <form method="POST" class="gym-table">
        <label>Username:</label>
        <input type="text" name="username" value="<?php echo htmlspecialchars($manager['username']); ?>" required><br>

        <label>Email:</label>
        <input type="email" name="email" value="<?php echo htmlspecialchars($manager['email']); ?>" required><br>

        <label>Contact Number:</label>
        <input type="text" name="contact_number" value="<?php echo htmlspecialchars($manager['contact_number']); ?>" required><br>

        <label>Gym:</label>
        <select name="gym_name" required>
            <?php foreach ($enum_values as $value): ?>
                <option value="<?php echo $value; ?>" 
                    <?php echo ($value === $manager['gym_name']) ? 'selected' : ''; ?>>
                    <?php echo htmlspecialchars($value); ?>
                </option>
            <?php endforeach; ?>
        </select><br>

        <button type="submit">Save Changes</button>
    </form>
</body>
</html>

<?php
$conn->close();
?>
