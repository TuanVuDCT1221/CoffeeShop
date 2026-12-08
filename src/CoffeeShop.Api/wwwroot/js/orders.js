import { api } from './api.js?v=20261208.6';
import { esc, icon, money, dateTime, shortCode, badge, empty, toast } from './ui.js?v=20261208.6';
import { showDetail, showReceipt } from './receipt.js?v=20261208.6';

export {mountPreparation} from './preparation.js?v=20261208.6';

export async function mountOrders(ctx) {
  const { host } = ctx;
  let status = '', code = '', fromDate = '', toDate = '', page = 1, result = { items: [], totalCount: 0 }, tables = [], busy = false;
  const pageSize = 15;
  async function load() {
    [result, tables] = await Promise.all([api(`/api/orders?${new URLSearchParams({ status, code, page, pageSize, ...(fromDate?{fromDate}:{}), ...(toDate?{toDate}:{}) })}`), api('/api/tables')]);
  }
  function render() {
    if (!ctx.isCurrent()) return;
    const lastPage = Math.max(1, Math.ceil(result.totalCount / pageSize));
    host.innerHTML = `${ctx.heading('MỌI LƯỢT PHỤC VỤ ĐƯỢC GHI NHỚ', 'Đơn hàng', ctx.admin ? 'Theo dõi đơn đang phục vụ và lịch sử thanh toán của quán.' : 'Đơn đang mở và các đơn bạn đã thu tiền trong hôm nay.', `<button class="btn secondary" data-action="refresh">${icon('refresh')}Làm mới</button>`)}${!ctx.admin ? `` : ''}<div class="panel"><form class="toolbar" id="order-filter"><div class="toolbar-left"><label class="search-wrap">${icon('search')}<span class="sr-only">Tìm mã đơn</span><input name="code" type="search" maxlength="30" value="${esc(code)}" placeholder="Tìm theo mã đơn…"></label><label><span class="sr-only">Trạng thái đơn</span><select class="select" name="status"><option value="">Tất cả trạng thái</option><option value="Open" ${status === 'Open' ? 'selected' : ''}>Đang phục vụ</option><option value="Paid" ${status === 'Paid' ? 'selected' : ''}>Đã thanh toán</option>${ctx.admin ? `<option value="Merged" ${status==='Merged'?'selected':''}>Đã gộp / chuyển</option><option value="Cancelled" ${status === 'Cancelled' ? 'selected' : ''}>Đã hủy</option>` : ''}</select></label><label class="field compact">Từ ngày<input type="date" name="fromDate" value="${fromDate}"></label><label class="field compact">Đến ngày<input type="date" name="toDate" value="${toDate}"></label><button class="btn secondary small" type="submit">${icon('search')}Tìm kiếm</button></div><span class="count-label">${result.totalCount} đơn hàng</span></form>${result.items.length ? `<div class="table-scroll"><table class="data-table"><thead><tr><th>MÃ ĐƠN</th><th>PHỤC VỤ</th><th>GIỜ MỞ ĐƠN</th><th>TRẠNG THÁI</th><th>TỔNG TIỀN</th><th></th></tr></thead><tbody>${result.items.map(o => `<tr><td class="name-cell">${shortCode(o.code)}<span class="cell-sub" title="${esc(o.code)}">Đơn số ${o.id}</span></td><td>${esc(o.orderType === 'Takeaway' ? 'Mang đi' : tables.find(t => t.id === o.tableId)?.name || 'Tại bàn')}</td><td>${dateTime(o.createdAt)}</td><td>${badge(o.status)}</td><td><strong>${money(o.total)}</strong></td><td><button class="btn secondary small" data-action="detail" data-id="${o.id}">Xem chi tiết${icon('arrow')}</button></td></tr>`).join('')}</tbody></table></div>` : empty('Chưa có đơn hàng phù hợp', 'Thử đổi mã tìm kiếm hoặc bộ lọc trạng thái.', 'receipt')}<footer class="pagination"><span>Trang ${page} / ${lastPage} · ${result.totalCount} đơn</span><div><button class="btn secondary small" data-action="previous" ${page <= 1 ? 'disabled' : ''}>Trang trước</button><button class="btn secondary small" data-action="next" ${page >= lastPage ? 'disabled' : ''}>Trang sau</button></div></footer></div>`;
  }
  host.onsubmit = async event => {
    if (event.target.id !== 'order-filter') return;
    event.preventDefault(); if (busy) return;
    const data = Object.fromEntries(new FormData(event.target)); status = data.status; code = data.code.trim(); fromDate=data.fromDate;toDate=data.toDate;page = 1;
    busy = true;
    try { await load(); render(); } catch (e) { ctx.error(e); } finally { busy = false; }
  };
  host.onclick = async event => {
    const button = event.target.closest('[data-action]'); if (!button || button.disabled || busy) return;
    busy = true; button.disabled = true;
    try {
      if (button.dataset.action === 'detail') {
        const order = await api(`/api/orders/${button.dataset.id}`);
        if (ctx.isCurrent()) showDetail(order, {context:ctx,
          onOpen: ctx.can('serve')||ctx.can('cashier')?id => { location.hash = `pos?order=${id}`; }:null,
          onReceipt: ctx.can('cashier')?id => showReceipt(id, ctx.user).catch(ctx.error):null
        });
      } else {
        if (button.dataset.action === 'next') page++;
        else if (button.dataset.action === 'previous') page--;
        await load(); render();
      }
    } catch (e) { ctx.error(e); } finally { busy = false; button.disabled = false; }
  };
  await load(); render();
}
