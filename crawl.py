#!/usr/bin/env python3
"""
Tarot Crawler — dcode.tw/language/en/tarot/detail/{0-77}
Crawl + parse + dịch tiếng Việt + insert MySQL

Usage:
    export ANTHROPIC_API_KEY=sk-ant-...
    python3 crawl.py              # crawl tất cả, bỏ qua card đã có
    python3 crawl.py --from 10    # bắt đầu từ card ID 10
    python3 crawl.py --only 0     # chỉ crawl card ID 0
"""

import os, re, sys, time, argparse
import requests
import pymysql
from bs4 import BeautifulSoup
from deep_translator import GoogleTranslator

# ── Cấu hình ────────────────────────────────────────────────────────────────
DB = dict(host='localhost', user='tarot', password='tarot123',
          database='tarot_db', charset='utf8mb4',
          cursorclass=pymysql.cursors.DictCursor)

BASE_URL = 'https://dcode.tw/language/en/tarot/detail/{}'
HEADERS  = {'User-Agent': 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36'}
DELAY    = 1.5   # giây giữa mỗi request

# ── Phân loại lá bài ────────────────────────────────────────────────────────
_SUITS   = ['Wands', 'Pentacles', 'Cups', 'Swords']
_NUMBERS = ['Ace','2','3','4','5','6','7','8','9','10','Page','Knight','Queen','King']
_NUM_VN  = {
    'Ace':'Át','2':'2','3':'3','4':'4','5':'5','6':'6','7':'7',
    '8':'8','9':'9','10':'10','Page':'Tùy Tùng',
    'Knight':'Hiệp Sĩ','Queen':'Nữ Hoàng','King':'Vua',
}
_SUIT_VN   = {'Wands':'Gậy','Pentacles':'Tiền','Cups':'Cốc','Swords':'Kiếm'}
_ARCANA_VN = {'Major':'Ẩn Chính','Minor':'Ẩn Phụ'}
_YN_VN     = {'Yes':'Có','No':'Không','Maybe':'Có thể'}

def card_meta(cid):
    if cid <= 21:
        return 'Major', None, str(cid)
    off  = cid - 22
    suit = _SUITS[off // 14]
    num  = _NUMBERS[off % 14]
    return 'Minor', suit, num

# ── Parser HTML ──────────────────────────────────────────────────────────────
def parse(html, cid):
    soup = BeautifulSoup(html, 'html.parser')
    for t in soup(['script','style','ins','nav','header','footer']): t.decompose()

    d = {}

    # Tên lá bài
    h1 = soup.find('h1')
    raw_name = h1.get_text(' ', strip=True) if h1 else f'Card {cid}'
    d['name'] = re.sub(r'\s*-\s*Tarot Card Readings.*', '', raw_name).strip()

    # Hình ảnh
    img = soup.find('img', src=re.compile(r'/images/deck/'))
    d['image_url'] = img['src'] if img else ''

    # Arcana / suit / number
    d['arcana_type'], d['suit'], d['card_number'] = card_meta(cid)

    # Từ khóa — mỗi nhóm h2 + div.d-flex ngay sau
    d['upright_keywords']  = []
    d['reversed_keywords'] = []
    for h2 in soup.find_all('h2'):
        label = h2.get_text(strip=True)
        wrapper = h2.find_next_sibling('div')
        if not wrapper:
            continue
        keywords = [b.get_text(strip=True) for b in wrapper.find_all(class_=re.compile(r'badge|btn'))
                    if b.get_text(strip=True)]
        if 'Upright Keyword' in label:
            d['upright_keywords'] = keywords
        elif 'Reversed Keyword' in label:
            d['reversed_keywords'] = keywords

    # Astrology & Element — từ text thuần
    txt = soup.get_text('\n')
    def after_label(label):
        m = re.search(rf'{re.escape(label)}\s*\n\s*(.+)', txt)
        return m.group(1).strip() if m else ''

    d['astrology'] = after_label('Astrology')
    d['element']   = after_label('Element')

    # Helper 1: h2 → lấy text div đầu tiên sau heading (không lấy nested cards)
    def h2_section(pattern):
        for h2 in soup.find_all('h2'):
            if re.search(pattern, h2.get_text(strip=True)):
                for s in h2.next_siblings:
                    if getattr(s, 'name', None) == 'h2':
                        break
                    if getattr(s, 'name', None) == 'div':
                        t = s.get_text(' ', strip=True)
                        if t:
                            return t
        return ''

    # Helper 2: h3 nằm trong card-header → lấy text từ card-body cùng card
    def h3_card(pattern):
        for h3 in soup.find_all('h3'):
            if re.search(pattern, h3.get_text(strip=True)):
                card_header = h3.parent
                card = card_header.parent if card_header else None
                if card:
                    body = card.find(class_='card-body')
                    if body:
                        return body.get_text(' ', strip=True)
        return ''

    d['description']        = h2_section(r'- Meaning$')
    d['upright_general']    = h2_section(r'- Upright Meaning')
    d['upright_love']       = h3_card(r'Upright Love')
    d['upright_career']     = h3_card(r'Upright Career')
    d['upright_finances']   = h3_card(r'Upright Finances')
    d['reversed_general']   = h2_section(r'- Reversed Meaning')
    d['reversed_love']      = h3_card(r'Reversed Love')
    d['reversed_career']    = h3_card(r'Reversed Career')
    d['reversed_finances']  = h3_card(r'Reversed Finances')

    # Yes / No
    yn = h2_section(r'- Yes/No')
    d['yes_no_explanation'] = yn
    low = yn.lower()
    if any(w in low for w in ['affirmative', 'answer is yes']):
        d['yes_no_answer'] = 'Yes'
    elif any(w in low for w in ['negative', 'answer is no', 'unlikely', 'not likely']):
        d['yes_no_answer'] = 'No'
    else:
        d['yes_no_answer'] = 'Maybe'

    # Thời gian — h3 "Past/Present/Future" cũng dùng card structure
    d['time_past']    = h3_card(r'^Past$')
    d['time_present'] = h3_card(r'^Present$')
    d['time_future']  = h3_card(r'^Future$')

    # FAQ
    faqs = []
    for h3 in soup.find_all('h3'):
        q = h3.get_text(strip=True)
        if re.match(r'What does|Is |How |Can ', q):
            parts = []
            for s in h3.next_siblings:
                if getattr(s, 'name', None) in ('h2','h3'):
                    break
                if hasattr(s, 'get_text'):
                    t = s.get_text(' ', strip=True)
                    if t:
                        parts.append(t)
            ans = ' '.join(parts).strip()
            if len(ans) > 20:
                faqs.append({'question': q, 'answer': ans})
    d['faqs'] = faqs

    return d

# ── Dịch tiếng Việt qua Google Translate (free, không cần API key) ──────────
_GT = GoogleTranslator(source='en', target='vi')

def gt(text, delay=0.25):
    """Dịch 1 đoạn text, trả về nguyên bản nếu lỗi."""
    if not text or not text.strip():
        return text or ''
    try:
        result = _GT.translate(text[:4999])
        time.sleep(delay)
        return result or text
    except Exception:
        time.sleep(1.5)
        try:
            return GoogleTranslator(source='en', target='vi').translate(text[:4999]) or text
        except Exception:
            return text

def translate(d):
    t = {}

    # Các trường text dài — dịch từng trường
    for field in ['name', 'astrology', 'element', 'description',
                  'upright_general', 'upright_love', 'upright_career', 'upright_finances',
                  'reversed_general', 'reversed_love', 'reversed_career', 'reversed_finances',
                  'yes_no_explanation', 'time_past', 'time_present', 'time_future']:
        t[field] = gt(d.get(field, ''))

    # Từ khóa — ngắn, delay nhỏ hơn
    t['upright_keywords']  = [gt(kw, 0.15) for kw in d.get('upright_keywords', [])]
    t['reversed_keywords'] = [gt(kw, 0.15) for kw in d.get('reversed_keywords', [])]

    # FAQ
    faqs_vn = []
    for faq in d.get('faqs', []):
        faqs_vn.append({
            'question_vn': gt(faq.get('question', ''), 0.15),
            'answer_vn':   gt(faq.get('answer',   ''), 0.25),
        })
    t['faqs'] = faqs_vn

    return t

# ── Insert MySQL ─────────────────────────────────────────────────────────────
CARD_SQL = """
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
    %(id)s, %(name)s, %(name_vn)s,
    %(arcana_type)s, %(arcana_type_vn)s,
    %(suit)s, %(suit_vn)s,
    %(card_number)s, %(card_number_vn)s,
    %(astrology)s, %(astrology_vn)s,
    %(element)s, %(element_vn)s,
    %(image_url)s,
    %(description)s, %(description_vn)s,
    %(upright_general)s, %(upright_general_vn)s,
    %(upright_love)s, %(upright_love_vn)s,
    %(upright_career)s, %(upright_career_vn)s,
    %(upright_finances)s, %(upright_finances_vn)s,
    %(reversed_general)s, %(reversed_general_vn)s,
    %(reversed_love)s, %(reversed_love_vn)s,
    %(reversed_career)s, %(reversed_career_vn)s,
    %(reversed_finances)s, %(reversed_finances_vn)s,
    %(yes_no_answer)s, %(yes_no_answer_vn)s,
    %(yes_no_explanation)s, %(yes_no_explanation_vn)s,
    %(time_past)s, %(time_past_vn)s,
    %(time_present)s, %(time_present_vn)s,
    %(time_future)s, %(time_future_vn)s,
    %(source_url)s
)
ON DUPLICATE KEY UPDATE
    name_vn=VALUES(name_vn), updated_at=CURRENT_TIMESTAMP
"""

def insert(conn, cid, d, t):
    row = {
        'id': cid,
        'name': d.get('name',''),          'name_vn': t.get('name',''),
        'arcana_type': d.get('arcana_type'), 'arcana_type_vn': _ARCANA_VN.get(d.get('arcana_type'),''),
        'suit': d.get('suit'),              'suit_vn': _SUIT_VN.get(d.get('suit')) if d.get('suit') else None,
        'card_number': d.get('card_number'),'card_number_vn': _NUM_VN.get(d.get('card_number',''),''),
        'astrology': d.get('astrology',''), 'astrology_vn': t.get('astrology',''),
        'element': d.get('element',''),     'element_vn': t.get('element',''),
        'image_url': d.get('image_url',''),
        'description': d.get('description',''),         'description_vn': t.get('description',''),
        'upright_general': d.get('upright_general',''), 'upright_general_vn': t.get('upright_general',''),
        'upright_love': d.get('upright_love',''),       'upright_love_vn': t.get('upright_love',''),
        'upright_career': d.get('upright_career',''),   'upright_career_vn': t.get('upright_career',''),
        'upright_finances': d.get('upright_finances',''),'upright_finances_vn': t.get('upright_finances',''),
        'reversed_general': d.get('reversed_general',''),'reversed_general_vn': t.get('reversed_general',''),
        'reversed_love': d.get('reversed_love',''),     'reversed_love_vn': t.get('reversed_love',''),
        'reversed_career': d.get('reversed_career',''), 'reversed_career_vn': t.get('reversed_career',''),
        'reversed_finances': d.get('reversed_finances',''),'reversed_finances_vn': t.get('reversed_finances',''),
        'yes_no_answer': d.get('yes_no_answer'),        'yes_no_answer_vn': _YN_VN.get(d.get('yes_no_answer'),''),
        'yes_no_explanation': d.get('yes_no_explanation',''),'yes_no_explanation_vn': t.get('yes_no_explanation',''),
        'time_past': d.get('time_past',''),    'time_past_vn': t.get('time_past',''),
        'time_present': d.get('time_present',''),'time_present_vn': t.get('time_present',''),
        'time_future': d.get('time_future',''), 'time_future_vn': t.get('time_future',''),
        'source_url': BASE_URL.format(cid),
    }

    with conn.cursor() as cur:
        cur.execute(CARD_SQL, row)

        cur.execute('DELETE FROM tarot_keywords WHERE card_id=%s', (cid,))
        for i, kw in enumerate(d.get('upright_keywords',[])):
            kw_vn = (t.get('upright_keywords') or ['']*(i+1))[i] if i < len(t.get('upright_keywords',[])) else ''
            cur.execute('INSERT INTO tarot_keywords (card_id,type,keyword,keyword_vn,sort_order) VALUES (%s,"upright",%s,%s,%s)',
                        (cid, kw, kw_vn, i+1))
        for i, kw in enumerate(d.get('reversed_keywords',[])):
            kw_vn = (t.get('reversed_keywords') or ['']*(i+1))[i] if i < len(t.get('reversed_keywords',[])) else ''
            cur.execute('INSERT INTO tarot_keywords (card_id,type,keyword,keyword_vn,sort_order) VALUES (%s,"reversed",%s,%s,%s)',
                        (cid, kw, kw_vn, i+1))

        cur.execute('DELETE FROM tarot_faqs WHERE card_id=%s', (cid,))
        faqs_t = t.get('faqs', [])
        for i, faq in enumerate(d.get('faqs',[])):
            faq_t = faqs_t[i] if i < len(faqs_t) else {}
            cur.execute('INSERT INTO tarot_faqs (card_id,question,question_vn,answer,answer_vn,sort_order) VALUES (%s,%s,%s,%s,%s,%s)',
                        (cid, faq.get('question',''), faq_t.get('question_vn', faq_t.get('question','')),
                         faq.get('answer',''), faq_t.get('answer_vn', faq_t.get('answer','')), i+1))

    conn.commit()

# ── Main ─────────────────────────────────────────────────────────────────────
def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--from', dest='start', type=int, default=0,  help='Bắt đầu từ card ID')
    ap.add_argument('--only', dest='only',  type=int, default=-1, help='Chỉ crawl 1 card ID')
    ap.add_argument('--skip-existing', action='store_true', default=True, help='Bỏ qua card đã có trong DB')
    args = ap.parse_args()

    conn = pymysql.connect(**DB)

    # Lấy danh sách card đã có
    with conn.cursor() as cur:
        cur.execute('SELECT id FROM tarot_cards')
        existing = {r['id'] for r in cur.fetchall()}

    ids = [args.only] if args.only >= 0 else range(args.start, 78)
    todo = [i for i in ids if not (args.skip_existing and i in existing)]

    print(f'Sẽ crawl {len(todo)} card(s). Đã có: {len(existing)}/78')

    for idx, cid in enumerate(todo, 1):
        try:
            print(f'[{idx:02d}/{len(todo)}] ID={cid:02d}', end='  ', flush=True)

            resp = requests.get(BASE_URL.format(cid), headers=HEADERS, timeout=20)
            resp.raise_for_status()

            d = parse(resp.text, cid)
            print(f'"{d["name"]}"', end='  ', flush=True)

            t = translate(d)
            print(f'→ "{t.get("name","?")}"', end='  ', flush=True)

            insert(conn, cid, d, t)
            print('✓')

            if idx < len(todo):
                time.sleep(DELAY)

        except Exception as e:
            print(f'LỖI: {e}')
            time.sleep(3)

    conn.close()

    with pymysql.connect(**DB) as c2:
        with c2.cursor() as cur:
            cur.execute('SELECT COUNT(*) as n FROM tarot_cards')
            n = cur.fetchone()['n']
    print(f'\nHoàn tất! tarot_cards: {n}/78 dòng.')

if __name__ == '__main__':
    main()
