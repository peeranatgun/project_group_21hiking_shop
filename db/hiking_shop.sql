-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 27, 2026 at 08:29 PM
-- Server version: 10.11.16-MariaDB
-- PHP Version: 8.5.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `hiking_shop`
--

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `status` enum('pending','paid','shipped','completed','cancelled') NOT NULL DEFAULT 'pending',
  `shipping_name` varchar(100) NOT NULL,
  `shipping_phone` varchar(20) NOT NULL,
  `shipping_address` text NOT NULL,
  `slip_image` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`id`, `user_id`, `total`, `status`, `shipping_name`, `shipping_phone`, `shipping_address`, `slip_image`, `created_at`) VALUES
(1, 1, 790.00, 'shipped', 'peeranat sawatdicahi', '000-000-0000', '99/99', NULL, '2026-11-14 07:43:36'),
(2, 1, 1290.00, 'shipped', 'peeranat sawatdicahi', '000-000-0000', '99/99', NULL, '2026-11-14 07:54:14'),
(3, 5, 1290.00, 'shipped', 'ggggg', '0006669999', '99/99', NULL, '2026-11-15 17:45:14'),
(4, 5, 1290.00, 'completed', 'ggggg', '333', '33', NULL, '2026-11-15 17:59:28'),
(5, 5, 590.00, 'completed', 'ggggg', '0210210211', '21/21', 'http://localhost/project_group_21hiking_shop/php_api/uploads/slip_5_45817ecee302.png', '2026-11-15 18:29:15'),
(6, 5, 790.00, 'cancelled', 'ggggg', '2121', '358456', NULL, '2026-11-17 16:59:15'),
(7, 5, 14900.00, 'pending', 'ggggg', '999', '99/99', NULL, '2026-11-27 18:56:20');

-- --------------------------------------------------------

--
-- Table structure for table `order_items`
--

CREATE TABLE `order_items` (
  `id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `size` varchar(10) NOT NULL,
  `quantity` int(11) NOT NULL,
  `price` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `order_items`
--

INSERT INTO `order_items` (`id`, `order_id`, `product_id`, `size`, `quantity`, `price`) VALUES
(1, 1, 2, 'S', 1, 790.00),
(2, 2, 3, 'M', 1, 1290.00),
(3, 3, 3, 'M', 1, 1290.00),
(4, 4, 3, 'M', 1, 1290.00),
(5, 5, 1, 'M', 1, 590.00),
(6, 6, 2, 'S', 1, 790.00),
(7, 7, 3, 'M', 1, 14900.00);

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `id` int(11) NOT NULL,
  `name` varchar(150) NOT NULL,
  `description` text DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `stock` int(11) NOT NULL DEFAULT 0,
  `sizes` varchar(50) NOT NULL DEFAULT 'S,M,L,XL',
  `category` varchar(50) DEFAULT NULL,
  `image` longtext DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`id`, `name`, `description`, `price`, `stock`, `sizes`, `category`, `image`, `created_at`) VALUES
(1, 'ARC\'TERYX Short-Sleeve', 'ผ้าแห้งเร็ว ระบายอากาศดี น้ำหนักเบา', 1890.00, 49, 'S,M,L,XL', 'เสื้อแขนสั้น', '[\"uploads/product_6b09d9a9451d8_0.png\",\"uploads/product_6b09d9acb5835_0.png\"]', '2026-11-14 06:39:14'),
(2, 'Rab Long-Sleeve', 'เสื้อเดินป่าแขนยาว กัน UV กัน UV50+ เหมาะกับการเดินกลางแดด', 990.00, 39, 'S,M,L,XL', 'เสื้อแขนยาว', '[\"uploads/product_6b09d8b296ff7_0.png\",\"uploads/product_6b09d8b662bac_0.png\"]', '2026-11-14 06:39:14'),
(3, 'Arc\'teryx Beta AR', 'เสื้อแจ็คเก็ตฮาร์ดเชลล์ (Hardshell) ระดับเรือธงที่เน้นความสมดุลระหว่างความทนทาน น้ำหนัก และการป้องกันสภาพอากาศรอบด้าน เหมาะทั้งการเดินป่า ปีนเขา สกีทัวริ่ง ไปจนถึงการสวมใส่ในชีวิตประจำวัน', 14900.00, 21, 'M,L,XL', 'แจ็คเก็ต', '[\"uploads/product_6aff2d5512e70.png\",\"uploads/product_6b09cda1256ba_0.jpg\",\"uploads/product_6b09cda488948_0.jpg\",\"uploads/product_6b09cda7ad501_0.jpg\"]', '2026-11-14 06:39:14'),
(5, 'The north face DRYVENT', 'กันน้ำ น้ำหนักเบา พกพาง่าย', 10900.00, 30, 'S,M,L,XL', 'แจ็คเก็ต', '[\"uploads/product_6b09d665a8526_0.png\",\"uploads/product_6b09d6694e835_0.png\",\"uploads/product_6b09d66cb8cb5_0.png\"]', '2026-11-27 19:14:45'),
(6, 'Patagonia H2no', 'กันน้ำ น้ำหนักเบา', 9999.00, 50, 'S,M,L,XL', 'แจ็คเก็ต', '[\"uploads/product_6b09d7e371b63_0.png\",\"uploads/product_6b09d7e757415_0.png\",\"uploads/product_6b09d7eb954e5_0.png\",\"uploads/product_6b09d7efcea8b_0.png\"]', '2026-11-27 19:20:47');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `password` varchar(255) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `role` enum('user','admin') NOT NULL DEFAULT 'user',
  `api_token` varchar(64) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `name`, `email`, `password`, `phone`, `address`, `role`, `api_token`, `created_at`) VALUES
(1, 'peeranat sawatdicahi', 'ggg@gmail.com', '$2y$10$AJdpKqnO4Ydj9UYOg2oi3OpAkn2qvH0li5X03Xf6uWYQJ3xVgnT2q', '000-000-0000', '99/99', 'user', 'a281a1bba4719daad3844c4eb2d07e2ea90dd6dfe98e25d1287cd02aaac05014', '2026-11-14 07:42:00'),
(2, 'Admin', 'admin@21hiking.com', '$2y$12$65J/VRmRaLq2tcrdQPArKel8vcpe85f65h86ioRW.d6QzVOKWfc8u', NULL, NULL, 'admin', '2ef4dcdf7d5c40c722ff1c4281842ad10f583ac6d62b6600c80f881a80c65d01', '2026-11-15 17:31:41'),
(3, 'GUN', 'gun@gg.com', '$2y$12$4i.9Ft0EWtZQ6iqoxszHtOw8QKG8cDcRhzHXQ4oZqGHmoD1YTpYwa', '', '', 'user', 'f0758c7919eff31ae23434114b6282380994f80e7caa361a81f1abcefa5d96ed', '2026-11-15 17:33:22'),
(4, 'admingun', 'admin@gun.com', '21102563', '', '', 'admin', NULL, '2026-11-15 17:35:40'),
(5, 'ggggg', 'user1@gg.com', '$2y$12$T8zNA2gKtIduEiHE1Owqwu6fAAwmMx88tmIepibT85sRIf12PFsg6', '', '', 'user', 'a66c24dbcfb3960226cdf2b46b18591052f4de0100296d7faeec565338ef7968', '2026-11-15 17:44:49');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `product_id` (`product_id`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

--
-- Constraints for table `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
