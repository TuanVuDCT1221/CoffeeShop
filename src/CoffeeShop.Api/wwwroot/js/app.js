import {mountCancellations,startNotifications} from './cancellations.js?v=20261208.6';
import { api, setToken, onUnauthorized } from './api.js?v=20261208.6';
import { esc, icon, showModal, field, toast } from './ui.js?v=20261208.6';
import { mountSale } from './sale.js?v=20261208.6';
import { mountPreparation, mountOrders } from './orders.js?v=20261208.6';
import { mountManagement } from './management.js?v=20261208.6';
import { can, allowedRoute, roleLabel } from './permissions.js?v=20261208.6';
import { mountAreas, mountShifts, mountReports, mountSettings } from './operations.js?v=20261208.6';
import { mountIngredients, mountRecipes, mountDocuments } from './inventory.js?v=20261208.6';

const root = document.querySelector('#app');
let user = null, epoch = 0;
const links = [
  ['pos', 'Bán hàng', 'grid'], ['preparation', 'Pha chế', 'flame'], ['orders', 'Đơn hàng', 'receipt'],
  ['cancellations','Yêu cầu hủy','receipt'], ['shifts','Ca thu ngân','wallet'], ['products', 'Thực đơn', 'menu'], ['categories', 'Danh mục', 'layers'],
  ['areas','Khu vực','grid'],['tables', 'Quản lý bàn', 'table'], ['users', 'Nhân viên', 'users'],
  ['ingredients','Kho nguyên liệu','layers'],['recipes','Công thức','cup'],['receipts','Nhập kho','bag'],
  ['stocktakes','Kiểm kê','check'],['reports','Báo cáo','receipt'],['settings','Cấu hình QR','transfer']
];
const titles = Object.fromEntries(links.map(([key, title]) => [key, title]));
const brand = `<div class="brand"><div class="brand-mark">${icon('cup')}</div><div><div class="brand-name">mộc.</div><div class="brand-sub">COFFEE HOUSE</div></div></div>`;
function logout(message) {
  document.body.classList.remove('nav-open');
  epoch++; user = null; setToken(null); document.querySelector('#modal').close(); renderLogin();
  if (message) toast(message, 'error');
}
onUnauthorized(() => logout('Phiên đăng nhập đã kết thúc. Vui lòng đăng nhập lại.'));
function renderLogin() {
  root.innerHTML = `<main class="login-layout"><section class="login-story">${brand}<div class="login-copy"><span class="login-tag">MỘT NGÀY MỚI TẠI MỘC</span><h1>Chăm chút từng ly.<br><em>Trọn vẹn mỗi ngày.</em></h1><p>Một không gian làm việc gọn gàng, để bạn dành nhiều hơn sự quan tâm cho khách hàng.</p></div><div class="coffee-art">${icon('cup')}</div><footer class="story-footer">Mộc Coffee House &nbsp; / &nbsp; Không gian dành cho đội ngũ</footer></section><section class="login-form-side"><div class="login-card"><div class="login-welcome">CHÀO MỪNG TRỞ LẠI</div><h2>Bắt đầu ca làm việc</h2><p>Đăng nhập tài khoản để vào không gian quản lý.</p><form id="login-form"><label class="field">Tên đăng nhập<input id="username" name="userName" autocomplete="username" placeholder="Nhập tên đăng nhập" maxlength="256" required autofocus></label><label class="field">Mật khẩu<div class="password-wrap"><input id="password" name="password" type="password" autocomplete="current-password" placeholder="Nhập mật khẩu" required><button type="button" id="show-password" class="password-toggle" aria-pressed="false">Hiện</button></div></label><div class="form-error" id="login-error" role="alert" hidden></div><button class="btn primary block" type="submit">Đăng nhập ${icon('arrow')}</button></form></div></section></main>`;
  document.querySelector('#show-password').onclick = event => {
    const input = document.querySelector('#password'); const visible = input.type === 'password';
    input.type = visible ? 'text' : 'password'; event.target.textContent = visible ? 'Ẩn' : 'Hiện'; event.target.setAttribute('aria-pressed', String(visible));
  };
  document.querySelector('#login-form').onsubmit = async event => {
    event.preventDefault(); const form = event.currentTarget; if (!form.reportValidity()) return;
    const button = form.querySelector('[type=submit]'); if (button.disabled) return;
    button.disabled = true; button.textContent = 'Đang đăng nhập…'; document.querySelector('#login-error').hidden = true;
    try {
      const data = Object.fromEntries(new FormData(form)); data.userName = data.userName.trim();
      const result = await api('/api/auth/login', { method: 'POST', body: data });
      setToken(result.accessToken); user = result.user; renderShell(); await route();
    } catch (e) { const box = document.querySelector('#login-error'); if (box) { box.textContent = e.message; box.hidden = false; } }
    finally { button.disabled = false; button.innerHTML = `Đăng nhập ${icon('arrow')}`; }
  };
}
function renderShell() {
  const admin = user.roles.includes('Admin');
  const nav = links.filter(([key]) => allowedRoute(user,key)).map(([key, title, symbol]) => `<a href="#${key}" class="nav-link" data-route="${key}" title="${title}">${icon(symbol)}<span>${title}</span></a>`).join('');
  root.innerHTML = `<div class="shell"><aside class="sidebar">${brand}<div class="nav-label">KHÔNG GIAN LÀM VIỆC</div><nav>${nav}</nav><div class="sidebar-bottom"><button class="nav-link" id="logout">${icon('logout')}<span>Đăng xuất</span></button></div></aside><div class="workspace"><header class="topbar"><div class="breadcrumb">Không gian làm việc &nbsp; / &nbsp; <strong id="breadcrumb-title">Bán hàng</strong></div><div class="topbar-right"><span class="online">Sẵn sàng phục vụ</span><button class="notification-button" id="notifications" type="button" aria-label="Thông báo">${icon('receipt')}<span class="notification-count"></span></button><button class="user-button" id="account" title="Tài khoản và đăng xuất"><span class="avatar">${esc(user.fullName.trim().split(/\s+/).slice(-2).map(w => w[0]).join('').toUpperCase())}</span><span><span class="user-name">${esc(user.fullName)}</span><span class="user-role" style="display:block">${admin ? 'Quản lý quán' : 'Nhân viên'}</span></span></button></div></header><main class="page" id="page"></main></div></div>`;
  root.querySelector('.sidebar').insertAdjacentHTML('afterbegin',`<button class="mobile-nav-toggle" aria-label="Mở menu chức năng" aria-expanded="false">${icon('menu')}<span id="mobile-nav-title">Chức năng</span><span>▾</span></button>`);
  const toggle=root.querySelector('.mobile-nav-toggle');
  toggle.onclick=()=>{const open=document.body.classList.toggle('nav-open');toggle.setAttribute('aria-expanded',String(open));};
  root.querySelector('.user-role').textContent=roleLabel(user);
  const currentUser=user;startNotifications(user,()=>user===currentUser);
  document.querySelector('#logout').onclick = () => logout(); document.querySelector('#account').onclick = account;
}
function account() {
  const dialog = showModal('Tài khoản của bạn', `<div class="item-preview">${icon('users')}<div><h3>${esc(user.fullName)}</h3><p>${esc(user.userName)} · ${user.roles.includes('Admin') ? 'Quản lý' : 'Nhân viên'}</p></div></div><button type="button" class="btn secondary block" id="change-password">${icon('lock')}Đổi mật khẩu</button><button type="button" class="btn ghost block" id="account-logout" style="margin-top:12px">${icon('logout')}Đăng xuất</button>`, null);
  dialog.querySelector('#account-logout').onclick = () => logout();
  dialog.querySelector('#change-password').onclick = () => showModal('Đổi mật khẩu', `${field('Mật khẩu hiện tại', 'currentPassword', '', 'type="password" autocomplete="current-password" required')}${field('Mật khẩu mới', 'newPassword', '', 'type="password" autocomplete="new-password" minlength="8" required')}${field('Nhập lại mật khẩu mới', 'confirmPassword', '', 'type="password" autocomplete="new-password" minlength="8" required')}`, async data => {
    if (data.newPassword !== data.confirmPassword) throw new Error('Hai mật khẩu mới chưa khớp.');
    await api('/api/auth/password', { method: 'PUT', body: { currentPassword: data.currentPassword, newPassword: data.newPassword } });
    logout(); toast('Đã đổi mật khẩu. Vui lòng đăng nhập lại.');
  });
}
async function route() {
  if (!user) return;
  let name = location.hash.slice(1).split('?')[0] || 'pos';
  if (!titles[name] || !allowedRoute(user,name)) {
    name = can(user,'serve')||can(user,'cashier')?'pos':'preparation'; history.replaceState(null, '', '#'+name);
  }
  const currentEpoch = ++epoch;
  const host = document.querySelector('#page');
  host.classList.toggle('pos-page',name==='pos');host.classList.remove('order-open');
  document.querySelector('#modal').close();
  host.onclick = null; host.oninput = null; host.onchange = null; host.onsubmit = null;
  document.querySelector('#breadcrumb-title').textContent = titles[name];
  document.body.classList.remove('nav-open');
  document.querySelector('.mobile-nav-toggle').setAttribute('aria-expanded','false');
  document.querySelector('#mobile-nav-title').textContent=titles[name];
  document.querySelectorAll('[data-route]').forEach(link => { link.classList.toggle('active', link.dataset.route === name); if (link.dataset.route === name) link.setAttribute('aria-current', 'page'); else link.removeAttribute('aria-current'); });
  host.innerHTML = '<div class="skeleton" aria-label="Đang tải dữ liệu"></div>';
  const context = { host, user, admin: user.roles.includes('Admin'), can: task=>can(user,task), isCurrent: () => currentEpoch === epoch && user !== null,
    heading: (eyebrow, title, subtitle, actions = '') => `<div class="page-heading"><div><h1>${esc(title)}</h1></div><div class="heading-actions">${actions}</div></div>`,
    error: e => { if (currentEpoch === epoch && e.status !== 401) toast(e.message, 'error'); }
  };
  try {
    if (name === 'pos') await mountSale(context);
    else if (name === 'preparation') await mountPreparation(context);
    else if (name === 'orders') await mountOrders(context);
    else if (name === 'cancellations') await mountCancellations(context);
    else if (name === 'areas') await mountAreas(context);
    else if (name === 'shifts') await mountShifts(context);
    else if (name === 'reports') await mountReports(context);
    else if (name === 'settings') await mountSettings(context);
    else if (name === 'ingredients') await mountIngredients(context);
    else if (name === 'recipes') await mountRecipes(context);
    else if (name === 'receipts' || name === 'stocktakes') await mountDocuments(context,name);
    else await mountManagement(context, name);
  } catch (e) {
    if (context.isCurrent()) { host.innerHTML = `<div class="panel"><div class="empty-state">${icon('info')}<h3>Chưa tải được dữ liệu</h3><p>${esc(e.message)}</p><button class="btn secondary" id="retry-page" style="margin-top:20px">Thử lại</button></div></div>`; document.querySelector('#retry-page').onclick = route; }
  }
}
window.addEventListener('hashchange', route);
renderLogin();



document.addEventListener('error',event=>{const img=event.target;if(img instanceof HTMLImageElement && img.classList.contains('product-photo') && !img.src.endsWith('/images/product-default.svg'))img.src='/images/product-default.svg';},true);
