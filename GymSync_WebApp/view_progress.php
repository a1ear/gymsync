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

// Fetch only available coaches
$sql_coaches = "SELECT * FROM coach WHERE is_deleted = 0";
$result_coaches = $conn->query($sql_coaches);

// Handle selected coach and member using POST
$selected_coach_id = isset($_POST['coach_id']) ? $_POST['coach_id'] : null;
$selected_member_id = isset($_POST['member_id']) ? $_POST['member_id'] : null;

// Fetch assigned members for the selected coach, excluding inactive members
$members = [];
if ($selected_coach_id) {
    $sql_members = "SELECT * FROM member WHERE coach_id = ? AND status = 'active'";
    $stmt_members = $conn->prepare($sql_members);
    $stmt_members->bind_param("i", $selected_coach_id);
    $stmt_members->execute();
    $members = $stmt_members->get_result()->fetch_all(MYSQLI_ASSOC);
}

// Fetch progress data for the selected member
$progress_data = [];
if ($selected_member_id) {
    $sql_progress = "
        SELECT 
            up.workout_date, 
            up.weight, 
            up.workouts_per_day, 
            wt.name, 
            wt.reps, 
            wt.sets, 
            wt.notes, 
            wt.status
        FROM 
            user_progress up
        LEFT JOIN 
            workout_templates wt 
        ON 
            up.member_id = wt.member_id 
        WHERE 
            up.member_id = ?
        ORDER BY 
            up.workout_date ASC";
    $stmt_progress = $conn->prepare($sql_progress);
    if ($stmt_progress === false) {
        die("Error preparing statement for progress: " . $conn->error);
    }
    $stmt_progress->bind_param("i", $selected_member_id);
    $stmt_progress->execute();
    $progress_data = $stmt_progress->get_result()->fetch_all(MYSQLI_ASSOC);
}
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>View Progress</title>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <link rel="stylesheet" href="stylesheet/style_view_progress.css">
</head>
<body>
    <div class="container">
        <div class="flex-container">
            <!-- Coach List -->
            <div class="card-1">
                <h2>Coach List</h2>
                <form method="POST">
                    <ul>
                        <?php while ($coach = $result_coaches->fetch_assoc()) : ?>
                            <li>
                                <button type="submit" name="coach_id" value="<?php echo $coach['coach_id']; ?>">
                                    <?php echo htmlspecialchars($coach['username']); ?> 
                                    (Specialty: <?php echo htmlspecialchars($coach['specialty']); ?>)
                                </button>
                            </li>
                        <?php endwhile; ?>
                    </ul>
                </form>
            </div>

            <!-- Assigned Members -->
            <?php if ($selected_coach_id) : ?>
                <div class="card-2">
                    <h2>Assigned Members</h2>
                    <?php if (count($members) > 0) : ?>
                        <form method="POST">
                            <input type="hidden" name="coach_id" value="<?php echo $selected_coach_id; ?>">
                            <ul>
                                <?php foreach ($members as $member) : ?>
                                    <li>
                                        <button type="submit" name="member_id" value="<?php echo $member['member_id']; ?>">
                                            <?php echo htmlspecialchars($member['username']); ?>
                                        </button>
                                    </li>
                                <?php endforeach; ?>
                            </ul>
                        </form>
                    <?php else : ?>
                        <p>No active members assigned to this coach.</p>
                    <?php endif; ?>
                </div>
            <?php endif; ?>
        </div>

        <!-- Member Progress -->
        <?php if ($selected_member_id && count($progress_data) > 0) : ?>
            <div class="card-3">
                <h2>Member Progress</h2>
                <table>
                    <thead>
                        <tr>
                            <th>Given Date</th>
                            <th>Weight (kg)</th>
                            <th>Workout Name</th>
                            <th>Reps</th>
                            <th>Sets</th>
                            <th>Workouts Per Day</th>
                            <th>Notes</th>
                            <th>Status</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($progress_data as $progress) : 
                            $status_class = ''; // Determine status class
                            if (strtolower($progress['status']) === 'accepted') {
                                $status_class = 'status-accepted';
                            } elseif (strtolower($progress['status']) === 'pending') {
                                $status_class = 'status-pending';
                            } elseif (strtolower($progress['status']) === 'rejected') {
                                $status_class = 'status-rejected';
                            }
                        ?>
                            <tr>
                                <td><?php echo htmlspecialchars($progress['workout_date']); ?></td>
                                <td><?php echo htmlspecialchars($progress['weight']); ?></td>
                                <td><?php echo htmlspecialchars($progress['name']); ?></td>
                                <td><?php echo htmlspecialchars($progress['reps']); ?></td>
                                <td><?php echo htmlspecialchars($progress['sets']); ?></td>
                                <td><?php echo htmlspecialchars($progress['workouts_per_day']); ?></td>
                                <td><?php echo htmlspecialchars($progress['notes']); ?></td>
                                <td class="<?php echo $status_class; ?>">
                                    <?php echo htmlspecialchars($progress['status']); ?>
                                </td>
                            </tr>
                        <?php endforeach; ?>
                    </tbody>
                </table>
                <div class="chart-container">
                    <!-- Bar Chart for Workouts Per Day -->
                    <canvas id="workoutsPerDayChart"></canvas>
                </div>
                <div class="chart-container">
                    <!-- Line Chart for Weight Progress -->
                    <canvas id="progressChart"></canvas>
                </div>
                <script>
                    // Bar chart for workouts per day
                    const timesCtx = document.getElementById('workoutsPerDayChart').getContext('2d');
                    const workoutsPerDayData = {
                        labels: <?php echo json_encode(array_column($progress_data, 'workout_date')); ?>,
                        datasets: [
                            {
                                label: 'Workouts Per Day',
                                data: <?php echo json_encode(array_column($progress_data, 'workouts_per_day')); ?>,
                                backgroundColor: 'green',
                                borderColor: 'darkgreen',
                                borderWidth: 1,
                            },
                        ]
                    };
                    const timesConfig = {
                        type: 'bar',
                        data: workoutsPerDayData,
                        options: {
                            responsive: true,
                            plugins: {
                                legend: { position: 'top' },
                                title: { display: true, text: 'Workouts Per Day Progress' }
                            },
                            scales: {
                                x: { title: { display: true, text: 'Date' } },
                                y: { title: { display: true, text: 'Workouts Per Day' } },
                            },
                            maintainAspectRatio: false,
                        },
                    };
                    new Chart(timesCtx, timesConfig);

                    // Line chart for weight progress
                    const ctx = document.getElementById('progressChart').getContext('2d');
                    const progressData = {
                        labels: <?php echo json_encode(array_column($progress_data, 'workout_date')); ?>,
                        datasets: [
                            {
                                label: 'Weight (kg)',
                                data: <?php echo json_encode(array_column($progress_data, 'weight')); ?>,
                                borderColor: 'blue',
                                borderWidth: 2,
                                fill: false,
                            },
                        ]
                    };
                    const progressConfig = {
                        type: 'line',
                        data: progressData,
                        options: {
                            responsive: true,
                            plugins: {
                                legend: { position: 'top' },
                                title: { display: true, text: 'Member Weight Progress Over Time' }
                            },
                            scales: {
                                x: { title: { display: true, text: 'Date' } },
                                y: { title: { display: true, text: 'Weight (kg)' } },
                            },
                            maintainAspectRatio: false,
                        },
                    };
                    new Chart(ctx, progressConfig);
                </script>
            </div>
        <?php else : ?>
            <p>No progress data available for this member.</p>
        <?php endif; ?>
    </div>
</body>
</html>

<?php
// Close the database connection
$conn->close();
?>
