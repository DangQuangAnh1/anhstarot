// Bộ khung dùng chung của bản demo: header, menu thả xuống, menu điện thoại, chân trang, Chế độ nhẹ, toast, dữ liệu lá bài.
(function () {
  const body = document.body, PAGE = body.dataset.page || '';
  document.documentElement.classList.add('js');

  const ARROW = '<svg width="14" height="14" viewBox="0 0 14 14" fill="none" aria-hidden="true"><path d="M2 7h10M8 3l4 4-4 4" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/></svg>';
  const CHEV = '<svg viewBox="0 0 10 10" fill="none" aria-hidden="true"><path d="M1.5 3.5L5 7l3.5-3.5" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round"/></svg>';
  const EAST = [
    { t: 'Tử vi đẩu số', h: 'phuong-dong.html#tuvi', s: '12 cung' },
    { t: 'Bát tự', h: 'phuong-dong.html#batu', s: '4 trụ' },
    { t: 'Vận trình 10 năm', h: 'phuong-dong.html#vantrinh', s: 'Đại vận' },
    { t: 'Xem ngày cưới', h: 'phuong-dong.html#ngaycuoi', s: 'Trạch nhật' },
  ];

  // ---------- Dữ liệu và tiện ích ----------
  const ROMAN = ['0','I','II','III','IV','V','VI','VII','VIII','IX','X','XI','XII','XIII','XIV','XV','XVI','XVII','XVIII','XIX','XX','XXI'];
  const AT = window.AT = {
    DECK: '../../src/main/resources/static/deck/',
    roman: (id) => ROMAN[id] || '',
    label: (c) => (c.id < 22 ? ROMAN[c.id] + ' · Ẩn chính' : c.group),
    img: (c, thumb) => AT.DECK + (thumb ? 'thumb/' : '') + c.file,
    _cards: null,
    cards() { return AT._cards || (AT._cards = fetch('cards.json').then((r) => r.json())); },
    norm: (t) => String(t).normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/đ/g, 'd').toLowerCase(),
    THEMES: { general: 'Tổng quát', love: 'Tình yêu', career: 'Sự nghiệp', finances: 'Tài chính' },
    lite: () => localStorage.getItem('at-lite') === '1',
    history: () => { try { return JSON.parse(localStorage.getItem('at-history') || '[]'); } catch (e) { return []; } },
    saveHistory: (item) => { const h = AT.history(); h.unshift(item); localStorage.setItem('at-history', JSON.stringify(h.slice(0, 50))); },
    clearHistory: () => localStorage.removeItem('at-history'),
    toast(msg) { const t = document.querySelector('.toast'); t.textContent = msg; t.classList.add('on'); clearTimeout(AT._tt); AT._tt = setTimeout(() => t.classList.remove('on'), 2600); },
    ARROW,
  };
  if (AT.lite()) document.documentElement.classList.add('lite');

  // ---------- Header ----------
  const link = (h, t, k, cls = 'nav-link') => `<a class="${cls}${PAGE === k ? ' on' : ''}" href="${h}"${PAGE === k ? ' aria-current="page"' : ''}>${t}</a>`;
  const header = document.createElement('header');
  header.className = 'site-nav'; header.setAttribute('data-in', '');
  header.innerHTML = `
    <a class="logo" href="index.html" aria-label="AnhsTarot, về trang chủ">AnhsTarot<sup aria-hidden="true">✦</sup></a>
    <nav aria-label="Điều hướng chính"><ul class="nav-pill glass" style="margin:0;padding:4px;list-style:none">
      <li>${link('tarot.html', 'Bói Tarot', 'tarot')}</li>
      <li><button class="nav-link${PAGE === 'dong' ? ' on' : ''}" type="button" aria-expanded="false" aria-controls="drop-east" id="east-btn">Phương Đông ${CHEV}</button>
        <div class="drop glass" id="drop-east" role="menu">${EAST.map((e) => `<a role="menuitem" href="${e.h}">${e.t}<small>${e.s}</small></a>`).join('')}</div></li>
      <li>${link('cards.html', 'Bộ bài 78 lá', 'cards')}</li>
      <li>${link('lich-su.html', 'Lịch sử', 'history')}</li>
    </ul></nav>
    <div class="nav-actions">
      <button class="lite-btn glass" type="button" id="lite-btn" aria-pressed="${!AT.lite()}" title="Tắt cảnh 3D để trang nhẹ hơn"><span>3D</span><i></i></button>
      <a class="btn btn-sm" href="login.html" style="${PAGE === 'login' ? 'opacity:.6' : ''}">Đăng nhập</a>
      <button class="burger glass" type="button" id="burger" aria-label="Mở menu" aria-expanded="false" aria-controls="m-menu"><span></span></button>
    </div>`;
  body.prepend(header);

  const mm = document.createElement('div');
  mm.className = 'm-menu'; mm.id = 'm-menu';
  mm.innerHTML = `
    <a href="tarot.html">Bói Tarot</a>
    <div class="m-h">Phương Đông</div>
    ${EAST.map((e) => `<a class="sub" href="${e.h}">${e.t}</a>`).join('')}
    <div class="m-h">Khám phá</div>
    <a href="cards.html">Bộ bài 78 lá</a>
    <a href="lich-su.html">Lịch sử của tôi</a>
    <div class="m-row"><a class="btn" href="login.html">Đăng nhập</a><button class="btn-ghost" type="button" id="lite-m">Chế độ nhẹ: ${AT.lite() ? 'Bật' : 'Tắt'}</button></div>`;
  header.after(mm);

  // ---------- Footer ----------
  const foot = document.createElement('footer');
  foot.className = 'site-foot';
  foot.innerHTML = `<div class="wrap">
    <div class="foot-grid">
      <div class="foot-brand"><a class="logo" href="index.html">AnhsTarot<sup>✦</sup></a><p>Bói Tarot và mệnh lý phương Đông bằng tiếng Việt. Nội dung mang tính tham khảo và giải trí.</p></div>
      <div><h4>Tarot</h4><a href="tarot.html">Bói Tarot</a><a href="cards.html">Bộ bài 78 lá</a><a href="cards.html#an-chinh">22 lá Ẩn chính</a></div>
      <div><h4>Phương Đông</h4>${EAST.map((e) => `<a href="${e.h}">${e.t}</a>`).join('')}</div>
      <div><h4>Thông tin</h4><a href="info.html#gioi-thieu">Giới thiệu</a><a href="info.html#huong-dan">Hướng dẫn</a><a href="info.html#gop-y">Góp ý</a><a href="info.html#lien-he">Liên hệ</a><a href="info.html#dieu-khoan">Điều khoản</a><a href="info.html#bao-mat">Bảo mật</a></div>
    </div>
    <div class="foot-bar"><span>© 2026 AnhsTarot · Bản demo thiết kế</span><span>Tranh bài Rider–Waite (1909), Pamela Colman Smith, nguồn Wikimedia Commons.</span></div>
  </div>`;
  body.append(foot);
  const toast = document.createElement('div'); toast.className = 'toast'; toast.setAttribute('role', 'status'); body.append(toast);
  const grain = document.createElement('div'); grain.className = 'grain'; grain.setAttribute('aria-hidden', 'true'); body.append(grain);

  // ---------- Hành vi ----------
  const eastBtn = document.getElementById('east-btn'), drop = document.getElementById('drop-east');
  const setDrop = (o) => { drop.classList.toggle('open', o); eastBtn.setAttribute('aria-expanded', o); };
  eastBtn.addEventListener('click', (e) => { e.stopPropagation(); setDrop(!drop.classList.contains('open')); });
  const li = eastBtn.parentElement; let ht;
  li.addEventListener('mouseenter', () => { clearTimeout(ht); setDrop(true); });
  li.addEventListener('mouseleave', () => { ht = setTimeout(() => setDrop(false), 140); });
  document.addEventListener('click', () => setDrop(false));
  document.addEventListener('keydown', (e) => { if (e.key === 'Escape') { setDrop(false); setMenu(false); } });

  const burger = document.getElementById('burger');
  const setMenu = (o) => { body.classList.toggle('menu-open', o); burger.setAttribute('aria-expanded', o); burger.setAttribute('aria-label', o ? 'Đóng menu' : 'Mở menu'); };
  burger.addEventListener('click', () => setMenu(!body.classList.contains('menu-open')));
  mm.addEventListener('click', (e) => { if (e.target.closest('a')) setMenu(false); });
  addEventListener('resize', () => { if (innerWidth > 960) setMenu(false); });

  function toggleLite() {
    const on = !AT.lite(); localStorage.setItem('at-lite', on ? '1' : '0');
    document.documentElement.classList.toggle('lite', on);
    document.getElementById('lite-btn').setAttribute('aria-pressed', !on);
    document.getElementById('lite-m').textContent = 'Chế độ nhẹ: ' + (on ? 'Bật' : 'Tắt');
    AT.toast(on ? 'Chế độ nhẹ bật: tắt cảnh 3D' : 'Đã bật lại cảnh 3D');
    dispatchEvent(new CustomEvent('at-lite', { detail: on }));
  }
  document.getElementById('lite-btn').addEventListener('click', toggleLite);
  document.getElementById('lite-m').addEventListener('click', toggleLite);

  const onScroll = () => header.classList.toggle('solid', scrollY > 24);
  addEventListener('scroll', onScroll, { passive: true }); onScroll();

  // Vào trang: nav trượt xuống, các phần tử data-in lần lượt hiện lên (mờ rồi nét dần)
  const reduce = matchMedia('(prefers-reduced-motion: reduce)').matches;
  addEventListener('DOMContentLoaded', () => {
    document.querySelectorAll('[data-in]').forEach((el, i) => {
      if (reduce) { el.style.opacity = 1; return; }
      const nav = el.classList.contains('site-nav');
      el.animate([{ opacity: 0, transform: `translateY(${nav ? -16 : 24}px)`, filter: 'blur(10px)' }, { opacity: 1, transform: 'none', filter: 'blur(0)' }],
        { duration: 900, delay: 80 + i * 110, easing: 'cubic-bezier(.22,1,.36,1)', fill: 'forwards' });
    });
    setTimeout(() => document.querySelectorAll('[data-in]').forEach((el) => { if (getComputedStyle(el).opacity === '0') el.style.opacity = 1; }), 2800);
    // Hiện dần khi cuộn tới
    const rv = document.querySelectorAll('[data-reveal]');
    if (reduce || !('IntersectionObserver' in window)) rv.forEach((e) => e.classList.add('seen'));
    else { const io = new IntersectionObserver((es) => es.forEach((e) => { if (e.isIntersecting) { e.target.classList.add('seen'); io.unobserve(e.target); } }), { threshold: .12 }); rv.forEach((e) => io.observe(e)); }
  });
  const st = document.createElement('style');
  st.textContent = '[data-reveal]{opacity:0;transform:translateY(26px);transition:opacity .9s cubic-bezier(.22,1,.36,1),transform .9s cubic-bezier(.22,1,.36,1)}[data-reveal].seen{opacity:1;transform:none}';
  document.head.append(st);
})();
