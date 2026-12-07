# Prompt thiết kế trang xem bói Tarot AI — Python version (AnhsTarot)

> Dùng prompt này tại: https://chatgpt.com (GPT-4o) hoặc https://platform.openai.com/playground

---

Bạn là một senior Python developer. Hãy xây dựng hoàn chỉnh một web app
xem bói Tarot bằng Python (FastAPI) + MySQL + OpenAI API với yêu cầu sau:

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
1. TỔNG QUAN ỨNG DỤNG
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Tên: AnhsTarot — Xem bói Tarot bằng trí tuệ nhân tạo
Ngôn ngữ giao diện: Tiếng Việt (có nút chuyển sang tiếng Anh ở trang /cards)
Mục tiêu: Người dùng bốc lá từ bộ 78 lá trải dạng cung tròn (fan),
OpenAI GPT-4o phân tích và trả lời bằng một đoạn văn liền mạch (không liệt kê từng lá).

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
2. TECH STACK
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
- Backend   : Python 3.x với FastAPI
- Database  : MySQL 8 (pymysql, DictCursor), charset utf8mb4
- AI        : OpenAI Python SDK (openai>=1.0) — model gpt-4o, async
- Template  : Jinja2 (tích hợp trong FastAPI)
- Frontend  : HTML5 + Tailwind CSS CDN + Vanilla JS (không React/Vue)
- Icon      : Font Awesome 6 CDN
- Font      : Google Fonts — "Cinzel" (tiêu đề) + "Lato" (nội dung)
- Server    : Uvicorn (uvicorn main:app --host 0.0.0.0 --port 8000 --reload)

Dependencies (requirements.txt):
  fastapi==0.104.1
  uvicorn[standard]==0.24.0
  pymysql==1.1.2
  openai>=1.0
  python-dotenv==0.21.1
  jinja2==3.1.6

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
3. CẤU TRÚC FILE
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
web/
├── main.py              — FastAPI app, tất cả routes
├── config.py            — Đọc .env bằng python-dotenv, plain Config class
├── database.py          — draw_cards() + get_all_cards()
├── ai.py                — SYSTEM_PROMPT, _build_prompt(), _fallback(), get_reading()
├── .env                 — OPENAI_API_KEY, DB creds (không commit)
├── requirements.txt
├── templates/
│   ├── base.html        — Layout: navbar AnhsTarot, footer, star background JS
│   ├── index.html       — Form: câu hỏi + chủ đề + kiểu trải bài
│   ├── reading.html     — Fan 78 lá + bốc bài + kết quả AI
│   └── cards.html       — Browser 78 lá: grid + search + filter + modal + lang switcher
└── static/
    ├── style.css        — Card flip 3D, glassmorphism, badges, navbar, spinner
    └── deck/            — 78 ảnh local: 00_Fool.jpg … 77_King_of_Swords.jpg

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
4. DATABASE (đã có sẵn, chỉ cần query)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Database: tarot_db | User: tarot | Password: tarot123 | Host: localhost

Bảng chính: tarot_cards (78 dòng, id = 0–77)
Các cột cần dùng:
  id, name, name_vn,
  arcana_type, arcana_type_vn, suit, suit_vn,
  image_url,                   -- /images/deck/xx_Name.jpg (serve local từ /static/deck/)
  description_vn,
  upright_general_vn, upright_love_vn, upright_career_vn, upright_finances_vn,
  reversed_general_vn, reversed_love_vn, reversed_career_vn, reversed_finances_vn,
  yes_no_answer, yes_no_answer_vn,
  time_past_vn, time_present_vn, time_future_vn,
  astrology, astrology_vn, element, element_vn,
  numerology_number

Bảng phụ: tarot_keywords
  card_id, type ('upright'|'reversed'), keyword (EN), keyword_vn, sort_order

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
5. CONFIG & ENV (config.py)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Dùng python-dotenv (load_dotenv()) + plain class, KHÔNG dùng pydantic-settings:

  # .env
  OPENAI_API_KEY=sk-...
  DB_HOST=localhost
  DB_USER=tarot
  DB_PASS=tarot123
  DB_NAME=tarot_db

  # config.py
  import os
  from dotenv import load_dotenv
  load_dotenv()

  class Config:
      OPENAI_API_KEY: str = os.getenv("OPENAI_API_KEY", "").strip()
      DB_HOST: str        = os.getenv("DB_HOST", "localhost")
      DB_USER: str        = os.getenv("DB_USER", "tarot")
      DB_PASS: str        = os.getenv("DB_PASS", "tarot123")
      DB_NAME: str        = os.getenv("DB_NAME", "tarot_db")

  config = Config()

Lưu ý: python-dotenv tự strip leading/trailing space trong value .env.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
6. DATABASE.PY
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

def get_conn():
    return pymysql.connect(host, user, password, database, charset="utf8mb4",
                           cursorclass=pymysql.cursors.DictCursor)

def draw_cards(n: int) -> list:
    # SELECT id, name, name_vn, arcana_type_vn, suit_vn, image_url, element_vn,
    #        astrology_vn, description_vn, upright_*_vn, reversed_*_vn,
    #        yes_no_answer_vn, time_*_vn
    # FROM tarot_cards ORDER BY RAND() LIMIT n
    # Với mỗi lá: query tarot_keywords lấy keyword_vn
    #   card["upright_keywords"]  = [keyword_vn where type='upright']
    #   card["reversed_keywords"] = [keyword_vn where type='reversed']
    # KHÔNG gán is_reversed và position ở đây — gán trong main.py

def get_all_cards() -> list:
    # SELECT * FROM tarot_cards ORDER BY id
    # Với mỗi lá: query tarot_keywords lấy cả keyword (EN) và keyword_vn
    #   card["upright_keywords"]    = [keyword    where type='upright']
    #   card["upright_keywords_vn"] = [keyword_vn where type='upright']
    #   card["reversed_keywords"]   = [keyword    where type='reversed']
    #   card["reversed_keywords_vn"]= [keyword_vn where type='reversed']

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
7. MAIN.PY — ROUTES
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

POSITIONS = {
    1: ["Thông điệp"],
    3: ["Quá khứ", "Hiện tại", "Tương lai"],
    5: ["Trung tâm", "Bên trái", "Bên phải", "Phía trên", "Phía dưới"],
}

GET  /        → render index.html
GET  /cards   → get_all_cards() → render cards.html (truyền cards_json)
POST /reading → Form(question, theme, spread)
               → draw_cards(spread) → gán position + is_reversed (random)
               → render reading.html (truyền question, theme, cards, cards_json)
POST /api/reading → JSON body {question, theme, cards[]}
               → await get_reading() → JSONResponse({"result": "..."})

Dùng Form() trực tiếp, KHÔNG dùng Pydantic model cho routes.
Validate đơn giản: len(question) >= 5, spread in (1,3,5), theme in THEME_LABEL.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
8. AI.PY — OPENAI INTEGRATION
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

SYSTEM_PROMPT:
  Bạn là chuyên gia đọc bài Tarot 20 năm kinh nghiệm, thấu hiểu tâm lý học
  Jungian và triết học phương Đông. Tiếng Việt, giọng sâu sắc, ấm áp.

  Quy tắc:
  - KHÔNG nói "AI không thể dự đoán tương lai" hay lời từ chối nào
  - KHÔNG liệt kê hay miêu tả lại từng lá bài riêng lẻ (người dùng đã xem rồi)
  - Dựa vào tổng thể, đưa thông điệp kết nối, có chiều sâu, trả lời thẳng câu hỏi
  - Viết như dòng chảy cảm xúc liền mạch, không chia đoạn theo từng lá
  - Kết thúc bằng "✦ Thông điệp cốt lõi ✦" gồm 2-3 câu súc tích
  - Văn xuôi (không bullet list), 250–350 từ

def _build_prompt(question, theme, cards):
    # Với mỗi lá: format 1 dòng gọn:
    # "{name_vn} ({'Ngược' if rev else 'Xuôi'}, {position}): {meaning} [{kw1, kw2, kw3}]"
    # Ghép tất cả bằng " | "
    # Prompt: "Câu hỏi: ...\nChủ đề: ...\nNgữ cảnh bài: ...\n
    #          Viết thông điệp tổng thể, liền mạch...
    #          TUYỆT ĐỐI không phân tích hay nhắc tên từng lá theo thứ tự."

def _fallback(question, theme, cards):
    # Nếu không có API key hoặc lỗi → ghép meaning của các lá thành đoạn văn đơn giản
    # Kết thúc bằng "✦ Thông điệp cốt lõi ✦" cố định

async def get_reading(question, theme, cards) -> str:
    if not config.OPENAI_API_KEY:
        return _fallback(...)
    try:
        client = AsyncOpenAI(api_key=config.OPENAI_API_KEY)
        resp = await client.chat.completions.create(
            model="gpt-4o", max_tokens=900, temperature=0.85,
            messages=[{"role":"system","content":SYSTEM_PROMPT},
                      {"role":"user","content":_build_prompt(...)}]
        )
        return resp.choices[0].message.content
    except Exception:
        return _fallback(...)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
9. BASE.HTML — LAYOUT CHUNG
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Navbar (height 58px, glassmorphism):
  - Logo trái: icon moon (Font Awesome, rotate -30deg, glow tím) +
    chữ "Anhs" (trắng) + "Tarot" (tím #a855f7), font Cinzel, 18px
  - Nav links phải: "Xem bói" (href=/) + "Bộ bài" (href=/cards)
    Style .nav-link: Cinzel 13px, gap 6px icon+text, hover bg tím nhạt

Footer: "AnhsTarot · Bộ bài 78 lá · Powered by OpenAI"

Star background: JS tạo 180 div nhỏ (position:fixed), CSS @keyframes twinkle,
  random size (0.5–2.5px), random position/delay/opacity — KHÔNG dùng CSS pseudo-elements.

Tailwind config (extend):
  colors: deep=#0d0d1a, panel=#1a1a2e, purple=#7c3aed, purplelt=#a855f7,
          gold=#f59e0b, goldlt=#fbbf24
  fontFamily: cinzel, lato

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
10. INDEX.HTML — FORM NHẬP LIỆU
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
max-w-2xl, py-12, form POST /reading:

  ✦ Hero: icon 🔮 + h1 "Xem Bói Tarot" + tagline "Đặt câu hỏi — vũ trụ sẽ lên tiếng"
  ✦ Textarea câu hỏi (min 5 ký tự, max 500)
  ✦ 4 radio chủ đề dạng card grid 2×2:
      Tình yêu (fa-heart) | Sự nghiệp (fa-briefcase)
      Tài chính (fa-coins) | Tổng quát (fa-star) — default checked
  ✦ 3 radio kiểu trải bài dạng list item:
      1 lá (🃏), 3 lá (🃏🃏🃏) — default, 5 lá (✦)
  ✦ Nút submit gradient tím, hover scale
  ✦ JS: highlight radio được chọn (border + bg tím nhạt)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
11. READING.HTML — FAN + BỐC BÀI + KẾT QUẢ
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Đây là phần quan trọng nhất — UX bốc bài kiểu taroria.app.

[A] PHẦN TRÊN (compact, pt-3 pb-0):
  - Hiển thị câu hỏi + chủ đề + số lá (text nhỏ)
  - Dòng hướng dẫn: "Rê chuột vào bài để mở — nhấn để chọn (N lá còn lại)"
  - N slot placeholder (dashed border tím, 110×178px) với tên vị trí (font Cinzel vàng)
  - Nút CTA "Nhận thông điệp từ vũ trụ" (ẩn cho đến khi bốc đủ)
  - Loading spinner + "Đang kết nối vũ trụ..."
  - Result box: AI text (typewriter) + accordion chi tiết từng lá + nút "Rút bài mới"

[B] FAN 78 LÁ — 3 HÀNG CUNG TRÒN (CSS + JS):
  Container: position:relative; height:500px; width:100%; overflow:hidden
  (overflow:hidden cắt lá ở rìa tạo hiệu ứng taroria)

  Toán học polar coordinate:
    const H  = 500;
    const cx = W / 2;
    const cy = H + 70;   // tâm cung nằm 70px dưới đáy container

    3 rows (26 lá mỗi hàng):
      row 0 (front): r=340, tStart=15°, tStep=6°, zBase=200
      row 1 (mid):   r=420, tStart=15°, tStep=6°, zBase=100
      row 2 (back):  r=500, tStart=15°, tStep=6°, zBase=0

    Mỗi lá j trong hàng:
      θd  = tStart + j * tStep      // 15° → 165° (đối xứng quanh 90°)
      θr  = θd * π / 180
      x   = cx + r * cos(θr) - CW/2
      y   = cy - r * sin(θr) - CH/2
      rot = 90 - θd                 // lá dựng đứng theo hướng cung

  Card size trong fan: CW=58px, CH=95px
  Card visual: gradient #2d1b69→#1a1a2e, border tím, icon ⭐ gold, border-radius 8px

  Hover (GPU-accelerated, KHÔNG thay đổi left/top):
    const LIFT = 26;
    hdx = LIFT * cos(θr)    // hướng radial outward
    hdy = -LIFT * sin(θr)
    wrapper.style.transform = `translateX(${hdx}px) translateY(${hdy}px)`
    inner.style.filter = 'drop-shadow(0 0 14px rgba(168,85,247,0.95))'

  Click bốc bài:
    1. Wrapper ẩn (visibility:hidden)
    2. Tạo flying clone (position:fixed) tại visual center của lá
    3. Animate clone → slot placeholder (transition 0.55s cubic-bezier)
    4. Sau 570ms: xóa clone, thay placeholder bằng card-flip 110×178px
    5. setTimeout 200ms → thêm class 'flipped' → lá lật ra mặt trước
    6. pickedCount++ → cập nhật "còn lại"
    7. Khi đủ SPREAD lá: ẩn deck (fade opacity 0.5s), hiện nút CTA

  buildCardHTML(card):
    card-flip 3D (CSS preserve-3d), card-back: icon ⭐, card-front: ảnh lá
    Lá ngược: img style="transform:rotate(180deg)"
    Badge xuôi (xanh) / ngược (đỏ) ở góc dưới ảnh
    Tên lá (tiếng Việt) hiện bên dưới

[C] KẾT QUẢ AI:
  - getReading(): AJAX POST /api/reading → {question, theme, cards: CARDS}
  - Typewriter effect: 15ms/ký tự
  - Accordion chi tiết từng lá (Jinja2 {% for card in cards %}):
      ý nghĩa + keywords (tags tím nhỏ)
  - Nút "Rút bài mới" → href="/"

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
12. CARDS.HTML — BROWSER 78 LÁ
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Nhận cards_json từ server (get_all_cards()), render hoàn toàn bằng JS.

Layout:
  - Tiêu đề: "✦ Bộ Bài Tarot ✦" (Cinzel, vàng)
  - Filter bar (glassmorphism): search input + select Arcana + select Suit + nút Reset + đếm kết quả
  - Grid: grid-template-columns: repeat(auto-fill, minmax(130px, 1fr)), gap 3
  - Pagination: 24 lá/trang, ellipsis kiểu GitHub (‹ 1 … 4 5 6 … 10 ›)
  - Language switcher: button fixed góc trên phải (top:52px, right:14px)
    "🌐 Tiếng Việt" ↔ "🌐 English"

Mỗi card trong grid:
  - Ảnh (aspect-ratio 2/3), hover scale-105
  - Badge: Major Arcana (vàng) hoặc suit (xanh)
  - Tên lá + số id

Modal khi click:
  - Overlay blur + box max-w-2xl, max-h-92vh scroll
  - Ảnh w-28 sm:w-36 + chips (arcana, suit, element, astrology, yes/no)
  - Mô tả lá
  - 3 tabs: ↑ Xuôi / ↓ Ngược / ⏳ Thời gian
    Mỗi tab: general + love + career + finances + keywords tags
  - ESC key đóng modal

Language helper:
  let lang = 'vi'
  function f(c, k) { return lang==='vi' ? (c[k+'_vn'] || c[k] || '') : (c[k] || '') }
  function kwArr(c, type) { key = type+'_keywords'+(lang==='vi'?'_vn':''); return c[key]||[] }
  openId: track lá đang mở để re-render modal khi đổi ngôn ngữ

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
13. STYLE.CSS — CUSTOM STYLES
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
@keyframes twinkle   — opacity + scale nhấp nháy
@keyframes spin-slow — spinner xoay
@keyframes fadeInUp  — result box xuất hiện

.glass-panel    — background rgba(26,26,46,0.75), backdrop-filter blur(14px), border tím nhạt
.card-flip      — width:130px, height:210px, perspective:1000px
.card-inner     — transform-style:preserve-3d, transition 0.75s
.card-flip.flipped .card-inner — rotateY(180deg)
.card-front/.card-back — backface-visibility:hidden, border-radius:12px, border tím
.card-back      — gradient tím tối, center content
.card-back-pattern — repeating-linear-gradient tạo pattern hình thoi mờ
.card-front     — rotateY(180deg) (mặt trước ngược chiều)
.card-front img — object-fit:cover
.card-info-overlay — gradient transparent→tối, padding nhỏ
.badge/.badge-up/.badge-rev — pill tags xuôi (xanh) / ngược (đỏ)
.spinner        — border 3px, border-top-color tím, animation spin-slow
#result-box     — animation fadeInUp
#result-text    — font-size 0.95rem, line-height 1.85
.nav-link       — Cinzel 13px, flex items-center gap 6px, hover tím nhạt
@media (max-width:640px) .card-flip — 110×178px

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
14. VISUAL DESIGN — COLOR PALETTE
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  #0d0d1a  — nền toàn trang (deep)
  #1a1a2e  — nền panel (panel)
  #7c3aed  — accent tím chính (purple)
  #a855f7  — tím nhạt hover (purplelt)
  #f59e0b  — vàng gold
  #fbbf24  — vàng sáng goldlt
  #e2e8f0  — text chính
  #9ca3af  — text muted
  #10b981 / #34d399 — badge xuôi (xanh)
  #ef4444 / #f87171 — badge ngược (đỏ)

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
15. ẢNH LÁ BÀI
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Serve local từ /static/deck/ (00_Fool.jpg … 77_King_of_Swords.jpg).
imgSrc(card) = '/static/deck/' + card.image_url.replace('/images/deck/', '')
Fallback: onerror="this.src='https://www.dcode.tw' + card.image_url"

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
16. YÊU CẦU OUTPUT
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Viết đầy đủ, chạy được ngay, theo thứ tự:
1. requirements.txt
2. .env (mẫu)
3. config.py
4. database.py
5. ai.py
6. main.py
7. templates/base.html
8. templates/index.html
9. templates/reading.html
10. templates/cards.html
11. static/style.css

Lệnh chạy:
  pip install -r requirements.txt
  uvicorn main:app --host 0.0.0.0 --port 8000 --reload

Yêu cầu code:
- Không dùng pydantic-settings (chỉ python-dotenv + plain class)
- Không dùng SQLAlchemy (pymysql thuần, DictCursor)
- Không dùng slowapi/rate-limit
- Async/await cho OpenAI call (AsyncOpenAI), DB query dùng sync pymysql
- Không dùng React/Vue — Jinja2 + Vanilla JS
- Mobile-first responsive với Tailwind CDN
- Không comment thừa
