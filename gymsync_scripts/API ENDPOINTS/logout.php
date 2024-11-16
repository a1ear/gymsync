<?php

// Enable CORS
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

session_start();

// Destroy the session to log the user out
session_destroy();

// Return a JSON response
echo json_encode(['success' => true, 'message' => 'Logged out successfully.']);
?>
