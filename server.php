<?php
// server.php - Serveur HTTP minimal pour image PHP
// Utilise le serveur web integre de PHP

$host = '0.0.0.0';
$port = getenv('PORT') ?: 8080;

// Simple router
$uri = $_SERVER['REQUEST_URI'] ?? '/';
$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';

// Health check
if ($uri === '/health') {
    http_response_code(200);
    echo "OK\n";
    exit;
}

// Info endpoint
if ($uri === '/info') {
    header('Content-Type: application/json');
    echo json_encode([
        'hostname' => gethostname(),
        'image' => 'php-alpine',
        'language' => 'php',
        'version' => PHP_VERSION
    ]) . "\n";
    exit;
}

// Default handler
$hostname = gethostname();
$time = date('c');
echo "Hello from {$hostname} (PHP Alpine)!\n";
echo "Time: {$time}\n";
echo "PHP Version: " . PHP_VERSION . "\n";
