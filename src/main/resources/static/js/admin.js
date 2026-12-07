// Thư viện dùng chung cho các trang quản trị: gọi API kèm CSRF, dựng DOM an toàn, thanh bên, hộp thoại.
(function () {
  const csrf = () => { const m = document.cookie.match(/(?:^|; )XSRF-TOKEN=([^;]*)/); return m ? decodeURIComponent(m[1]) : ''; };

  /** h('div', {class:'x', onclick:fn}, 'text', node): mọi chuỗi đi qua textContent nên không chèn được HTML. */
  function h(tag, attrs, ...kids) {
    const el = document.createElement(tag);
    for (const [k, v] of Object.entries(attrs || {})) {
      if (v == null || v === false) continue;
      if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
      else if (k === 'value') el.value = v;
      else el.setAttribute(k, v === true ? '' : v);
    }
    for (const kid of kids.flat()) if (kid != null && kid !== false) el.append(kid.nodeType ? kid : document.createTextNode(String(kid)));
    return el;
  }

  async function api(method, url, body) {
    const opt = { method, headers: { 'X-XSRF-TOKEN': csrf() } };
    if (body !== undefined) { opt.headers['Content-Type'] = 'application/json'; opt.body = JSON.stringify(body); }
    const r = await fetch(url, opt);
    if (r.status === 401) { location.href = '/admin/login'; throw new Error('Phiên đăng nhập đã hết hạn.'); }
    const text = await r.text(); let data = null; try { data = text ? JSON.parse(text) : null; } catch (e) { /* không phải JSON */ }
    if (!r.ok) throw new Error((data && (data.error || data.message)) || 'Có lỗi xảy ra (' + r.status + ').');
    return data;
  }

  function toast(msg, bad) {
    let t = document.querySelector('.toast'); if (!t) { t = h('div', { class: 'toast', role: 'status' }); document.body.append(t); }
    t.textContent = msg; t.style.background = bad ? '#f1b49e' : ''; t.style.zIndex = 120; t.classList.add('on'); clearTimeout(toast._t); toast._t = setTimeout(() => t.classList.remove('on'), 3200);
  }

  /** Hộp thoại xác nhận. Trả về 'ok', 'extra' hoặc 'cancel'. */
  function confirmBox({ title, text, ok = 'Đồng ý', danger = false, extra = null, cancel = 'Hủy' }) {
    return new Promise((resolve) => {
      const done = (v) => { bg.remove(); document.removeEventListener('keydown', esc); resolve(v); };
      const esc = (e) => { if (e.key === 'Escape') done('cancel'); };
      const bg = h('div', { class: 'modal-bg', onclick: (e) => { if (e.target === bg) done('cancel'); } },
        h('div', { class: 'modal', role: 'dialog', 'aria-modal': 'true', 'aria-label': title },
          h('h3', {}, title), h('p', {}, text),
          h('div', { class: 'btns' },
            h('button', { class: 'abtn', type: 'button', onclick: () => done('cancel') }, cancel),
            extra && h('button', { class: 'abtn', type: 'button', onclick: () => done('extra') }, extra),
            h('button', { class: 'abtn ' + (danger ? 'danger' : 'primary'), type: 'button', id: 'cf-ok', onclick: () => done('ok') }, ok))));
      document.body.append(bg); document.addEventListener('keydown', esc); bg.querySelector('#cf-ok').focus();
    });
  }

  /** Ô nhập nhiều dòng tự giãn theo nội dung, nên không có thanh cuộn lồng nhau. */
  function grow(el) { el.style.height = 'auto'; if (el.offsetParent !== null) el.style.height = Math.max(el.scrollHeight + 2, 84) + 'px'; }
  function ago(iso) {
    if (!iso) return ''; const s = (Date.now() - new Date(+iso || iso).getTime()) / 1000;
    if (s < 60) return 'vừa xong'; if (s < 3600) return Math.floor(s / 60) + ' phút trước'; if (s < 86400) return Math.floor(s / 3600) + ' giờ trước';
    if (s < 86400 * 7) return Math.floor(s / 86400) + ' ngày trước'; return new Date(+iso || iso).toLocaleDateString('vi-VN');
  }

  const ICON = {
    home: '<path d="M3 11l9-8 9 8v9a1 1 0 01-1 1h-5v-6H9v6H4a1 1 0 01-1-1z"/>',
    card: '<rect x="5" y="3" width="14" height="18" rx="2"/><path d="M9 8h6M9 12h6"/>',
    mail: '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3 7l9 6 9-6"/>',
    text: '<path d="M4 6h16M4 12h16M4 18h10"/>',
    out: '<path d="M14 4h5a1 1 0 011 1v14a1 1 0 01-1 1h-5M10 16l-4-4 4-4M6 12h10"/>',
    gear: '<circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.7 1.7 0 00.3 1.8l.1.1a2 2 0 11-2.8 2.8l-.1-.1a1.7 1.7 0 00-1.8-.3 1.7 1.7 0 00-1 1.5V21a2 2 0 11-4 0v-.1a1.7 1.7 0 00-1.1-1.5 1.7 1.7 0 00-1.8.3l-.1.1a2 2 0 11-2.8-2.8l.1-.1a1.7 1.7 0 00.3-1.8 1.7 1.7 0 00-1.5-1H3a2 2 0 110-4h.1a1.7 1.7 0 001.5-1.1 1.7 1.7 0 00-.3-1.8l-.1-.1a2 2 0 112.8-2.8l.1.1a1.7 1.7 0 001.8.3H9a1.7 1.7 0 001-1.5V3a2 2 0 114 0v.1a1.7 1.7 0 001 1.5 1.7 1.7 0 001.8-.3l.1-.1a2 2 0 112.8 2.8l-.1.1a1.7 1.7 0 00-.3 1.8V9a1.7 1.7 0 001.5 1H21a2 2 0 110 4h-.1a1.7 1.7 0 00-1.5 1z"/>',
    ext: '<path d="M14 4h6v6M20 4l-9 9M18 14v5a1 1 0 01-1 1H5a1 1 0 01-1-1V7a1 1 0 011-1h5"/>',
  };
  const icon = (n) => { const s = document.createElementNS('http://www.w3.org/2000/svg', 'svg'); s.setAttribute('viewBox', '0 0 24 24'); s.setAttribute('fill', 'none'); s.setAttribute('stroke', 'currentColor'); s.setAttribute('stroke-width', '1.7'); s.setAttribute('stroke-linecap', 'round'); s.setAttribute('stroke-linejoin', 'round'); s.setAttribute('aria-hidden', 'true'); s.innerHTML = ICON[n]; return s; };

  function boot(active) {
    document.body.classList.add('ad');
    const main = document.querySelector('main'); main.classList.add('a-content');
    const nav = (href, text, key, ic) => h('a', { href, class: key === active ? 'on' : '', 'aria-current': key === active ? 'page' : null }, icon(ic), text);
    const who = h('span', {}, '…'), av = h('i', {}, '?');
    const logout = () => { const f = h('form', { method: 'post', action: '/admin/logout' }, h('input', { type: 'hidden', name: '_csrf', value: csrf() })); document.body.append(f); f.submit(); };
    const side = h('aside', { class: 'a-side' },
      h('a', { class: 'a-brand', href: '/admin' }, 'AnhsTarot', h('small', {}, 'Trang quản trị')),
      h('nav', { class: 'a-nav', 'aria-label': 'Menu quản trị' }, nav('/admin', 'Tổng quan', 'index', 'home'), nav('/admin/cards', 'Lá bài', 'cards', 'card'), nav('/admin/feedback', 'Góp ý', 'feedback', 'mail'), nav('/admin/content', 'Nội dung khác', 'content', 'text'), nav('/admin/settings', 'Cài đặt luận giải', 'settings', 'gear')),
      h('div', { class: 'a-foot' },
        h('a', { class: 'abtn sm', href: '/', target: '_blank', rel: 'noopener' }, 'Xem website ', icon('ext')),
        h('div', { class: 'a-user' }, av, who),
        h('button', { class: 'abtn sm', type: 'button', onclick: logout }, 'Đăng xuất')));
    const shell = h('div', { class: 'a-shell' }, side); main.replaceWith(shell); shell.append(main);
    api('GET', '/api/admin/me').then((m) => { who.textContent = m.username; av.textContent = m.username[0]; }).catch(() => {});
  }

  window.AD = { h, api, toast, confirm: confirmBox, boot, csrf, grow, ago, icon };
})();
