<?php
	include 'db_connect.php'; 

// Database connection
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

$servername = "gymsync.helioho.st"; // Your MySQL server hostname
$username = "gymsync_aved"; // MySQL username
$password = "Gymsync10"; // MySQL password
$database = "gymsync_database.gymsync"; // MySQL database name

$conn = new mysqli($servername, $username, $password, $database);

if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

// Check if the form was submitted
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    // Get POST data
    $gym_name = $_POST['gym_name']; 
    $gym_address = $_POST['gym_address'];
    $gym_contact_number = $_POST['gym_contact_number'];
    $gym_operating_hours = $_POST['gym_operating_hours'];
    $gym_monthly_fee = $_POST['gym_monthly_fee'];

    // Validate inputs
    if (empty($gym_name) || empty($gym_address) || empty($gym_contact_number) || empty($gym_operating_hours) || empty($gym_monthly_fee)) {
        echo "<script>alert('All fields are required!');</script>";
        exit;
    }

    // Insert gym details into the gyms table
    $sql = "
        INSERT INTO gyms (gym_name, gym_address, gym_contact_number, gym_operating_hours, gym_monthly_fee) 
        VALUES (?, ?, ?, ?, ?)
    ";
    $stmt = $conn->prepare($sql);
    $stmt->bind_param("ssssd", $gym_name, $gym_address, $gym_contact_number, $gym_operating_hours, $gym_monthly_fee);

    if ($stmt->execute()) {
        header("Location: admin_homepage.php?page=gym_add&success=1");
        exit();
    } else {
        echo "Error adding gym: " . $conn->error;
    }
}
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gym Management</title>
    <link rel="stylesheet" href="stylesheet/style_gym_add.css">
</head>
<body>
    <div class="container">
        <h2>Gym Management</h2>

        <!-- Add Gym Button -->
        <div class="gym-header">
            <button class="add-btn" onclick="openAddModal()">+ Add Gym</button>
        </div>

        <!-- Gym Table -->
        <table class="gym-table">
            <thead>
                <tr>
                    <th>GYM ID</th>
                    <th>GYM NAME</th>
                    <th>ADDRESS</th>
                    <th>OPERATING HOURS</th>
                    <th>MONTHLY FEE</th>
                    <th>CONTACT NUMBER</th> <!-- Add Contact Number Column -->
                    <th>OPTIONS</th>
                </tr>
            </thead>
            <tbody>
                <?php
                // Fetch gym data
                $sql = "SELECT gym_id, gym_name, gym_address, gym_operating_hours, gym_monthly_fee, gym_contact_number FROM gyms WHERE is_deleted = 0";
                $result = $conn->query($sql);

                if ($result && $result->num_rows > 0) {
                    while ($row = $result->fetch_assoc()) {
                        echo "<tr>";
                        echo "<td>" . htmlspecialchars($row['gym_id']) . "</td>";
                        echo "<td>" . htmlspecialchars($row['gym_name']) . "</td>";
                        echo "<td>" . htmlspecialchars($row['gym_address']) . "</td>";
                        echo "<td>" . htmlspecialchars($row['gym_operating_hours']) . "</td>";
                        echo "<td>" . htmlspecialchars($row['gym_monthly_fee']) . "</td>";
                        echo "<td>" . htmlspecialchars($row['gym_contact_number']) . "</td>";  
                        echo "<td>
                                <button class='edit-btn' onclick='openEditModal(" . json_encode($row) . ")'>Edit</button>
                                <form action='delete_gym.php' method='POST' style='display:inline;'>
                                    <input type='hidden' name='delete_gym' value='1'>
                                    <input type='hidden' name='gym_id' value='" . htmlspecialchars($row['gym_id']) . "'>
                                    <button type='submit' class='remove-btn' onclick=\"return confirm('Are you sure you want to delete this gym?');\">Delete</button>
                                </form>
                              </td>";
                        echo "</tr>";
                    }
                } else {
                    echo "<tr><td colspan='7'>No gyms found</td></tr>";
                }
                ?>
            </tbody>
        </table>

        <!-- Add Gym Modal -->
        <div id="addGymModal" class="modal">
            <div class="modal-content">
                <div class="modal-header">
                    <h2>Add New Gym</h2>
                    <span class="close" onclick="closeAddModal()">&times;</span>
                </div>
                <form action="add_gym_process.php" method="POST">
                    <input type="hidden" name="add_gym" value="1">
                    <div class="modal-body">
                        <div>
                            <label for="gym_name">Gym Name:</label>
                            <input type="text" name="gym_name" id="gym_name" required>
                        </div>
                        <div>
                            <label for="gym_address">Address:</label>
                            <input type="text" name="gym_address" id="gym_address" required>
                        </div>
                        <div>
                            <label for="gym_contact_number">Contact Number:</label>
                            <input type="text" name="gym_contact_number" id="gym_contact_number" required>
                        </div>
                        <div>
                            <label for="gym_operating_hours">Operating Hours:</label>
                            <input type="text" name="gym_operating_hours" id="gym_operating_hours" required>
                        </div>
                        <div>
                            <label for="gym_monthly_fee">Monthly Fee:</label>
                            <input type="number" step="0.01" name="gym_monthly_fee" id="gym_monthly_fee" required>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn cancel-btn" onclick="closeAddModal()">Cancel</button>
                        <button type="submit" class="btn save-btn">Add Gym</button>
                    </div>
                </form>
            </div>
        </div>

    </div>

    <script>
        function openAddModal() {
            document.getElementById("addGymModal").style.display = "block";
        }

        function closeAddModal() {
            document.getElementById("addGymModal").style.display = "none";
        }
    </script>
</body>
</html> 
