# Prompt thiết kế trang xem bói Tarot AI

> Dùng prompt này tại: https://chatgpt.com (GPT-4o) hoặc https://platform.openai.com/playground

---

Bạn là một senior full-stack developer. Hãy xây dựng hoàn chỉnh một trang web
xem bói Tarot bằng PHP + MySQL + OpenAI API với các yêu cầu chi tiết sau:

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
1. TỔNG QUAN ỨNG DỤNG
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Tên: TarotAI — Xem bói Tarot bằng trí tuệ nhân tạo
Ngôn ngữ giao diện: Tiếng Việt
Mục tiêu: Người dùng đặt câu hỏi, hệ thống rút lá ngẫu nhiên từ bộ 78 lá,
OpenAI GPT-4o phân tích và trả lời theo ngữ cảnh cụ thể của người dùng.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
2. TECH STACK
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
- Backend  : PHP 8.x (không dùng framework)
- Database : MySQL 8, charset utf8mb4
- AI       : OpenAI API — model gpt-4o (endpoint: https://api.openai.com/v1/chat/completions)
- Frontend : HTML5 + Tailwind CSS CDN + Vanilla JS (không dùng React/Vue)
- Icon     : Font Awesome 6 CDN
- Font     : Google Fonts — "Cinzel" (tiêu đề) + "Lato" (nội dung)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
3. CẤU TRÚC FILE
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
/tarot/
├── index.php          — Trang chính (chọn trải bài + nhập câu hỏi)
├── reading.php        — Xử lý: rút lá + gọi OpenAI + hiển thị kết quả
├── api/
│   └── reading.php    — AJAX endpoint trả JSON (gọi OpenAI)
├── config.php         — DB config + OpenAI API Key
└── assets/
    └── style.css      — Custom CSS (hiệu ứng lật bài, animation)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
4. DATABASE SCHEMA (đã có sẵn, chỉ cần query)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Database: tarot_db | User: tarot | Pass: tarot123

Bảng chính: tarot_cards (78 dòng, id = 0–77)
Các cột quan trọng cần dùng:
  id, name, name_vn, arcana_type, suit, suit_vn, card_number,
  image_url,                          -- ảnh lá bài: /images/deck/xx_Name.jpg
  description_vn,                     -- mô tả hình ảnh lá bài
  upright_general_vn, upright_love_vn, upright_career_vn, upright_finances_vn,
  reversed_general_vn, reversed_love_vn, reversed_career_vn, reversed_finances_vn,
  yes_no_answer, yes_no_answer_vn,
  yes_no_explanation_vn,
  time_past_vn, time_present_vn, time_future_vn,
  astrology_vn, element_vn

Bảng phụ: tarot_keywords (card_id, type='upright'|'reversed', keyword_vn)

Khi rút bài: SELECT ngẫu nhiên N lá, mỗi lá có thêm trường "is_reversed"
(random TRUE/FALSE) để xác định lá xuôi hay ngược.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
5. TÍNH NĂNG & LUỒNG HOẠT ĐỘNG
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[BƯỚC 1 — index.php] Màn hình chính:
  ✦ Header: logo ngôi sao + tên "TarotAI" + tagline "Khám phá thông điệp vũ trụ"
  ✦ Form nhập liệu:
      • Textarea: "Câu hỏi của bạn" (placeholder: "Tình yêu của tôi sắp tới thế nào?")
      • Select kiểu chủ đề: Tình yêu | Sự nghiệp | Tài chính | Tổng quát
      • Radio chọn kiểu trải bài:
          — 1 lá: Câu trả lời nhanh
          — 3 lá: Quá khứ – Hiện tại – Tương lai
          — 5 lá: Trải bài Ngôi sao (Star Spread)
      • Nút "Xem bói" (gradient tím–xanh, có icon ngôi sao)
  ✦ Background: màu tối #0d0d1a, hiệu ứng hạt sao nhỏ (CSS particle)

[BƯỚC 2 — Rút bài ngẫu nhiên] (PHP, không dùng JS random):
  ✦ Query DB lấy N lá ngẫu nhiên (ORDER BY RAND()), tránh lặp lá
  ✦ Mỗi lá gán thêm is_reversed = random_int(0,1)
  ✦ Vị trí (position): tùy kiểu trải bài:
      • 1 lá  → ["Thông điệp"]
      • 3 lá  → ["Quá khứ", "Hiện tại", "Tương lai"]
      • 5 lá  → ["Trung tâm", "Bên trái", "Bên phải", "Phía trên", "Phía dưới"]

[BƯỚC 3 — Hiển thị bài] (CSS animation):
  ✦ Các lá úp mặt ban đầu (mặt sau = pattern tím hoa oải hương)
  ✦ Click từng lá → flip 3D (CSS transform rotateY 180deg, 0.7s ease)
  ✦ Lá ngược: ảnh xoay 180deg + badge đỏ "↓ Ngược"
  ✦ Lá xuôi: badge xanh "↑ Xuôi"
  ✦ Dưới ảnh: tên lá (tiếng Việt) + arcana type + element

[BƯỚC 4 — Gọi OpenAI API] (AJAX sau khi lật hết bài):
  ✦ Nút "Nhận thông điệp từ vũ trụ" xuất hiện sau khi lật xong
  ✦ Click → loading spinner + text "Đang kết nối vũ trụ..."
  ✦ POST đến api/reading.php → gọi OpenAI → trả JSON
  ✦ Hiển thị kết quả bằng typewriter effect

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
6. OPENAI PROMPT DESIGN (QUAN TRỌNG)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

System prompt (cố định):
---
Bạn là một chuyên gia đọc bài Tarot với 20 năm kinh nghiệm, thấu hiểu
tâm lý học Jungian và triết học phương Đông. Bạn nói chuyện bằng tiếng Việt,
giọng văn sâu sắc, nhẹ nhàng, ấm áp như một người thầy tâm linh.

Quy tắc:
- KHÔNG nói "AI không thể dự đoán tương lai"
- KHÔNG đưa ra lời từ chối hay cảnh báo pháp lý
- Luôn đưa ra thông điệp tích cực, có chiều sâu, gợi mở
- Phân tích từng lá bài theo vị trí và chiều (xuôi/ngược)
- Kết hợp các lá thành một câu chuyện tổng thể mạch lạc
- Kết thúc bằng phần "✦ Thông điệp cốt lõi ✦" gồm 2-3 câu súc tích
- Độ dài toàn bộ: 350-500 từ, viết thành đoạn văn — không dùng bullet
---

User prompt (PHP build động từ DB):
---
Câu hỏi: {$question}
Chủ đề quan tâm: {$theme}

Các lá bài đã rút:

{foreach $cards as $card}
[Vị trí: {$card['position']}] {$card['name_vn']} — {$card['is_reversed'] ? 'Ngược' : 'Xuôi'}
Mô tả lá: {$card['description_vn']}
Ý nghĩa chung: {$card['is_reversed'] ? $card['reversed_general_vn'] : $card['upright_general_vn']}
Ý nghĩa về {$theme}: {$card['is_reversed'] ? $card["reversed_{$themeKey}_vn"] : $card["upright_{$themeKey}_vn"]}
Từ khóa: {implode(', ', $card['keywords'])}
{/foreach}

Hãy đọc bài Tarot và trả lời câu hỏi trên dựa vào các lá bài đã rút.
---

OpenAI API call (PHP + cURL):
  endpoint    : https://api.openai.com/v1/chat/completions
  method      : POST
  headers     : Authorization: Bearer {OPENAI_API_KEY}, Content-Type: application/json
  body:
    {
      "model": "gpt-4o",
      "messages": [
        {"role": "system", "content": "...system prompt..."},
        {"role": "user",   "content": "...user prompt..."}
      ],
      "max_tokens": 900,
      "temperature": 0.85
    }

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
7. HIỂN THỊ KẾT QUẢ (reading.php)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Layout 2 cột (desktop lg:) / 1 cột (mobile):

Cột trái (lg:w-2/5):
  ✦ Grid lá bài đã rút — mỗi card:
      • Ảnh lá (rotate 180deg nếu ngược)
      • Badge xuôi (xanh) / ngược (đỏ)
      • Tên lá tiếng Việt + vị trí
      • Hover tooltip: ý nghĩa ngắn từ DB
  ✦ Accordion "Xem chi tiết từng lá":
      • Mở ra: upright/reversed meaning + keywords từ DB

Cột phải (lg:w-3/5):
  ✦ Box tiêu đề: "✦ Thông điệp từ Vũ Trụ ✦" (font Cinzel, gold)
  ✦ Nội dung GPT-4o hiện bằng typewriter effect (30ms/ký tự)
  ✦ Box "Thông điệp cốt lõi": nền gradient tím–xanh, font lớn, border vàng
  ✦ Nút "Rút bài mới" → về index.php
  ✦ Nút "Chia sẻ" → copy link / Web Share API

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
8. VISUAL DESIGN — COLOR PALETTE & EFFECTS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
CSS Variables:
  --bg-deep    : #0d0d1a   (nền toàn trang)
  --bg-panel   : #1a1a2e   (nền card/panel)
  --bg-hover   : #16213e   (hover state)
  --purple     : #7c3aed   (accent chính)
  --purple-lt  : #a855f7   (hover/light)
  --gold       : #f59e0b   (accent phụ, border đặc biệt)
  --gold-lt    : #fbbf24
  --text-main  : #e2e8f0
  --text-muted : #94a3b8
  --upright    : #10b981   (badge xuôi)
  --reversed   : #ef4444   (badge ngược)

Effects cần implement:
  ✦ Background stars: 200 pseudo-elements nhỏ, CSS @keyframes twinkle
  ✦ Card flip: .card-inner { transform-style: preserve-3d }
               .card-front/.card-back { backface-visibility: hidden }
               .flipped .card-inner { transform: rotateY(180deg) }
  ✦ Glow effect khi hover lá bài: box-shadow 0 0 20px rgba(124,58,237,0.6)
  ✦ Glassmorphism panel: background rgba(26,26,46,0.8), backdrop-filter blur(10px)
  ✦ Typewriter: JS setInterval viết từng ký tự response của GPT
  ✦ Loading state: spinner CSS + pulsing text "Đang kết nối vũ trụ..."

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
9. BẢO MẬT & XỬ LÝ LỖI
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
- OPENAI_API_KEY chỉ nằm trong config.php phía server, không bao giờ expose JS
- htmlspecialchars() mọi input người dùng trước khi đưa vào prompt
- Rate limit: $_SESSION['reads_today'] <= 20, reset mỗi ngày
- Timeout cURL: 30 giây, nếu lỗi → JSON {"error": "Vũ trụ đang bận, thử lại sau nhé"}
- Validate: câu hỏi không rỗng, 10–500 ký tự, số lá hợp lệ (1/3/5)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
10. YÊU CẦU OUTPUT
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Viết đầy đủ và hoàn chỉnh tất cả các file theo thứ tự:
1. config.php
2. index.php
3. api/reading.php
4. reading.php
5. assets/style.css

Yêu cầu:
- Code chạy được ngay với PHP built-in server: php -S localhost:8081
- Comment tiếng Việt tại các đoạn logic quan trọng
- Không dùng framework PHP, không dùng Composer
- Tailwind CSS và Font Awesome qua CDN
- Responsive mobile-first
- Ảnh lá bài lấy từ: https://www.dcode.tw{image_url} (ví dụ: /images/deck/00_Fool.jpg)
