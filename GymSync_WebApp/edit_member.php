<?php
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

// Initialize member variable
$member = null;

// Get member details
if (isset($_GET['member_id'])) {
    $member_id = intval($_GET['member_id']);
    
    // Use member_id in the WHERE clause
    $sql = "SELECT member_id, username, status, expiry FROM member WHERE member_id = ?";
    $stmt = $conn->prepare($sql);
    $stmt->bind_param("i", $member_id);
    $stmt->execute();
    $result = $stmt->get_result();

    if ($result->num_rows > 0) {
        $member = $result->fetch_assoc();
    } else {
        echo "No member found with this ID.";
        exit();
    }
    $stmt->close();
}

// Update status and expiry
if ($_SERVER["REQUEST_METHOD"] == "POST" && $member) {
    $status = $_POST['status'];
    $expiry = $_POST['expiry'];

    // Check if member_id is defined
    if (!isset($member_id)) {
        echo "Member ID is not set.";
        exit();
    }

    // Check if member exists in the member table
    $sql_check = "SELECT * FROM member WHERE member_id=?";
    $stmt_check = $conn->prepare($sql_check);
    $stmt_check->bind_param("i", $member_id);
    $stmt_check->execute();
    $result_check = $stmt_check->get_result();

    if ($result_check->num_rows == 0) {
        // If member doesn't exist, insert it
        $sql_insert = "INSERT INTO member (member_id, status, expiry) VALUES (?, ?, ?)";
        $stmt_insert = $conn->prepare($sql_insert);
        $stmt_insert->bind_param("iss", $member_id, $status, $expiry); // Correct binding
        if ($stmt_insert->execute()) {
            // Redirect after successful insert
            header("Location: home_page.php?page=member_dashboard");
            exit();
        } else {
            echo "Error: " . $stmt_insert->error;
        }
        $stmt_insert->close();
    } else {
        // If member exists, update it
        $sql_update = "UPDATE member SET status=?, expiry=? WHERE member_id=?";
        $stmt_update = $conn->prepare($sql_update);
        $stmt_update->bind_param("ssi", $status, $expiry, $member_id); // Correct binding
        if ($stmt_update->execute()) {
            // Redirect after successful update
            header("Location: home_page.php?page=member_dashboard");
            exit();
        } else {
            echo "Error: " . $stmt_update->error;
        }
        $stmt_update->close();
    }
}
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Member</title>
</head>
<body>
    <?php if ($member): ?>
        <h2>Edit Member: <?php echo htmlspecialchars($member['username']); ?></h2>
        <form method="POST" action="">
            <!-- Toggle status -->
            <label for="status">Status</label>
            <select name="status" id="status">
                <option value="active" <?php if ($member['status'] == 'active') echo 'selected'; ?>>Active</option>
                <option value="not active" <?php if ($member['status'] == 'not active') echo 'selected'; ?>>Not Active</option>
            </select>

            <!-- Edit expiry date -->
            <label for="expiry">Expiry Date</label>
            <input type="date" name="expiry" id="expiry" value="<?php echo htmlspecialchars($member['expiry']); ?>" required>

            <button type="submit">Update</button>
        </form>
    <?php else: ?>
        <p>No member details available.</p>
    <?php endif; ?>
</body>
</html>

<?php
// Close the database connection
$conn->close();
?>
