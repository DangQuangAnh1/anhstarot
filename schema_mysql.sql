-- ============================================================
-- Tarot Database Schema (MySQL 8.0+)
-- Source: dcode.tw/language/en/tarot
-- ============================================================

CREATE DATABASE IF NOT EXISTS tarot_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE tarot_db;

-- ------------------------------------------------------------
-- 1. tarot_cards — bảng chính, 78 dòng
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS tarot_cards (
    id              SMALLINT     PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,
    name_vn         VARCHAR(100),

    arcana_type     ENUM('Major','Minor') NOT NULL,
    arcana_type_vn  VARCHAR(20),

    suit            ENUM('Wands','Cups','Swords','Pentacles'),
    suit_vn         VARCHAR(30),

    card_number     VARCHAR(10),
    card_number_vn  VARCHAR(20),

    astrology       VARCHAR(50),
    astrology_vn    VARCHAR(50),

    element         VARCHAR(30),
    element_vn      VARCHAR(30),

    image_url       VARCHAR(255),

    description     TEXT,
    description_vn  TEXT,

    upright_general     TEXT,
    upright_general_vn  TEXT,

    upright_love        TEXT,
    upright_love_vn     TEXT,

    upright_career      TEXT,
    upright_career_vn   TEXT,

    upright_finances    TEXT,
    upright_finances_vn TEXT,

    reversed_general     TEXT,
    reversed_general_vn  TEXT,

    reversed_love        TEXT,
    reversed_love_vn     TEXT,

    reversed_career      TEXT,
    reversed_career_vn   TEXT,

    reversed_finances    TEXT,
    reversed_finances_vn TEXT,

    yes_no_answer           ENUM('Yes','No','Maybe'),
    yes_no_answer_vn        VARCHAR(10),

    yes_no_explanation      TEXT,
    yes_no_explanation_vn   TEXT,

    time_past       TEXT,
    time_past_vn    TEXT,

    time_present    TEXT,
    time_present_vn TEXT,

    time_future     TEXT,
    time_future_vn  TEXT,

    source_url   VARCHAR(255),
    crawled_at   DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at   DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 2. tarot_keywords — từ khóa xuôi / ngược, nhiều dòng mỗi lá
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS tarot_keywords (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    card_id    SMALLINT    NOT NULL,
    type       ENUM('upright','reversed') NOT NULL,
    keyword    VARCHAR(100) NOT NULL,
    keyword_vn VARCHAR(100),
    sort_order SMALLINT DEFAULT 0,

    FOREIGN KEY (card_id) REFERENCES tarot_cards(id) ON DELETE CASCADE,
    INDEX idx_kw_card_type (card_id, type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------
-- 3. tarot_faqs — câu hỏi thường gặp, nhiều dòng mỗi lá
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS tarot_faqs (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    card_id     SMALLINT NOT NULL,
    question    TEXT NOT NULL,
    question_vn TEXT,
    answer      TEXT NOT NULL,
    answer_vn   TEXT,
    sort_order  SMALLINT DEFAULT 0,

    FOREIGN KEY (card_id) REFERENCES tarot_cards(id) ON DELETE CASCADE,
    INDEX idx_faq_card (card_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
