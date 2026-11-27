<?php
require_once __DIR__ . '/core.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['error' => 'Method not allowed']);
    exit;
}

// รองรับทั้ง key 'images' (หลายไฟล์: images[]) และ 'image' (ไฟล์เดียวแบบเดิม)
$rawFiles = null;
if (isset($_FILES['images'])) {
    $rawFiles = $_FILES['images'];
} elseif (isset($_FILES['image'])) {
    $rawFiles = $_FILES['image'];
} else {
    http_response_code(400);
    echo json_encode(['error' => 'ไม่พบไฟล์รูปภาพหรืออัปโหลดผิดพลาด']);
    exit;
}

// จัดโครงสร้างไฟล์ให้เป็นรายการเดียวกันเสมอ [name, type, tmp_name, error, size]
$files = [];
if (is_array($rawFiles['name'])) {
    $count = count($rawFiles['name']);
    for ($i = 0; $i < $count; $i++) {
        // ข้ามช่องที่ไม่ได้เลือกไฟล์
        if ($rawFiles['error'][$i] === UPLOAD_ERR_NO_FILE) {
            continue;
        }
        $files[] = [
            'name'     => $rawFiles['name'][$i],
            'type'     => $rawFiles['type'][$i],
            'tmp_name' => $rawFiles['tmp_name'][$i],
            'error'    => $rawFiles['error'][$i],
            'size'     => $rawFiles['size'][$i],
        ];
    }
} else {
    if ($rawFiles['error'] !== UPLOAD_ERR_NO_FILE) {
        $files[] = $rawFiles;
    }
}

if (empty($files)) {
    http_response_code(400);
    echo json_encode(['error' => 'กรุณาเลือกรูปภาพอย่างน้อย 1 รูป']);
    exit;
}

$maxSize = 3 * 1024 * 1024; // ไม่เกิน 3MB ต่อไฟล์ตามที่ระบุใน AdminProducts.vue
$allowedTypes = [
    'image/jpeg' => 'jpg',
    'image/png'  => 'png',
    'image/webp' => 'webp'
];

$uploadDir = __DIR__ . '/uploads/';
if (!is_dir($uploadDir)) {
    mkdir($uploadDir, 0777, true);
}

$protocol = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
$host = $_SERVER['HTTP_HOST'];
$basePath = rtrim(dirname($_SERVER['SCRIPT_NAME']), '/\\');

$finfo = finfo_open(FILEINFO_MIME_TYPE);
$uploadedUrls = [];
$uploadedPaths = [];

foreach ($files as $index => $file) {
    if ($file['error'] !== UPLOAD_ERR_OK) {
        finfo_close($finfo);
        http_response_code(400);
        echo json_encode(['error' => "อัปโหลดไฟล์ที่ " . ($index + 1) . " ผิดพลาด"]);
        exit;
    }

    if ($file['size'] > $maxSize) {
        finfo_close($finfo);
        http_response_code(400);
        echo json_encode(['error' => "ไฟล์ \"{$file['name']}\" มีขนาดเกิน 3MB"]);
        exit;
    }

    $mimeType = finfo_file($finfo, $file['tmp_name']);
    if (!isset($allowedTypes[$mimeType])) {
        finfo_close($finfo);
        http_response_code(400);
        echo json_encode(['error' => "ไฟล์ \"{$file['name']}\" รองรับเฉพาะ JPG, PNG, WEBP เท่านั้น"]);
        exit;
    }

    $ext = $allowedTypes[$mimeType];
    $fileName = 'product_' . uniqid() . '_' . $index . '.' . $ext;
    $targetPath = $uploadDir . $fileName;

    if (!move_uploaded_file($file['tmp_name'], $targetPath)) {
        finfo_close($finfo);
        http_response_code(500);
        echo json_encode(['error' => "บันทึกไฟล์ \"{$file['name']}\" ลงโฟลเดอร์ uploads ไม่สำเร็จ"]);
        exit;
    }

    $uploadedPaths[] = 'uploads/' . $fileName;
    $uploadedUrls[] = "{$protocol}://{$host}{$basePath}/uploads/{$fileName}";
}

finfo_close($finfo);

echo json_encode([
    'url'   => $uploadedUrls[0], // รูปแรก (เผื่อโค้ดเดิมเรียกใช้)
    'urls'  => $uploadedUrls,    // รายการ URL ทั้งหมด
    'paths' => $uploadedPaths,   // รายการ relative path สำหรับเก็บลงคอลัมน์ image แบบ JSON
    'json'  => json_encode($uploadedPaths, JSON_UNESCAPED_SLASHES)
]);