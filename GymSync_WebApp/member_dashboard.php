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

// Pagination setup
$limit = 6;
$page_no = isset($_POST['page_no']) && is_numeric($_POST['page_no']) ? intval($_POST['page_no']) : 1;
$offset = ($page_no - 1) * $limit;

// Handle AJAX requests for toggling status
if (isset($_POST['action']) && $_POST['action'] == 'toggle_status') {
    $member_id = $_POST['member_id'];
    $new_status = $_POST['new_status'];

    $update_status_sql = "UPDATE member SET status = ? WHERE member_id = ?";
    $stmt = $conn->prepare($update_status_sql);
    $stmt->bind_param("si", $new_status, $member_id);

    if ($stmt->execute()) {
        echo json_encode(['status' => 'success', 'new_status' => $new_status]);
    } else {
        echo json_encode(['status' => 'error', 'message' => $stmt->error]);
    }

    $stmt->close();
    exit;
}

// Handle form submissions for assigning coaches
if ($_SERVER["REQUEST_METHOD"] == "POST" && isset($_POST['assign_coach'])) {
    $member_id = $_POST['member_id'];
    $coach_id = $_POST['coach_id'];

    $update_coach_sql = "UPDATE member SET coach_id = ? WHERE member_id = ?";
    $stmt = $conn->prepare($update_coach_sql);
    $stmt->bind_param("ii", $coach_id, $member_id);
    $stmt->execute();
    $stmt->close();
}

// Get the total number of records
$sql_total = "SELECT COUNT(*) AS total FROM member WHERE user_type = '4'";
$result_total = $conn->query($sql_total);
$total_records = $result_total->fetch_assoc()['total'];
$total_pages = ceil($total_records / $limit);

// Fetch paginated members
$sql = "
    SELECT member.member_id, member.email, member.username, member.status, coach.username AS coach_name
    FROM member
    LEFT JOIN coach ON member.coach_id = coach.coach_id
    WHERE member.user_type = '4'
    LIMIT $limit OFFSET $offset;
";
$result = $conn->query($sql);

// Fetch coaches
$coaches_sql = "SELECT coach_id, username FROM coach";
$coaches_result = $conn->query($coaches_sql);
$coaches = [];
if ($coaches_result && $coaches_result->num_rows > 0) {
    while ($coach_row = $coaches_result->fetch_assoc()) {
        $coaches[] = $coach_row;
    }
}
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gym Members</title>
    <link rel="stylesheet" href="stylesheet/style_member.css">
    <script>
        function toggleStatus(memberId, newStatus) {
            const xhr = new XMLHttpRequest();
            xhr.open("POST", "", true);
            xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded");
            xhr.onreadystatechange = function () {
                if (xhr.readyState === 4 && xhr.status === 200) {
                    const response = JSON.parse(xhr.responseText);
                    if (response.status === 'success') {
                        console.log(`Status updated to: ${response.new_status}`);
                    } else {
                        console.error(response.message);
                    }
                }
            };
            xhr.send(`action=toggle_status&member_id=${memberId}&new_status=${newStatus}`);
        }

        function confirmDeletion(form) {
            if (confirm('Are you sure you want to delete this member? This action cannot be undone.')) {
                form.submit(); // Submit the form if the user confirms
            }
        }
    </script>
</head>
<body>
    <div class="container">
        <h2>MEMBERS MANAGEMENT</h2>

        <div class="table-container">
            <table class="members-table">
                <thead>
                    <tr>
                        <th>MEMBER ID</th>
                        <th>EMAIL</th>
                        <th>USERNAME</th>
                        <th>STATUS</th>
                        <th>COACH</th>
                        <th>ASSIGN COACH</th>
                        <th>OPTIONS</th>
                    </tr>
                </thead>
                <tbody>
                    <?php
                    if ($result && $result->num_rows > 0) {
                        while ($row = $result->fetch_assoc()) {
                            $current_status = $row['status'];
                            $new_status = ($current_status == 'active') ? 'inactive' : 'active';

                            echo "<tr>";
                            echo "<td>" . $row['member_id'] . "</td>";
                            echo "<td>" . htmlspecialchars($row['email']) . "</td>";
                            echo "<td>" . htmlspecialchars($row['username']) . "</td>";
                            echo "<td>";
                            $checked = ($row['status'] == 'active') ? 'checked' : '';
                            echo "<label class='switch'>
                                    <input type='checkbox' $checked onchange='toggleStatus(" . $row['member_id'] . ", \"" . $new_status . "\")'>
                                    <span class='slider round'></span>
                                  </label>";
                            echo "</td>";

                            $assigned_coach = $row['coach_name'] ? $row['coach_name'] : "Not Assigned";
                            echo "<td>$assigned_coach</td>";

                            echo "<td>
                                    <form method='POST'>
                                        <input type='hidden' name='member_id' value='" . $row['member_id'] . "'>
                                        <select name='coach_id' class='styled-dropdown'>";

                            foreach ($coaches as $coach) {
                                $selected = ($row['coach_name'] == $coach['username']) ? "selected" : "";
                                echo "<option value='" . $coach['coach_id'] . "' $selected>" . htmlspecialchars($coach['username']) . "</option>";
                            }

                            echo "</select>
                                        <button type='submit' name='assign_coach' class='assign-btn'>Assign</button>
                                    </form>
                                  </td>";

                            // Delete Member with Confirmation
                            echo "<td>
                                    <form action='delete_member.php' method='GET' style='display:inline;'>
                                        <input type='hidden' name='member_id' value='" . $row['member_id'] . "'>
                                        <button type='button' onclick='confirmDeletion(this.form)' class='remove-btn'></button>
                                    </form>
                                  </td>";

                            echo "</tr>";
                        }
                    } else {
                        echo "<tr><td colspan='7'>No members found</td></tr>";
                    }
                    ?>
                </tbody>
            </table>
        </div>

        <!-- Pagination -->
        <div class="pagination">
            <form method="POST" style="width: 100%; display: flex; justify-content: space-between; align-items: center;">
                <?php if ($page_no > 1): ?>
                    <button type="submit" name="page_no" value="<?php echo $page_no - 1; ?>" class="back-btn">« Back</button>
                <?php else: ?>
                    <button class="back-btn disabled" disabled>« Back</button>
                <?php endif; ?>

                <div class="page-indicator">
                    Page <?php echo $page_no; ?> of <?php echo $total_pages; ?>
                </div>

                <?php if ($page_no < $total_pages): ?>
                    <button type="submit" name="page_no" value="<?php echo $page_no + 1; ?>" class="next-btn">Next »</button>
                <?php else: ?>
                    <button class="next-btn disabled" disabled>Next »</button>
                <?php endif; ?>
            </form>
        </div>
    </div>
</body>
</html>

<?php
$conn->close();
?>
