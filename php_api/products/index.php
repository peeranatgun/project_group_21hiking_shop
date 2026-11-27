<?php
// GET    /products/index.php            รายการสินค้า (?q=ค้นหา &category=)
// GET    /products/index.php?id=1       รายละเอียดสินค้า
// POST   /products/index.php            เพิ่มสินค้า   (admin)
// PUT    /products/index.php?id=1       แก้ไขสินค้า   (admin)
// DELETE /products/index.php?id=1       ลบสินค้า      (admin)
require_once __DIR__ . '/../core.php';

/**
 * แปลงค่าคอลัมน์ image (JSON array / string เดี่ยว / NULL) ให้เป็นรายการรูปภาพเสมอ
 */
function normalize_product_images($raw): array {
  if ($raw === null || $raw === '') {
    return [];
  }
  if (is_array($raw)) {
    return array_values(array_filter(array_map(fn($v) => is_string($v) ? trim($v) : '', $raw)));
  }
  if (is_string($raw)) {
    $trimmed = trim($raw);
    if ($trimmed === '') {
      return [];
    }
    if ($trimmed[0] === '[') {
      $decoded = json_decode($trimmed, true);
      if (json_last_error() === JSON_ERROR_NONE && is_array($decoded)) {
        return array_values(array_filter(array_map(fn($v) => is_string($v) ? trim($v) : '', $decoded)));
      }
    }
    return [$trimmed];
  }
  return [];
}

/**
 * เตรียมข้อมูลฟิลด์ image และ images ก่อนส่งออกทาง API
 */
function format_product(array $row): array {
  $images = normalize_product_images($row['image'] ?? null);
  $row['images'] = $images;
  $row['image'] = $images[0] ?? null;
  return $row;
}

/**
 * แปลงค่า input รูปภาพจากฝั่ง Admin ก่อนบันทึกลงคอลัมน์ image
 */
function encode_product_images_input(array $in): ?string {
  if (array_key_exists('images', $in)) {
    $images = normalize_product_images($in['images']);
    return !empty($images) ? json_encode($images, JSON_UNESCAPED_SLASHES) : null;
  }

  if (array_key_exists('image', $in)) {
    $images = normalize_product_images($in['image']);
    if (empty($images)) {
      return null;
    }
    // ถ้าเป็นสตริงเดี่ยวที่ไม่ได้มาจาก JSON array ให้เก็บเป็นสตริงตามเดิม หรือถ้าส่งมาหลายรูปให้เก็บเป็น JSON
    if (count($images) === 1 && is_string($in['image']) && trim($in['image'])[0] !== '[') {
      return trim($in['image']);
    }
    return json_encode($images, JSON_UNESCAPED_SLASHES);
  }

  return null;
}

$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
  if (isset($_GET['id'])) {
    $s = $pdo->prepare("SELECT * FROM products WHERE id=?");
    $s->execute([(int)$_GET['id']]);
    $p = $s->fetch();
    if (!$p) json_out(['error' => 'ไม่พบสินค้า'], 404);
    json_out(format_product($p));
  }
  $sql = "SELECT * FROM products WHERE 1";
  $params = [];
  if (!empty($_GET['q']))        { $sql .= " AND name LIKE ?";  $params[] = '%' . $_GET['q'] . '%'; }
  if (!empty($_GET['category'])) { $sql .= " AND category=?";   $params[] = $_GET['category']; }
  $s = $pdo->prepare($sql . " ORDER BY id DESC");
  $s->execute($params);
  $rows = array_map('format_product', $s->fetchAll());
  json_out($rows);
}

require_admin($pdo);
$in = get_input();

if ($method === 'POST' || $method === 'PUT') {
  $name = trim($in['name'] ?? '');
  $price = $in['price'] ?? null;
  if ($name === '' || !is_numeric($price) || $price < 0)
    json_out(['error' => 'กรุณากรอกชื่อและราคาให้ถูกต้อง'], 422);

  $encodedImages = encode_product_images_input($in);

  if ($method === 'POST') {
    $vals = [
      $name,
      $in['description'] ?? '',
      $price,
      (int)($in['stock'] ?? 0),
      $in['sizes'] ?? 'S,M,L,XL',
      $in['category'] ?? null,
      $encodedImages
    ];
    $pdo->prepare("INSERT INTO products (name,description,price,stock,sizes,category,image) VALUES (?,?,?,?,?,?,?)")
        ->execute($vals);
    json_out(['message' => 'เพิ่มสินค้าสำเร็จ', 'id' => $pdo->lastInsertId()], 201);
  }

  $id = (int)($_GET['id'] ?? 0);
  $s = $pdo->prepare("SELECT image FROM products WHERE id=?");
  $s->execute([$id]);
  $existing = $s->fetch();
  if (!$existing) json_out(['error' => 'ไม่พบสินค้า'], 404);

  // หากไม่ได้ส่งฟิลด์ images หรือ image มาใน PUT ให้คงค่าเดิมไว้
  $finalImage = (array_key_exists('images', $in) || array_key_exists('image', $in))
    ? $encodedImages
    : $existing['image'];

  $vals = [
    $name,
    $in['description'] ?? '',
    $price,
    (int)($in['stock'] ?? 0),
    $in['sizes'] ?? 'S,M,L,XL',
    $in['category'] ?? null,
    $finalImage,
    $id
  ];
  $pdo->prepare("UPDATE products SET name=?,description=?,price=?,stock=?,sizes=?,category=?,image=? WHERE id=?")
      ->execute($vals);
  json_out(['message' => 'แก้ไขสินค้าสำเร็จ']);
}

if ($method === 'DELETE') {
  try {
    $pdo->prepare("DELETE FROM products WHERE id=?")->execute([(int)($_GET['id'] ?? 0)]);
    json_out(['message' => 'ลบสินค้าสำเร็จ']);
  } catch (PDOException $e) {
    json_out(['error' => 'ลบไม่ได้ เพราะสินค้านี้มีอยู่ในคำสั่งซื้อ'], 409);
  }
}

json_out(['error' => 'Method not allowed'], 405);