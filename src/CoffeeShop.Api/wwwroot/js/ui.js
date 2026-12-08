export const esc = value => String(value ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
export const money = value => new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND', maximumFractionDigits: 0 }).format(value || 0);
export const dateTime = value => value ? new Intl.DateTimeFormat('vi-VN', { timeZone: 'Asia/Ho_Chi_Minh', day: '2-digit', month: '2-digit', hour: '2-digit', minute: '2-digit' }).format(new Date(/[zZ]|[+-]\d\d:\d\d$/.test(value) ? value : value + 'Z')) : '—';
export const shortCode = value => value ? '#' + value.slice(-8) : '';
const paths = {
  cup: '<path d="M4 8h12v7a5 5 0 0 1-5 5H9a5 5 0 0 1-5-5Zm12 1h2a3 3 0 1 1 0 6h-2M7 3v2m5-2v2M3 23h15"/>',
  grid: '<rect x="3" y="3" width="7" height="7" rx="2"/><rect x="14" y="3" width="7" height="7" rx="2"/><rect x="3" y="14" width="7" height="7" rx="2"/><rect x="14" y="14" width="7" height="7" rx="2"/>',
  flame: '<path d="M12 3c1 5 7 7 7 12a7 7 0 0 1-14 0c0-3 2-5 4-7 0 3 1 4 2 4 2-2 1-6 1-9Z"/>',
  receipt: '<path d="M5 3h14v18l-3-2-4 2-4-2-3 2Zm4 5h6m-6 4h6"/>',
  menu: '<path d="M5 4h14v17H5ZM8 8h8m-8 4h8m-8 4h5M9 1v5m6-5v5"/>',
  layers: '<path d="m12 3 10 5-10 5L2 8Zm-9 9 9 5 9-5M3 16l9 5 9-5"/>',
  table: '<rect x="5" y="7" width="14" height="10" rx="3"/><path d="M8 3h8M8 21h8M2 9v6m20-6v6"/>',
  users: '<circle cx="9" cy="8" r="3"/><path d="M3 21v-3a6 6 0 0 1 12 0v3m1-16a3 3 0 0 1 0 6m3 3a5 5 0 0 1 3 5v2"/>',
  plus: '<path d="M12 5v14M5 12h14"/>',
  search: '<circle cx="10" cy="10" r="6"/><path d="m15 15 6 6"/>',
  arrow: '<path d="M5 12h14m-5-5 5 5-5 5"/>',
  refresh: '<path d="M20 7V3l-4 4a8 8 0 1 0 3 11M20 3v5h-5"/>',
  check: '<path d="m5 12 4 4L19 6"/>',
  close: '<path d="m6 6 12 12M6 18 18 6"/>',
  edit: '<path d="m14 4 6 6-10 10H4v-6Zm-2 2 6 6"/>',
  trash: '<path d="M3 6h18M9 6V3h6v3M5 6l1 15h12l1-15M10 10v7m4-7v7"/>',
  bag: '<path d="M5 7h14l2 14H3ZM9 8V6a3 3 0 0 1 6 0v2"/>',
  logout: '<path d="M10 3H4v18h6m4-14 5 5-5 5m-5-5h12"/>',
  lock: '<rect x="5" y="10" width="14" height="11" rx="2"/><path d="M8 10V6a4 4 0 0 1 8 0v4m-4 5v2"/>',
  clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
  wallet: '<rect x="3" y="5" width="18" height="15" rx="3"/><path d="M3 8h18m-4 4h4v5h-4a2.5 2.5 0 0 1 0-5Z"/>',
  print: '<path d="M7 8V3h10v5M7 17H3V8h18v9h-4M7 14h10v7H7Z"/>',
  transfer: '<path d="M3 7h17m-4-4 4 4-4 4M21 17H4m4-4-4 4 4 4"/>',
  leaf: '<path d="M20 3C7 1 2 10 7 16c6 5 15 0 13-13ZM4 21 16 9"/>',
  info: '<circle cx="12" cy="12" r="9"/><path d="M12 11v6m0-11v1"/>'
};
export const icon = (name, cls = '') => `<svg class="icon ${cls}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${paths[name] || paths.cup}</svg>`;
export function toast(message, type = 'success') {
  const node = document.createElement('div'); node.className = `toast ${type}`;
  node.setAttribute('role', type === 'error' ? 'alert' : 'status'); node.textContent = message;
  const region = document.querySelector('#toast-region'); region.append(node);
  while (region.children.length > 3) region.firstElementChild.remove();
  setTimeout(() => node.remove(), type === 'error' ? 8000 : 4500);
}
export function showModal(title, content, onSubmit, { wide = false, submit = 'Lưu thay đổi' } = {}) {
  const dialog = document.querySelector('#modal');
  if (dialog.open) dialog.close();
  dialog.className = wide ? 'wide' : '';
  dialog.innerHTML = `<form id="dialog-form"><header class="modal-header"><div><span class="eyebrow">MỘC COFFEE</span><h2 id="modal-title">${esc(title)}</h2></div><button class="icon-btn" type="button" data-close aria-label="Đóng">${icon('close')}</button></header><div class="modal-content">${content}<div class="form-error" role="alert" hidden></div></div><footer class="modal-footer"><button type="button" class="btn ghost" data-close>Đóng</button>${onSubmit ? `<button class="btn primary" type="submit">${esc(submit)}${icon('arrow')}</button>` : ''}</footer></form>`;
  let submitting = false;
  dialog.querySelectorAll('[data-close]').forEach(button => button.onclick = () => { if (!submitting) dialog.close(); });
  dialog.oncancel = event => { if (submitting) event.preventDefault(); };
  dialog.querySelector('form').onsubmit = async event => {
    event.preventDefault(); if (!onSubmit || submitting) return;
    const form = event.currentTarget; if (!form.reportValidity()) return;
    const error = form.querySelector('.form-error'); error.hidden = true;
    const data = Object.fromEntries(new FormData(form));
    submitting = true; const controls = [...form.querySelectorAll('button')]; controls.forEach(x => x.disabled = true);
    const button = form.querySelector('[type=submit]'); const label = button.innerHTML; button.textContent = 'Đang xử lý…';
    try { await onSubmit(data, form); if (dialog.open && dialog.querySelector('form') === form) dialog.close(); }
    catch (e) { if (dialog.open) { error.textContent = e.message; error.hidden = false; } else toast(e.message, 'error'); }
    finally { submitting = false; controls.forEach(x => x.disabled = false); button.innerHTML = label; }
  };
  dialog.showModal();
  return dialog;
}
export const field = (label, name, value = '', attributes = '') => `<label class="field">${esc(label)}<input name="${esc(name)}" value="${esc(value)}" ${attributes}></label>`;
export const statusLabel = status => ({Open:'Đang phục vụ',Paid:'Đã thanh toán',Merged:'Đã gộp / chuyển',Cancelled:'Đã hủy',Draft:'Nháp',Pending:'Chờ pha chế',Preparing:'Đang pha chế',Done:'Hoàn tất',Delivered:'Đã giao'})[status] || status;
export const empty = (title, text, symbol = 'cup') => `<div class="empty-state">${icon(symbol)}<h3>${esc(title)}</h3><p>${esc(text)}</p></div>`;
export const badge = status => `<span class="badge ${['Paid','Delivered'].includes(status)?'green':['Open','Pending','Preparing','Done'].includes(status)?'amber':'gray'}">${esc(statusLabel(status))}</span>`;
