<?php
session_start();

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
        coach.coach_id, 
        coach.username, 
        coach.specialty, 
        gyms.gym_name AS current_gym_name
    FROM 
        coach
    LEFT JOIN 
        gyms 
    ON 
        coach.gym_id = gyms.gym_id
    WHERE 
        coach.is_deleted = 0
";
$result = $conn->query($sql);

?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Assign Gyms to Coaches</title>
    <link rel="stylesheet" href="stylesheet/style_coach.css">
</head>
<body>
    <div class="container">
        <h2>Assign Gyms to Coaches</h2>

        <?php if (isset($_SESSION['success_message'])): ?>
            <div class="alert success">
                <?php echo $_SESSION['success_message']; ?>
            </div>
            <?php unset($_SESSION['success_message']); ?>
        <?php elseif (isset($_SESSION['error_message'])): ?>
            <div class="alert error">
                <?php echo $_SESSION['error_message']; ?>
            </div>
            <?php unset($_SESSION['error_message']); ?>
        <?php endif; ?>

        <table class="coach-table">
            <thead>
                <tr>
                    <th>COACH ID</th>
                    <th>USERNAME</th>
                    <th>SPECIALTY</th>
                    <th>GYM NAME</th>
                    <?php if ($role === 'admin' || $role === 'manager') : ?>
                        <th>OPTIONS</th>
                    <?php endif; ?>
                </tr>
            </thead>
            <tbody>
                <?php
                if ($result && $result->num_rows > 0) {
                    while ($row = $result->fetch_assoc()) {
                        echo "<tr>";
                        echo "<td>" . htmlspecialchars($row['coach_id']) . "</td>";
                        echo "<td>" . htmlspecialchars($row['username']) . "</td>";
                        echo "<td>" . htmlspecialchars($row['specialty']) . "</td>";

                        if ($role === 'admin') {
                            echo "<td>
                                    <form action='update_coach_gym.php' method='POST'>
                                        <input type='hidden' name='coach_id' value='" . htmlspecialchars($row['coach_id']) . "'>
                                        <select name='gym_id' class='styled-dropdown' required>";
                            foreach ($gyms as $gym) {
                                $selected = ($gym['gym_name'] === $row['current_gym_name']) ? 'selected' : '';
                                echo "<option value='" . htmlspecialchars($gym['gym_id']) . "' $selected>" . htmlspecialchars($gym['gym_name']) . "</option>";
                            }
                            echo "</select>
                                        <button type='submit' class='btn update-btn'>Assign</button>
                                    </form>
                                  </td>";
                        } else {
                            echo "<td>" . htmlspecialchars($row['current_gym_name']) . "</td>";
                        }

                        if ($role === 'admin' || $role === 'manager') {
                            echo "<td>
                                    <form action='delete_coach.php' method='POST' style='display:inline;'>
                                        <input type='hidden' name='coach_id' value='" . htmlspecialchars($row['coach_id']) . "'>
                                        <button type='submit' class='remove-btn' onclick=\"return confirm('Are you sure you want to remove this coach?');\">Delete</button>
                                    </form>
                                  </td>";
                        }
                        echo "</tr>";
                    }
                } else {
                    echo "<tr><td colspan='" . ($role === 'admin' ? '5' : '4') . "'>No coaches found</td></tr>";
                }
                ?>
            </tbody>
        </table>
    </div>
</body>
</html>

<?php
$conn->close();
?>
