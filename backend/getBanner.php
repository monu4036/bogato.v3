<?php
require_once 'config.php';

$database = new DatabaseConfig();
$db = $database->getConnection();

if (!$db) {
    sendResponse(['error' => 'Database connection failed'], 500);
}

$method = $_SERVER['REQUEST_METHOD'];

switch ($method) {
    case 'GET':
        getBannerImages($db);
        break;
    
    default:
        sendResponse(['error' => 'Method not allowed'], 405);
}

function getBannerImages($db) {
    try {
        // Get banner images with proper image URL handling
        $query = "SELECT id, title, subtitle, image_url, link_url, sort_order 
                  FROM banner_images 
                  WHERE is_active = 1 
                  ORDER BY sort_order ASC";
        $stmt = $db->prepare($query);
        $stmt->execute();
        $banners = $stmt->fetchAll();
        
        // Format banner data with proper image URL handling
        $formatted_banners = array_map(function($banner) {
            return [
                'id' => (int)$banner['id'],
                'title' => $banner['title'],
                'subtitle' => $banner['subtitle'],
                'image_url' => getFullImageUrl($banner['image_url']),
                'link_url' => $banner['link_url'],
                'sort_order' => (int)$banner['sort_order'],
                // For compatibility with frontend
                'blog_link' => $banner['link_url']
            ];
        }, $banners);
        
        sendResponse(['banners' => $formatted_banners]);
        
    } catch (PDOException $e) {
        sendResponse(['error' => 'Database query failed: ' . $e->getMessage()], 500);
    }
}
?>