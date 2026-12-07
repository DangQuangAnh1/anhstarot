-- ============================================================
-- Tarot Database Schema
-- Source: dcode.tw/language/en/tarot
-- Convention: mỗi cột crawl đều có cột _vn tương ứng (bản dịch tiếng Việt)
-- ============================================================

-- ------------------------------------------------------------
-- 1. BẢNG CHÍNH: tarot_cards
--    Lưu 78 lá bài, mỗi lá 1 dòng
-- ------------------------------------------------------------
CREATE TABLE tarot_cards (
    -- ── Định danh ──────────────────────────────────────────
    id              SMALLINT PRIMARY KEY,          -- 0-77 (khớp với ID trên URL /tarot/detail/{id})
    name            VARCHAR(100) NOT NULL,         -- "The Fool"
    name_vn         VARCHAR(100),                  -- "Kẻ Ngốc"

    -- ── Phân loại ──────────────────────────────────────────
    arcana_type     VARCHAR(10)  NOT NULL          -- 'Major' | 'Minor'
                    CHECK (arcana_type IN ('Major','Minor')),
    arcana_type_vn  VARCHAR(20),                   -- 'Ẩn Chính' | 'Ẩn Phụ'

    suit            VARCHAR(20)                    -- NULL với Major; 'Wands'|'Cups'|'Swords'|'Pentacles'
                    CHECK (suit IN ('Wands','Cups','Swords','Pentacles') OR suit IS NULL),
    suit_vn         VARCHAR(30),                   -- 'Gậy'|'Cốc'|'Kiếm'|'Tiền'

    card_number     VARCHAR(10),                   -- '0'..'21' với Major; 'Ace','2'..'10','Page','Knight','Queen','King'
    card_number_vn  VARCHAR(20),                   -- 'Át','2'..'10','Tùy Tùng','Hiệp Sĩ','Nữ Hoàng','Vua'

    -- ── Thuộc tính huyền học ───────────────────────────────
    astrology       VARCHAR(50),                   -- "Uranus"
    astrology_vn    VARCHAR(50),                   -- "Thiên Vương Tinh"

    element         VARCHAR(30),                   -- "Air Element"
    element_vn      VARCHAR(30),                   -- "Nguyên Tố Khí"

    -- ── Hình ảnh ───────────────────────────────────────────
    image_url       VARCHAR(255),                  -- "/images/deck/0_The_Fool.jpg"

    -- ── Mô tả hình ảnh lá bài ──────────────────────────────
    description     TEXT,                          -- Mô tả cảnh trên lá bài
    description_vn  TEXT,

    -- ── Ý nghĩa xuôi (Upright) ─────────────────────────────
    upright_general     TEXT,
    upright_general_vn  TEXT,

    upright_love        TEXT,
    upright_love_vn     TEXT,

    upright_career      TEXT,
    upright_career_vn   TEXT,

    upright_finances    TEXT,
    upright_finances_vn TEXT,

    -- ── Ý nghĩa ngược (Reversed) ───────────────────────────
    reversed_general     TEXT,
    reversed_general_vn  TEXT,

    reversed_love        TEXT,
    reversed_love_vn     TEXT,

    reversed_career      TEXT,
    reversed_career_vn   TEXT,

    reversed_finances    TEXT,
    reversed_finances_vn TEXT,

    -- ── Yes / No ───────────────────────────────────────────
    yes_no_answer           VARCHAR(10)            -- 'Yes' | 'No' | 'Maybe'
                            CHECK (yes_no_answer IN ('Yes','No','Maybe') OR yes_no_answer IS NULL),
    yes_no_answer_vn        VARCHAR(10),           -- 'Có' | 'Không' | 'Có thể'

    yes_no_explanation      TEXT,
    yes_no_explanation_vn   TEXT,

    -- ── Đọc theo thời gian (Time Reading) ──────────────────
    time_past       TEXT,
    time_past_vn    TEXT,

    time_present    TEXT,
    time_present_vn TEXT,

    time_future     TEXT,
    time_future_vn  TEXT,

    -- ── Metadata ───────────────────────────────────────────
    source_url      VARCHAR(255),                  -- URL trang crawl
    crawled_at      TIMESTAMPTZ DEFAULT NOW(),
    updated_at      TIMESTAMPTZ DEFAULT NOW()
);

-- ------------------------------------------------------------
-- 2. BẢNG TỪ KHÓA: tarot_keywords
--    Mỗi lá có nhiều từ khóa (xuôi + ngược), lưu riêng
-- ------------------------------------------------------------
CREATE TABLE tarot_keywords (
    id          SERIAL PRIMARY KEY,
    card_id     SMALLINT     NOT NULL REFERENCES tarot_cards(id) ON DELETE CASCADE,
    type        VARCHAR(10)  NOT NULL CHECK (type IN ('upright','reversed')),
    keyword     VARCHAR(100) NOT NULL,             -- "Beginnings"
    keyword_vn  VARCHAR(100),                      -- "Khởi Đầu"
    sort_order  SMALLINT     DEFAULT 0             -- thứ tự hiển thị
);

CREATE INDEX idx_keywords_card_id ON tarot_keywords(card_id);
CREATE INDEX idx_keywords_type    ON tarot_keywords(card_id, type);

-- ------------------------------------------------------------
-- 3. BẢNG FAQ: tarot_faqs
--    Mỗi lá có nhiều câu hỏi thường gặp
-- ------------------------------------------------------------
CREATE TABLE tarot_faqs (
    id          SERIAL PRIMARY KEY,
    card_id     SMALLINT NOT NULL REFERENCES tarot_cards(id) ON DELETE CASCADE,
    question    TEXT     NOT NULL,                 -- "What does The Fool mean?"
    question_vn TEXT,                              -- "The Fool có nghĩa là gì?"
    answer      TEXT     NOT NULL,
    answer_vn   TEXT,
    sort_order  SMALLINT DEFAULT 0
);

CREATE INDEX idx_faqs_card_id ON tarot_faqs(card_id);

-- ------------------------------------------------------------
-- DỮ LIỆU MẪU: The Fool (id=0)
-- ------------------------------------------------------------
INSERT INTO tarot_cards (
    id, name, name_vn,
    arcana_type, arcana_type_vn,
    suit, suit_vn,
    card_number, card_number_vn,
    astrology, astrology_vn,
    element, element_vn,
    image_url,
    description, description_vn,
    upright_general, upright_general_vn,
    upright_love, upright_love_vn,
    upright_career, upright_career_vn,
    upright_finances, upright_finances_vn,
    reversed_general, reversed_general_vn,
    reversed_love, reversed_love_vn,
    reversed_career, reversed_career_vn,
    reversed_finances, reversed_finances_vn,
    yes_no_answer, yes_no_answer_vn,
    yes_no_explanation, yes_no_explanation_vn,
    time_past, time_past_vn,
    time_present, time_present_vn,
    time_future, time_future_vn,
    source_url
) VALUES (
    0, 'The Fool', 'Kẻ Ngốc',
    'Major', 'Ẩn Chính',
    NULL, NULL,
    '0', '0',
    'Uranus', 'Thiên Vương Tinh',
    'Air Element', 'Nguyên Tố Khí',
    '/images/deck/0_The_Fool.jpg',

    -- description
    'The Fool depicts a happy youth walking joyfully towards the world. He takes the first step, vibrant, cheerful, and excited. Apart from a small bag, he carries nothing, showing no concern for the potential dangers ahead.',
    'Kẻ Ngốc mô tả một chàng trai trẻ vui vẻ bước về phía thế giới. Anh bước đi đầy sức sống, vui tươi và hứng khởi. Ngoài một chiếc túi nhỏ, anh không mang gì cả, không bận tâm đến những nguy hiểm phía trước.',

    -- upright general
    'Numbered 0, The Fool is considered a number of infinite potential. He symbolizes innocence — his future journey will shape his character. Seeing The Fool typically signifies the beginning of a new journey, filled with optimism and freedom.',
    'Được đánh số 0, Kẻ Ngốc được coi là con số của tiềm năng vô hạn. Anh tượng trưng cho sự trong sáng — hành trình tương lai sẽ định hình tính cách anh. Gặp lá này thường báo hiệu khởi đầu một hành trình mới, tràn đầy lạc quan và tự do.',

    -- upright love
    'When The Fool appears in a love Tarot reading, get ready for new adventures. Be willing to take risks, be bold, and broaden your horizons, and you may find love in the most unlikely places.',
    'Khi Kẻ Ngốc xuất hiện trong trải bài tình yêu, hãy chuẩn bị cho những cuộc phiêu lưu mới. Hãy dũng cảm mở lòng, mở rộng tầm nhìn và bạn có thể tìm thấy tình yêu ở những nơi bất ngờ nhất.',

    -- upright career
    'When The Fool appears in your career Tarot reading, a new beginning is on the horizon. If you''ve been looking for a new career path, changing jobs, getting a promotion, or starting your own business, The Fool is a welcome card.',
    'Khi Kẻ Ngốc xuất hiện trong trải bài sự nghiệp, một khởi đầu mới đang ở phía trước. Nếu bạn đang tìm kiếm hướng nghề nghiệp mới, đổi việc, thăng chức hoặc khởi nghiệp, đây là lá bài đáng mừng.',

    -- upright finances
    'Financially, you may be in a period of spontaneity and idealism. All expenses can be directed toward adventure and exploration. There may be a sense that you will have everything you need.',
    'Về tài chính, bạn có thể đang trong giai đoạn bộc phát và lý tưởng hóa. Các chi tiêu có thể hướng tới khám phá và trải nghiệm. Có cảm giác rằng bạn sẽ có đủ mọi thứ cần thiết.',

    -- reversed general
    'When encountering The Fool reversed, more negative traits manifest. This may suggest you are ignoring the consequences of your actions. The reversed Fool can indicate living in the moment with no plans for the future.',
    'Khi gặp Kẻ Ngốc ngược, các đặc điểm tiêu cực sẽ biểu hiện rõ hơn. Điều này có thể cho thấy bạn đang bỏ qua hậu quả hành động của mình. Kẻ Ngốc ngược có thể chỉ ra việc sống theo thời điểm, không có kế hoạch tương lai.',

    -- reversed love
    'When The Fool appears reversed in love, your bright, trusting nature may need to be handled with caution. You may be looking at love through rose-colored glasses but failing to see a clear picture of the relationship.',
    'Khi Kẻ Ngốc xuất hiện ngược trong tình yêu, bản tính tin tưởng sáng suốt của bạn cần được xử lý thận trọng hơn. Bạn có thể đang nhìn tình yêu qua kính màu hồng mà không thấy rõ bức tranh thực sự của mối quan hệ.',

    -- reversed career
    'You may possess all the energy in the world but lack insight, leading to actions with no consequences. Take time to understand how your behavior affects colleagues before taking action.',
    'Bạn có thể có rất nhiều năng lượng nhưng thiếu nhận thức, dẫn đến hành động bất cẩn. Hãy dành thời gian hiểu cách hành vi của bạn ảnh hưởng đến đồng nghiệp trước khi hành động.',

    -- reversed finances
    'The reversed Fool may suggest financial opportunities, but caution is advised against recklessness. Research before investing funds, as there may be unforeseen consequences.',
    'Kẻ Ngốc ngược có thể gợi ý các cơ hội tài chính, nhưng cần thận trọng tránh liều lĩnh. Hãy nghiên cứu kỹ trước khi đầu tư, vì có thể có những hậu quả không lường trước.',

    -- yes/no
    'Yes', 'Có',
    'The Fool symbolizes a new beginning and carefree adventure. It represents pure action and liberation from worldly constraints, fostering optimism. Significant decisions will be made, with the answer being affirmative.',
    'Kẻ Ngốc tượng trưng cho khởi đầu mới và cuộc phiêu lưu vô tư. Lá bài này đại diện cho hành động thuần túy và sự giải phóng khỏi ràng buộc, nuôi dưỡng sự lạc quan. Câu trả lời là khẳng định.',

    -- time: past
    'The risks you''ve taken and your initial ideas have led to success. By approaching things in a new manner, you''ve tapped into considerable potential.',
    'Những rủi ro bạn đã chấp nhận và những ý tưởng ban đầu đã dẫn đến thành công. Bằng cách tiếp cận mọi thứ theo cách mới, bạn đã khai thác được tiềm năng đáng kể.',

    -- time: present
    'At this moment, you''re entering a new phase of life. While the experience of change may seem both positive and negative, its impact will become clearer in the future.',
    'Lúc này bạn đang bước vào một giai đoạn mới của cuộc sống. Dù trải nghiệm thay đổi có vẻ vừa tích cực vừa tiêu cực, tác động của nó sẽ trở nên rõ ràng hơn trong tương lai.',

    -- time: future
    'To achieve success, you must find new methods to realize your goals. Be prepared to break free from old habits when opportunities arise.',
    'Để đạt được thành công, bạn phải tìm ra phương pháp mới để thực hiện mục tiêu. Hãy sẵn sàng thoát khỏi những thói quen cũ khi cơ hội xuất hiện.',

    'https://dcode.tw/language/en/tarot/detail/0'
);

-- Keywords cho The Fool
INSERT INTO tarot_keywords (card_id, type, keyword, keyword_vn, sort_order) VALUES
    (0, 'upright', 'Beginnings',   'Khởi Đầu',       1),
    (0, 'upright', 'Freedom',      'Tự Do',           2),
    (0, 'upright', 'Innocence',    'Trong Sáng',      3),
    (0, 'upright', 'Creativity',   'Sáng Tạo',        4),
    (0, 'upright', 'Adventure',    'Phiêu Lưu',       5),
    (0, 'upright', 'Idealism',     'Lý Tưởng Hóa',   6),
    (0, 'upright', 'Spontaneity',  'Bộc Phát',        7),
    (0, 'reversed','Recklessness', 'Liều Lĩnh',       1),
    (0, 'reversed','Carelessness', 'Bất Cẩn',         2),
    (0, 'reversed','Distraction',  'Xao Nhãng',       3),
    (0, 'reversed','Immaturity',   'Thiếu Trưởng Thành', 4),
    (0, 'reversed','Foolishness',  'Ngốc Nghếch',     5),
    (0, 'reversed','Gullibility',  'Cả Tin',          6),
    (0, 'reversed','Stagnation',   'Trì Trệ',         7),
    (0, 'reversed','Sluggishness', 'Uể Oải',          8);

-- FAQs cho The Fool
INSERT INTO tarot_faqs (card_id, question, question_vn, answer, answer_vn, sort_order) VALUES
(0,
    'What does The Fool mean?',
    'The Fool có nghĩa là gì?',
    'The Fool is a tarot card with upright keywords: Beginnings, Freedom, Innocence, Creativity, and reversed keywords: Recklessness, Carelessness, Distraction, Immaturity. Its element is Air.',
    'The Fool là lá bài tarot với từ khóa xuôi: Khởi Đầu, Tự Do, Trong Sáng, Sáng Tạo, và từ khóa ngược: Liều Lĩnh, Bất Cẩn, Xao Nhãng, Thiếu Trưởng Thành. Nguyên tố của lá là Khí.',
    1),
(0,
    'What does The Fool upright mean?',
    'The Fool xuôi có nghĩa là gì?',
    'Numbered 0, The Fool is a number of infinite potential. He symbolizes innocence and the beginning of a new journey filled with optimism and freedom.',
    'Được đánh số 0, Kẻ Ngốc là con số của tiềm năng vô hạn. Lá bài tượng trưng cho sự trong sáng và khởi đầu một hành trình mới đầy lạc quan và tự do.',
    2),
(0,
    'What does The Fool reversed mean?',
    'The Fool ngược có nghĩa là gì?',
    'When reversed, The Fool suggests recklessness and ignoring consequences. It can indicate living in the moment with no plans for the future.',
    'Khi ngược, Kẻ Ngốc gợi ý sự liều lĩnh và bỏ qua hậu quả. Lá bài có thể chỉ ra việc sống theo khoảnh khắc mà không có kế hoạch cho tương lai.',
    3),
(0,
    'What does The Fool mean for love?',
    'The Fool có ý nghĩa gì trong tình yêu?',
    'In love, The Fool encourages new adventures and taking risks. Be bold, open your heart, and you may find love in unexpected places.',
    'Trong tình yêu, Kẻ Ngốc khuyến khích những cuộc phiêu lưu mới và dám chấp nhận rủi ro. Hãy dũng cảm, mở lòng và bạn có thể tìm thấy tình yêu ở những nơi bất ngờ.',
    4),
(0,
    'What does The Fool mean for yes or no questions?',
    'The Fool trả lời yes/no như thế nào?',
    'The Fool generally indicates YES. It represents new beginnings, optimism, and taking action despite uncertainty.',
    'Kẻ Ngốc thường chỉ ra CÓ. Lá bài đại diện cho khởi đầu mới, sự lạc quan và hành động bất chấp sự không chắc chắn.',
    5);
