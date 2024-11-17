<?php
include 'db_connect.php';

// Check if gym_id is provided
if (isset($_POST['delete_gym']) && isset($_POST['gym_id'])) {
    $gym_id = $_POST['gym_id'];

    // Mark the gym as deleted by updating the 'is_deleted' column
    $sql = "UPDATE gyms SET is_deleted = 1 WHERE gym_id = ?";
    $stmt = $conn->prepare($sql);
    $stmt->bind_param("i", $gym_id);

    if ($stmt->execute()) {
        header("Location: admin_homepage.php?page=gym_add&success=2");
        exit();
    } else {
        echo "Error deleting gym: " . $conn->error;
    }
    $stmt->close();
}

$conn->close();
?>
