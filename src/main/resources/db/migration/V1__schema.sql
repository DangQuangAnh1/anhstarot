-- ============================================================
-- AnhsTarot: schema dữ liệu tham chiếu (lá bài + can chi + tử vi + ngày cưới + prompt)
-- Bảng người dùng/lịch sử xem tạo ở migration riêng khi làm phần đăng nhập.
-- ============================================================

-- ---------- Tarot ----------
CREATE TABLE tarot_cards (
    id              SMALLINT     PRIMARY KEY,
    slug            VARCHAR(100) NULL,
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
);

CREATE TABLE tarot_keywords (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    card_id    SMALLINT    NOT NULL,
    type       ENUM('upright','reversed') NOT NULL,
    keyword    VARCHAR(100) NOT NULL,
    keyword_vn VARCHAR(100),
    sort_order SMALLINT DEFAULT 0,
    FOREIGN KEY (card_id) REFERENCES tarot_cards(id) ON DELETE CASCADE,
    INDEX idx_kw_card_type (card_id, type)
);

CREATE TABLE tarot_faqs (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    card_id     SMALLINT NOT NULL,
    question    TEXT NOT NULL,
    question_vn TEXT,
    answer      TEXT NOT NULL,
    answer_vn   TEXT,
    sort_order  SMALLINT DEFAULT 0,
    FOREIGN KEY (card_id) REFERENCES tarot_cards(id) ON DELETE CASCADE,
    INDEX idx_faq_card (card_id)
);

-- Vị trí lá trong từng kiểu trải (1/3/5 lá) — trước đây là POSITIONS trong main.py
CREATE TABLE tarot_spread_position (
    spread_size  TINYINT     NOT NULL,
    position_idx TINYINT     NOT NULL,
    label        VARCHAR(50) NOT NULL,
    PRIMARY KEY (spread_size, position_idx)
);

-- Chủ đề câu hỏi — trước đây là THEME_LABEL trong main.py
CREATE TABLE tarot_theme (
    code       VARCHAR(20) PRIMARY KEY,
    label      VARCHAR(50) NOT NULL,
    sort_order TINYINT     NOT NULL DEFAULT 0
);

-- ---------- Can chi / ngũ hành ----------
-- Các bảng tên Việt dùng utf8mb4_0900_as_cs: utf8mb4_unicode_ci coi 'Tý' = 'Tỵ' nên tra theo tên sẽ lẫn.
CREATE TABLE ngu_hanh (
    ten     VARCHAR(10) PRIMARY KEY,
    sinh_ra VARCHAR(10) NOT NULL COMMENT 'Hành mà hành này sinh ra',
    khac    VARCHAR(10) NOT NULL COMMENT 'Hành mà hành này khắc'
) COLLATE utf8mb4_0900_as_cs;

CREATE TABLE thien_can (
    idx      TINYINT     PRIMARY KEY,
    ten      VARCHAR(10) NOT NULL UNIQUE,
    ngu_hanh VARCHAR(10) NOT NULL,
    am_duong ENUM('am','duong') NOT NULL
) COLLATE utf8mb4_0900_as_cs;

CREATE TABLE dia_chi (
    idx            TINYINT     PRIMARY KEY,
    ten            VARCHAR(10) NOT NULL UNIQUE,
    con_giap       VARCHAR(10) NOT NULL,
    ngu_hanh       VARCHAR(10) NOT NULL,
    gio_range      VARCHAR(10) NOT NULL,
    hanh_vuong_mua VARCHAR(10) NOT NULL COMMENT 'Hành vượng của mùa khi Chi này là chi tháng',
    tam_hop_nhom   VARCHAR(20) NOT NULL
) COLLATE utf8mb4_0900_as_cs;

-- 60 Giáp Tý -> mệnh nạp âm
CREATE TABLE nap_am (
    cycle_idx TINYINT     PRIMARY KEY,
    can       VARCHAR(10) NOT NULL,
    chi       VARCHAR(10) NOT NULL,
    ten       VARCHAR(30) NOT NULL,
    ngu_hanh  VARCHAR(10) NOT NULL,
    UNIQUE KEY uq_nap_am_can_chi (can, chi)
) COLLATE utf8mb4_0900_as_cs;

-- Ý nghĩa (nạp âm, con giáp, can, mùa, thập thần, vai trò trụ) — giữ nguyên cấu trúc bản cũ
CREATE TABLE astro_meanings (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    category    VARCHAR(20)  NOT NULL,
    meaning_key VARCHAR(50)  NOT NULL,
    label       VARCHAR(150),
    meaning     TEXT         NOT NULL,
    sort_order  INT          NOT NULL DEFAULT 0,
    updated_at  TIMESTAMP    NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_category_key (category, meaning_key)
) COLLATE utf8mb4_0900_as_cs;

-- ---------- Tử vi đẩu số ----------
CREATE TABLE tuvi_cuc (
    ngu_hanh             VARCHAR(10) PRIMARY KEY,
    so_cuc               TINYINT NOT NULL UNIQUE,
    truong_sinh_khoi_chi TINYINT NOT NULL COMMENT 'Index Chi khởi vòng Trường Sinh'
) COLLATE utf8mb4_0900_as_cs;

CREATE TABLE tuvi_cung (
    offset_tu_menh TINYINT     PRIMARY KEY,
    ten            VARCHAR(20) NOT NULL,
    co_the_la_than BOOLEAN     NOT NULL DEFAULT FALSE
) COLLATE utf8mb4_0900_as_cs;

CREATE TABLE tuvi_chinh_tinh (
    ten           VARCHAR(20) PRIMARY KEY,
    vong          ENUM('tu_vi','thien_phu') NOT NULL COMMENT 'tu_vi đi nghịch, thien_phu đi thuận',
    offset_vi_tri TINYINT NOT NULL
) COLLATE utf8mb4_0900_as_cs;

CREATE TABLE tuvi_sao_theo_can (
    can            VARCHAR(10) PRIMARY KEY,
    thien_khoi_chi TINYINT NOT NULL,
    thien_viet_chi TINYINT NOT NULL,
    loc_ton_chi    TINYINT NOT NULL
) COLLATE utf8mb4_0900_as_cs;

CREATE TABLE tuvi_tam_hop (
    nhom               VARCHAR(20) PRIMARY KEY,
    hoa_tinh_khoi_chi  TINYINT NOT NULL,
    linh_tinh_khoi_chi TINYINT NOT NULL,
    thien_ma_chi       TINYINT NOT NULL
) COLLATE utf8mb4_0900_as_cs;

CREATE TABLE tuvi_vong_sao (
    vong   VARCHAR(20) NOT NULL,
    thu_tu TINYINT     NOT NULL,
    ten    VARCHAR(20) NOT NULL,
    PRIMARY KEY (vong, thu_tu)
) COLLATE utf8mb4_0900_as_cs;

-- ---------- Ngày cưới ----------
CREATE TABLE wedding_ngay_ky (
    ngay_am TINYINT NOT NULL,
    loai    ENUM('tam_nuong','nguyet_ky') NOT NULL,
    PRIMARY KEY (ngay_am, loai)
) COLLATE utf8mb4_0900_as_cs;

CREATE TABLE wedding_hoang_dao (
    thang_am TINYINT NOT NULL,
    chi_idx  TINYINT NOT NULL,
    PRIMARY KEY (thang_am, chi_idx)
) COLLATE utf8mb4_0900_as_cs;

-- ---------- Cấu hình ----------
CREATE TABLE app_param (
    param_key   VARCHAR(60)  PRIMARY KEY,
    param_value VARCHAR(255) NOT NULL,
    ghi_chu     VARCHAR(255)
);

-- Prompt luận giải cho từng loại bói (không chứa API key)
CREATE TABLE reading_prompt (
    kind          VARCHAR(20)   PRIMARY KEY,
    system_prompt TEXT          NOT NULL,
    max_tokens    SMALLINT      NOT NULL,
    temperature   DECIMAL(3,2)  NOT NULL,
    updated_at    TIMESTAMP     NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
