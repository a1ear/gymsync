<?php 
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

if (!isset($_SESSION['loggedin']) || $_SESSION['loggedin'] !== true) {
    header("Location: login.php");
    exit;
}

$role = $_SESSION['role'] ?? '';
if (!in_array($role, ['admin', 'manager'])) {
    echo "Access denied: You do not have the required privileges.";
    exit;
}

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

$servername = "gymsync.helioho.st";
$username = "gymsync_aved";
$password = "Gymsync10";
$database = "gymsync_database.gymsync";

$conn = new mysqli($servername, $username, $password, $database);

if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

$sql_gyms = "SELECT gym_id, gym_name FROM gyms WHERE is_deleted = 0";
$result_gyms = $conn->query($sql_gyms);
$gyms = [];
if ($result_gyms && $result_gyms->num_rows > 0) {
    while ($row = $result_gyms->fetch_assoc()) {
        $gyms[] = $row;
    }
}

$sql = "
    SELECT 
        gm.manager_id, 
        gm.username, 
        gm.email, 
        gm.contact_number, 
        g.gym_name 
    FROM 
        gym_manager gm
    LEFT JOIN 
        gyms g ON gm.gym_id = g.gym_id 
    WHERE 
        gm.is_deleted = 0
";
$result = $conn->query($sql);
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gym Managers</title>
    <link rel="stylesheet" href="stylesheet/style_manager.css">
    <script>
        function openModal(managerId, username, email, contactNumber, gymName) {
            document.getElementById('modal').style.display = 'block';
            document.getElementById('manager_id').value = managerId;
            document.getElementById('username').value = username;
            document.getElementById('email').value = email;
            document.getElementById('contact_number').value = contactNumber;

            const gymDropdown = document.getElementById('gym_name');
            for (let option of gymDropdown.options) {
                if (option.value === gymName) {
                    option.selected = true;
                    break;
                }
            }
        }

        function closeModal() {
            document.getElementById('modal').style.display = 'none';
        }

        function confirmDelete(managerId) {
            if (confirm('Are you sure you want to delete this manager?')) {
                window.location.href = 'delete_manager.php?id=' + managerId;
            }
        }
    </script>
</head>
<body>
    <h1>Gym Managers</h1>
    <?php if (isset($_SESSION['message'])): ?>
        <div class="alert">
            <?php echo $_SESSION['message']; ?>
        </div>
        <?php unset($_SESSION['message']); ?>
    <?php endif; ?>

    <table class="gym-table">
        <thead>
            <tr>
                <th>Manager ID</th>
                <th>Username</th>
                <th>Email</th>
                <th>Contact Number</th>
                <th>Gym Name</th>
                <th>Actions</th>
            </tr>
        </thead>
        <tbody>
            <?php if ($result->num_rows > 0): ?>
                <?php while ($row = $result->fetch_assoc()): ?>
                    <tr>
                        <td><?php echo $row['manager_id']; ?></td>
                        <td><?php echo htmlspecialchars($row['username']); ?></td>
                        <td><?php echo htmlspecialchars($row['email']); ?></td>
                        <td><?php echo htmlspecialchars($row['contact_number']); ?></td>
                        <td><?php echo htmlspecialchars($row['gym_name']); ?></td>
                        <td>
                            <button type="button" onclick="openModal(
                                <?php echo $row['manager_id']; ?>, 
                                '<?php echo htmlspecialchars($row['username']); ?>', 
                                '<?php echo htmlspecialchars($row['email']); ?>', 
                                '<?php echo htmlspecialchars($row['contact_number']); ?>', 
                                '<?php echo htmlspecialchars($row['gym_name']); ?>'
                            )" class="action-icon">
                                Edit
                            </button>
                            <button type="button" onclick="confirmDelete(<?php echo $row['manager_id']; ?>);" class="action-icon">
                                Delete
                            </button>
                        </td>
                    </tr>
                <?php endwhile; ?>
            <?php else: ?>
                <tr>
                    <td colspan="6">No managers found.</td>
                </tr>
            <?php endif; ?>
        </tbody>
    </table>

    <div id="modal" class="modal">
        <div class="modal-content">
            <span class="close" onclick="closeModal()">&times;</span>
            <h2>Edit Manager</h2>
            <form method="POST" action="update_gym_manager.php">
                <input type="hidden" name="edit_manager" value="1">
                <input type="hidden" name="manager_id" id="manager_id">
                <label>Username:</label>
                <input type="text" name="username" id="username" required><br>
                
                <label>Email:</label>
                <input type="email" name="email" id="email" required><br>
                
                <label>Contact Number:</label>
                <input type="text" name="contact_number" id="contact_number" required><br>
                
                <label>Gym:</label>
                <select name="gym_name" id="gym_name" required>
                    <option value="" disabled>Select a Gym</option>
                    <?php foreach ($gyms as $gym): ?>
                        <option value="<?php echo $gym['gym_name']; ?>"><?php echo htmlspecialchars($gym['gym_name']); ?></option>
                    <?php endforeach; ?>
                </select><br>

                <button type="submit">Save Changes</button>
            </form>
        </div>
    </div>
</body>
</html>

<?php $conn->close(); ?> 