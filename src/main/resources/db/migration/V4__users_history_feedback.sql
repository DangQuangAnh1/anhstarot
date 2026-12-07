-- Bảng người dùng, lịch sử xem, góp ý, admin. Chỉ cấu trúc, lấy từ DB bản Python cũ. Không chứa dữ liệu hay khóa bí mật.
-- Khóa API (OpenAI, Google) không lưu ở app_settings nữa mà đặt trong biến môi trường; bảng giữ lại để tương thích.

CREATE TABLE IF NOT EXISTS `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `email` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL DEFAULT '',
  `password_hash` varchar(255) DEFAULT NULL,
  `google_id` varchar(255) DEFAULT NULL,
  `avatar_url` varchar(512) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`),
  UNIQUE KEY `google_id` (`google_id`)
) ENGINE=InnoDB
;
CREATE TABLE IF NOT EXISTS `admins` (
  `id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(64) DEFAULT NULL,
  `email` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL DEFAULT '',
  `password_hash` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB
;
CREATE TABLE IF NOT EXISTS `readings` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `question` text NOT NULL,
  `theme` varchar(50) DEFAULT NULL,
  `spread` tinyint DEFAULT NULL,
  `cards_json` text,
  `ai_response` text,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `readings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB
;
CREATE TABLE IF NOT EXISTS `feedback` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `name` varchar(100) DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `rating` tinyint DEFAULT NULL,
  `message` text NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `user_id` (`user_id`),
  KEY `idx_feedback_created` (`created_at`),
  CONSTRAINT `feedback_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB
;
CREATE TABLE IF NOT EXISTS `app_settings` (
  `key` varchar(50) NOT NULL,
  `value` text,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`key`)
) ENGINE=InnoDB
;
CREATE TABLE IF NOT EXISTS `horoscope_readings` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `ho_ten` varchar(100) DEFAULT NULL,
  `question` varchar(500) DEFAULT NULL,
  `relation_info` varchar(255) DEFAULT NULL,
  `gender` enum('male','female','other') DEFAULT NULL,
  `birth_date` date NOT NULL,
  `birth_time` time DEFAULT NULL,
  `birth_place` varchar(255) DEFAULT NULL,
  `lunar_day` tinyint NOT NULL,
  `lunar_month` tinyint NOT NULL,
  `lunar_year` smallint NOT NULL,
  `is_leap_month` tinyint(1) NOT NULL DEFAULT '0',
  `can_year` varchar(10) NOT NULL,
  `chi_year` varchar(10) NOT NULL,
  `can_month` varchar(10) DEFAULT NULL,
  `chi_month` varchar(10) DEFAULT NULL,
  `can_day` varchar(10) DEFAULT NULL,
  `chi_day` varchar(10) DEFAULT NULL,
  `can_hour` varchar(10) DEFAULT NULL,
  `chi_hour` varchar(10) DEFAULT NULL,
  `con_giap` varchar(20) NOT NULL,
  `menh_nap_am` varchar(50) NOT NULL,
  `chart_json` longtext,
  `ai_response` longtext NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_horoscope_user` (`user_id`),
  KEY `idx_horoscope_created` (`created_at`),
  CONSTRAINT `horoscope_readings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB
;
CREATE TABLE IF NOT EXISTS `bazi_readings` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `ho_ten` varchar(100) DEFAULT NULL,
  `question` varchar(500) DEFAULT NULL,
  `relation_info` varchar(255) DEFAULT NULL,
  `gender` enum('male','female','other') DEFAULT NULL,
  `birth_date` date NOT NULL,
  `birth_time` time DEFAULT NULL,
  `birth_place` varchar(255) DEFAULT NULL,
  `lunar_day` tinyint NOT NULL,
  `lunar_month` tinyint NOT NULL,
  `lunar_year` smallint NOT NULL,
  `is_leap_month` tinyint(1) NOT NULL DEFAULT '0',
  `can_year` varchar(10) NOT NULL,
  `chi_year` varchar(10) NOT NULL,
  `can_month` varchar(10) DEFAULT NULL,
  `chi_month` varchar(10) DEFAULT NULL,
  `can_day` varchar(10) DEFAULT NULL,
  `chi_day` varchar(10) DEFAULT NULL,
  `can_hour` varchar(10) DEFAULT NULL,
  `chi_hour` varchar(10) DEFAULT NULL,
  `nhat_chu` varchar(10) NOT NULL,
  `ngu_hanh_kim` tinyint NOT NULL DEFAULT '0',
  `ngu_hanh_moc` tinyint NOT NULL DEFAULT '0',
  `ngu_hanh_thuy` tinyint NOT NULL DEFAULT '0',
  `ngu_hanh_hoa` tinyint NOT NULL DEFAULT '0',
  `ngu_hanh_tho` tinyint NOT NULL DEFAULT '0',
  `ai_response` longtext NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_bazi_user` (`user_id`),
  KEY `idx_bazi_created` (`created_at`),
  CONSTRAINT `bazi_readings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB
;
CREATE TABLE IF NOT EXISTS `vantrinh_readings` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `ho_ten` varchar(100) DEFAULT NULL,
  `question` varchar(500) DEFAULT NULL,
  `relation_info` varchar(255) DEFAULT NULL,
  `gender` enum('male','female','other') DEFAULT NULL,
  `birth_date` date NOT NULL,
  `birth_time` time DEFAULT NULL,
  `birth_place` varchar(255) DEFAULT NULL,
  `nhat_chu` varchar(10) NOT NULL,
  `dai_van_order` tinyint NOT NULL,
  `dai_van_can` varchar(10) NOT NULL,
  `dai_van_chi` varchar(10) NOT NULL,
  `dai_van_start_age` tinyint NOT NULL,
  `ai_response` longtext NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_vantrinh_user` (`user_id`),
  KEY `idx_vantrinh_created` (`created_at`),
  CONSTRAINT `vantrinh_readings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB
;
CREATE TABLE IF NOT EXISTS `wedding_date_readings` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `ten_chu_re` varchar(100) DEFAULT NULL,
  `ten_co_dau` varchar(100) DEFAULT NULL,
  `chi_tuoi_chu_re` varchar(10) DEFAULT NULL,
  `chi_tuoi_co_dau` varchar(10) DEFAULT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `total_scanned` int NOT NULL,
  `good_dates_json` text NOT NULL,
  `ai_response` text NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_wedding_user` (`user_id`),
  KEY `idx_wedding_created` (`created_at`),
  CONSTRAINT `wedding_date_readings_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB
;
