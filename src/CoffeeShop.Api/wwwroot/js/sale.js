import {itemTimingHtml} from './prep-clock.js?v=20261208.6';
import {requestCancellationDialog,showCancellationDetail} from './cancellations.js?v=20261208.6';
import {cancelItemDialog,moveItemsDialog} from './order-actions.js?v=20261208.6';
import { api, allProducts } from './api.js?v=20261208.6';
import { esc, icon, money, shortCode, badge, empty, showModal, field, toast } from './ui.js?v=20261208.6';
import { showReceipt, showProforma } from './receipt.js?v=20261208.6';

export async function mountSale(ctx) {
  const { host } = ctx;
  let tables = [], products = [], categories = [], areas = [], takeaways = [];
  let order = null, tableId = null, mode = 'DineIn', categoryId = 0, search = '', areaId = 0, busy = false;
  const liveItems = () => (order?.items || []).filter(i=>i.preparationStatus!=='Cancelled');
  const selectedTable = () => tables.find(t => t.id === tableId);
  async function loadTakeaways() {
    let list = [];
    for (let page = 1; ; page++) {
      const data = await api(`/api/orders?status=Open&page=${page}&pageSize=100`);
      list.push(...data.items);
      if (list.length >= data.totalCount || !data.items.length) break;
    }
    takeaways = list.filter(o => o.orderType === 'Takeaway');
  }
  async function load(catalog = false) {
    const result = await Promise.all([api('/api/tables'), allProducts(), catalog ? api('/api/categories') : Promise.resolve(categories), api('/api/areas'), loadTakeaways()]);
    [tables, products, categories, areas] = result;
    if (!order && mode === 'DineIn' && tableId) {
      const selected = tables.find(t => t.id === tableId);
      if (!selected?.isActive) tableId = null;
      else if (selected.openOrderId) order = await api(`/api/orders/${selected.openOrderId}`);
    }
    if (order) {
      try { order = await api(`/api/orders/${order.id}`); tableId = order.tableId; }
      catch (e) { if (e.status === 403 || e.status === 404) { order = null; tableId = null; } else throw e; }
    }
  }
  await load(true);
  const initialId = Number(new URLSearchParams(location.hash.split('?')[1] || '').get('order'));
  if (initialId > 0) { order = await api(`/api/orders/${initialId}`); mode = order.orderType; tableId = order.tableId; }
  if (!ctx.isCurrent()) return;
  function productHtml() {
    const visible = products.filter(p => p.isActive && p.isAvailable && categories.some(c => c.id === p.categoryId && c.isActive)
      && (!categoryId || p.categoryId === categoryId) && p.name.toLocaleLowerCase('vi').includes(search.toLocaleLowerCase('vi')));
    return visible.length ? visible.map(p => `<button class="product-card" data-action="add" data-id="${p.id}" aria-label="Thêm ${esc(p.name)}" ${(p.canSell === false || !ctx.can('serve') || (order && order.status !== 'Open')) ? 'disabled' : ''}><div class="product-art cat-${p.categoryId % 4 || 4}"><img class="product-photo" src="${esc(p.imagePath||'/images/product-default.svg')}" alt="${esc(p.name)}" loading="lazy" decoding="async"></div><div class="product-info"><h3>${esc(p.name)}</h3>${p.stockIssue ? `<p class="stock-warning">${esc(p.stockIssue)}</p>` : p.maxServings != null ? `<p class="stock-capacity">Có thể bán ${p.maxServings} phần</p>` : ''}<div class="product-bottom"><span class="product-price">${money(p.price)}</span><span class="add-circle">${icon('plus')}</span></div></div></button>`).join('') : empty('Chưa có món phù hợp', 'Thử đổi từ khóa hoặc chọn danh mục khác.', 'search');
  }
  function itemButtons(item){
    if(order.status!=='Open')return '';
    if(item.pendingCancellationRequestId)return '<span class="badge amber">Chờ bếp duyệt hủy</span>';
    const cancel=ctx.can('cancel')?`<button class="icon-btn danger" data-action="cancel-item" data-id="${item.id}" aria-label="Yêu cầu hủy ${esc(item.name)}">${icon('close')}</button>`:'';
    if(item.preparationStatus==='Draft')return cancel+(ctx.can('serve')?`<button class="icon-btn" data-action="edit-item" data-id="${item.id}" aria-label="Sửa ${esc(item.name)}">${icon('edit')}</button>`:'');
    const action=item.preparationStatus==='Done'&&ctx.can('serve')?'deliver':null;
    const label=({preparing:'Bắt đầu',done:'Hoàn tất',deliver:'Đã giao'})[action];
    return cancel+(action?`<button class="btn secondary small" data-action="${action}" data-id="${item.id}" aria-label="${label} ${esc(item.name)}">${label}</button>`:'');
  }
  function orderHtml(){
    const label=mode==='Takeaway'?'Đơn mang đi':selectedTable()?.name||'Đơn đang phục vụ';
    if(!order)return `<aside class="panel order-panel"><header class="panel-header"><div class="order-title">${icon('receipt')}<div><h2>${esc(label)}</h2><div class="order-code">${!tableId&&mode==='DineIn'?'CHỌN BÀN ĐỂ BẮT ĐẦU':'SẴN SÀNG ĐÓN KHÁCH'}</div></div></div></header>${empty('Bắt đầu một lượt phục vụ',ctx.can('serve')?'Chọn bàn hoặc Mang đi, rồi thêm món từ thực đơn.':'Chọn bàn đang có khách để xem đơn, tạm tính và thu tiền.')}<div class="order-summary"><div class="summary-total"><span>Tổng cộng</span><strong>${money(0)}</strong></div>${ctx.can('serve')?`<button class="btn primary block" data-action="start" ${mode==='DineIn'&&!tableId?'disabled':''}>${icon('plus')}Mở đơn mới</button>`:''}</div></aside>`;
    const totalQty=liveItems().reduce((n,i)=>n+i.quantity,0),drafts=order.items.filter(i=>i.preparationStatus==='Draft').length;
    const waiting=(order.cancellationRequests||[]).some(r=>r.status==='Pending');
    const ready=!waiting&&liveItems().length>0&&liveItems().every(i=>i.preparationStatus==='Delivered');
    return `<aside class="panel order-panel"><header class="panel-header"><div class="order-title">${icon(mode==='Takeaway'?'bag':'receipt')}<div><h2>${esc(order.tableName||'Đơn mang đi')}</h2><div class="order-code">${shortCode(order.code)} · ${totalQty} MÓN${order.preparationMinutes!=null?` · Hoàn tất trong ${Number(order.preparationMinutes).toLocaleString('vi-VN',{maximumFractionDigits:2})} phút`: ''}</div></div></div>${badge(order.status)}<button class="mobile-cart-close icon-btn" data-action="jump-order" aria-label="Đóng đơn">${icon('close')}</button></header><div class="order-list">${liveItems().length?liveItems().map(i=>`<div class="order-line"><div class="order-line-top"><h3>${esc(i.name)}<span class="line-quantity">× ${i.quantity}</span></h3><span class="line-price">${money(i.lineTotal)}</span></div><div class="order-line-note">${money(i.unitPrice)} / món${i.note?' · '+esc(i.note):''}</div><div class="order-line-bottom">${badge(i.preparationStatus)}<div class="line-actions">${itemButtons(i)}</div></div>${itemTimingHtml(i)}</div>`).join(''):empty('Chưa có món trong đơn','Chọn món từ thực đơn bên cạnh.')}</div><div class="order-summary"><div class="summary-row"><span>Số lượng món</span><span>${totalQty} món</span></div><div class="summary-row"><span>Hình thức</span><span>${mode==='DineIn'?'Tại quán':'Mang đi'}</span></div><div class="summary-total"><span>Tổng cộng</span><strong>${money(order.total)}</strong></div>${order.status==='Open'?`${drafts&&ctx.can('serve')?`<button class="btn primary block" data-action="submit">${icon('arrow')}Gửi ${drafts} dòng món</button>`:''}${ctx.can('cashier')?`<div class="form-actions section-top"><button class="btn secondary" data-action="proforma" ${!liveItems().length?'disabled':''}>${icon('print')}Tạm tính</button><button class="btn primary grow" data-action="pay" ${!ready?'disabled':''}>${icon('wallet')}Thanh toán</button></div>`:''}`:order.status==='Paid'&&ctx.can('cashier')?`<button class="btn primary block" data-action="receipt">${icon('print')}Hóa đơn</button>`:''}${order.status!=='Open'&&ctx.can('serve')?'<button class="btn ghost block" data-action="new-order">Đơn mới</button>':''}</div>${order.status==='Open'?`<div class="order-tools">${mode==='DineIn'&&ctx.can('serve')?`<button data-action="transfer">${icon('transfer')}Chuyển bàn</button><button data-action="merge" ${!liveItems().length?'disabled':''}>Gộp bàn</button><button data-action="split" ${!liveItems().length?'disabled':''}>Tách món</button>`:''}<button data-action="reload-order">${icon('refresh')}Tải lại</button>${ctx.can('cancel')?`<button class="danger" data-action="request-cancel">${icon('close')}Yêu cầu hủy</button>`:''}</div>`:''}</aside>`;
  }
  function render() {
    if (!ctx.isCurrent()) return;
    const scrolls=['.sale-main','.table-grid','.product-grid','.order-list'].map(selector=>[selector,host.querySelector(selector)?.scrollTop||0]);
    const active = tables.filter(t => t.isActive && (!areaId || t.areaId===areaId)), occupied = active.filter(t => !!t.openOrderId).length;
    host.innerHTML = `${ctx.heading('PHỤC VỤ TỪ SỰ TẬN TÂM', 'Không gian bán hàng', 'Một góc nhìn, mọi đơn hàng trong tầm tay.', `<span class="date-label">${new Intl.DateTimeFormat('vi-VN', { dateStyle: 'long', timeZone: 'Asia/Ho_Chi_Minh' }).format(new Date())}</span><button class="btn secondary" data-action="refresh">${icon('refresh')}Làm mới</button>`)}<div class="pos-layout"><section class="sale-main"><div class="mode-bar"><div class="segmented"><button data-action="mode" data-mode="DineIn" class="${mode === 'DineIn' ? 'active' : ''}">${icon('table')}Tại quán</button><button data-action="mode" data-mode="Takeaway" class="${mode === 'Takeaway' ? 'active' : ''}">${icon('bag')}Mang đi</button></div><span class="count-label">${mode === 'DineIn' ? `${active.length - occupied}/${active.length} bàn đang trống` : `${takeaways.length} đơn đang phục vụ`}</span></div><div class="panel"><header class="panel-header"><div><h2>${mode === 'DineIn' ? 'Chọn bàn phục vụ' : 'Đơn mang đi'}</h2><p>${mode === 'DineIn' ? 'Mỗi vị khách, một trải nghiệm trọn vẹn.' : 'Một chút hương vị mang theo.'}</p></div>${mode === 'DineIn' ? '<div class="legend"><span><i class="dot"></i>Trống</span><span><i class="dot amber"></i>Có khách</span></div>' : `<button class="btn secondary small" data-action="new-takeaway">${icon('plus')}Đơn mới</button>`}</header>${mode === 'DineIn' ? `<div class="table-grid">${active.map(t => `<button class="table-tile ${!!t.openOrderId ? 'occupied' : ''} ${tableId === t.id ? 'selected' : ''}" data-action="table" data-id="${t.id}" aria-label="${esc(t.name)}, ${!!t.openOrderId ? 'có khách' : 'trống'}" aria-pressed="${tableId === t.id}">${icon('table')}<strong>${esc(t.name)}</strong><small>${t.status==='Proforma'?'Đã tạm tính':t.openOrderId?'Có khách':'Còn trống'}</small></button>`).join('') || empty('Chưa có bàn hoạt động', 'Quản lý có thể thêm bàn trong mục Quản lý bàn.', 'table')}</div>` : `<div class="takeaway-list">${takeaways.map(o => `<button class="takeaway-card ${order?.id === o.id ? 'selected' : ''}" data-action="open-takeaway" data-id="${o.id}">${icon('bag')} ${shortCode(o.code)}<small>${money(o.total)}</small></button>`).join('') || '<span class="muted" style="font-size:12px">Chưa có đơn mang đi. Chọn “Đơn mới” để bắt đầu.</span>'}</div>`}</div><section class="menu-section"><div class="section-title"><div><h2>Thực đơn của Mộc</h2><p>Chọn một món ngon cho hôm nay.</p></div><label class="search-wrap">${icon('search')}<span class="sr-only">Tìm món</span><input id="menu-search" placeholder="Tìm món yêu thích…" value="${esc(search)}" type="search" maxlength="100"></label></div><div class="chips"><button class="chip ${!categoryId ? 'active' : ''}" data-action="category" data-id="0">Tất cả món</button>${categories.filter(c => c.isActive).map(c => `<button class="chip ${categoryId === c.id ? 'active' : ''}" data-action="category" data-id="${c.id}">${esc(c.name)}</button>`).join('')}</div><div class="product-grid" id="product-grid">${productHtml()}</div></section></section>${orderHtml()}</div>`;
    if(mode==='DineIn')host.querySelector('.sale-main .panel-header').insertAdjacentHTML('afterend',`<div class="area-chips chips"><button class="chip ${!areaId?'active':''}" data-action="area" data-id="0">Tất cả khu vực</button>${areas.filter(a=>a.isActive).map(a=>`<button class="chip ${areaId===a.id?'active':''}" data-action="area" data-id="${a.id}">${esc(a.name)}</button>`).join('')}</div>`);
    host.insertAdjacentHTML('beforeend', `<button class="mobile-order-shortcut" data-action="jump-order">${icon('receipt')}<span>${host.classList.contains('order-open')?'Đóng đơn':'Xem đơn'} ${order ? '· ' + liveItems().reduce((n, i) => n + i.quantity, 0) + ' món' : ''}</span><strong>${money(order?.total || 0)}</strong>${icon('arrow')}</button>`);
    for(const [selector,top]of scrolls){const region=host.querySelector(selector);if(region)region.scrollTop=top;}
  }
  async function write(path, method, body) {
    try { return await api(path, { method, body }); }
    catch (e) {
      if ((e.status === 409 || e.status === 0 || ['INSUFFICIENT_STOCK','RECIPE_REQUIRED','PRODUCT_UNAVAILABLE'].includes(e.code)) && ctx.isCurrent()) {
        try { await load(); render(); } catch { /* Original error remains actionable. */ }
        if (e.status === 409 && e.code!=='CANCELLATION_PENDING') e.message = 'Đơn hoặc bàn đã thay đổi. Dữ liệu đã được tải lại, vui lòng kiểm tra trước khi tiếp tục.';
      }
      throw e;
    }
  }
  async function start() {
    if (mode === 'DineIn' && !tableId) throw new Error('Chọn bàn phục vụ trước khi mở đơn.');
    order = await write('/api/orders', 'POST', { orderType: mode, tableId: mode === 'DineIn' ? tableId : null });
    await load(); render();
  }
  function itemForm(product, item) {
    if(!ctx.can('serve')) return;
    if (!order && mode === 'DineIn' && !tableId) { toast('Chọn một bàn hoặc chuyển sang Mang đi trước nhé.', 'error'); return; }
    if (order && order.status !== 'Open') return;
    const dialog = showModal(item ? 'Điều chỉnh món' : 'Thêm món vào đơn', `<div class="item-preview">${icon('cup')}<div><h3>${esc(item?.name || product.name)}</h3><p>${money(item?.unitPrice ?? product.price)}</p></div></div><label class="field">Số lượng<div class="quantity-input"><button type="button" data-qty="-1" aria-label="Giảm số lượng">−</button><input name="quantity" type="number" min="1" max="99" step="1" value="${item?.quantity || 1}" required><button type="button" data-qty="1" aria-label="Tăng số lượng">+</button></div></label><label class="field">Ghi chú cho pha chế <span class="muted">(không bắt buộc)</span><textarea name="note" maxlength="200" placeholder="Ví dụ: ít đá, ít đường…">${esc(item?.note || '')}</textarea></label>`, async data => {
      if (!order) await start();
      const body = { quantity: Number(data.quantity), note: data.note.trim() || null, expectedOrderVersion: order.version };
      if (!item) body.productId = product.id;
      order = await write(`/api/orders/${order.id}/items${item ? '/' + item.id : ''}`, item ? 'PUT' : 'POST', body);
      await load(); render(); toast(item ? 'Đã cập nhật món.' : 'Đã thêm món vào đơn.');
    }, { submit: item ? 'Cập nhật món' : 'Thêm vào đơn' });
    dialog.querySelectorAll('[data-qty]').forEach(button => button.onclick = () => {
      const input = dialog.querySelector('[name=quantity]'); input.value = Math.min(99, Math.max(1, (Number(input.value) || 1) + Number(button.dataset.qty)));
    });
  }
  async function payment() {
    if(!ctx.can('cashier'))return;
    const [setting,shift]=await Promise.all([api('/api/settings/payment'),api('/api/shifts/current')]);
    if(!shift){const d=showModal('Cần mở ca thu ngân','<p>Bạn cần mở ca trước khi thu tiền đơn hàng.</p><button type="button" id="go-open-shift" class="btn primary block section-top">Mở ca thu ngân</button>',null);d.querySelector('#go-open-shift').onclick=()=>{location.hash='shifts';};return;}
    if (!order || order.status !== 'Open' || !liveItems().length || liveItems().some(i => i.preparationStatus !== 'Delivered')) return;
    const currentId = order.id, currentVersion = order.version, total = order.total;
    const dialog = showModal('Thanh toán đơn hàng', `<div class="payment-total"><small>TỔNG THANH TOÁN</small><strong>${money(total)}</strong><p>${esc(order.tableName || 'Mang đi')} · ${shortCode(order.code)}</p></div><div class="method-options"><label class="method-option"><input type="radio" name="method" value="Cash" checked>${icon('wallet')}Tiền mặt</label><label class="method-option"><input type="radio" name="method" value="BankTransfer">${icon('transfer')}Chuyển khoản</label></div><div id="cash-fields">${field('Tiền khách đưa', 'cashReceived', total, `type="number" min="${total}" step="1" required`)}<div class="payment-change"><span>Tiền trả khách</span><strong id="change-amount">${money(0)}</strong></div></div><div id="bank-details" class="bank-details" hidden>${setting.qrImagePath?`<img class="payment-qr" src="${esc(setting.qrImagePath)}" alt="QR chuyển khoản của quán">`:''}<p><strong>${esc(setting.bankName)}</strong><br>${esc(setting.accountNumber)}<br>${esc(setting.accountName)}</p></div><label class="check-field" id="bank-confirm" hidden><input type="checkbox" name="bankConfirmed">Tôi đã kiểm tra và nhận đủ tiền chuyển khoản.</label>`, async data => {
      const body = { method: data.method, expectedOrderVersion: currentVersion };
      if (data.method === 'Cash') body.cashReceived = Number(data.cashReceived);
      else if (!data.bankConfirmed) throw new Error('Vui lòng xác nhận đã nhận đủ tiền chuyển khoản.');
      try { order = await write(`/api/orders/${currentId}/payment`, 'POST', body); }
      catch (e) {
        if ((e.status === 409 || e.status === 0) && order?.id === currentId && order.status === 'Paid') {
          await load(); render(); toast('Đơn đã được thanh toán. Hãy kiểm tra phiếu trước khi thu tiền thêm.'); await showReceipt(currentId, ctx.user); return;
        }
        throw e;
      }
      await load(); render(); toast('Thanh toán thành công. Cảm ơn bạn đã phục vụ!'); await showReceipt(currentId, ctx.user);
    }, { submit: 'Xác nhận thanh toán' });
    const cash = dialog.querySelector('[name=cashReceived]');
    cash.oninput = () => { dialog.querySelector('#change-amount').textContent = Number(cash.value) >= total ? money(Number(cash.value) - total) : 'Chưa đủ tiền'; };
    dialog.querySelectorAll('[name=method]').forEach(input => input.onchange = () => {
      const isCash = input.value === 'Cash'; dialog.querySelector('#cash-fields').hidden = !isCash; cash.required = isCash; cash.disabled = !isCash;
      dialog.querySelector('#bank-details').hidden=isCash;
      const confirm = dialog.querySelector('#bank-confirm'); confirm.hidden = isCash; confirm.querySelector('input').required = !isCash;
    });
  }
  host.oninput = event => {
    if (event.target.id === 'menu-search') { search = event.target.value; host.querySelector('#product-grid').innerHTML = productHtml(); }
  };
  host.onclick = async event => {
    const button = event.target.closest('[data-action]'); if (!button || button.disabled || busy) return;
    const action = button.dataset.action, id = Number(button.dataset.id);
    busy = true; button.disabled = true;
    try {
      if (action === 'table') { const t = tables.find(t => t.id === id); order = t.openOrderId ? await api(`/api/orders/${t.openOrderId}`) : null; tableId = id; render(); }
      else if (action === 'mode') { mode = button.dataset.mode; order = null; tableId = null; await load(); render(); }
      else if(action==='area'){areaId=id;render();}
      else if (action === 'category') { categoryId = id; host.querySelectorAll('.menu-section .chip').forEach(x => x.classList.toggle('active', Number(x.dataset.id) === id)); host.querySelector('#product-grid').innerHTML = productHtml(); }
      else if (action === 'add') itemForm(products.find(p => p.id === id));
      else if (action === 'edit-item') itemForm(null, order.items.find(i => i.id === id));
      else if(action==='cancel-item')await cancelItemDialog(order,order.items.find(i=>i.id===id),ctx,async()=>{await load();render();});
      else if(action==='request-cancel')await requestCancellationDialog(order,[],ctx,async()=>{await load();render();});
      else if(action==='view-cancellation')await showCancellationDetail(id,ctx,async()=>{await load();render();});
      else if(action==='merge'||action==='split')await moveItemsDialog(order,action==='merge',async value=>{order=value;tableId=value.tableId;mode='DineIn';history.replaceState(null,'','#pos?order='+value.id);await load();render();});
      else if (action === 'start') await start();
      else if (action === 'jump-order') { const open=host.classList.toggle('order-open');const shortcut=host.querySelector('.mobile-order-shortcut');shortcut.setAttribute('aria-expanded',String(open));shortcut.querySelector('span').textContent=open?'Đóng đơn':'Xem đơn'; }
      else if (action === 'refresh') { await load(true); render(); toast('Đã cập nhật dữ liệu mới nhất.'); }
      else if (action === 'reload-order') { await load(); render(); }
      else if (action === 'new-takeaway' || action === 'new-order') { order = null; tableId = null; await load(); render(); }
      else if (action === 'open-takeaway') { order = await api(`/api/orders/${id}`); tableId = null; render(); }
      else if(['preparing','done','deliver'].includes(action)){const status=({preparing:'Preparing',done:'Done',deliver:'Delivered'})[action];order=await write(`/api/orders/${order.id}/items/${id}/preparation`,'PUT',{expectedOrderVersion:order.version,status});render();toast('Đã cập nhật trạng thái món.');}
      else if(action==='submit'){order=await write(`/api/orders/${order.id}/submit`,'POST',{expectedOrderVersion:order.version});await load();render();toast('Đã gửi món và ghi nhận xuất nguyên liệu theo công thức.');}
      else if(action==='proforma')await showProforma(order.id,ctx.user,async value=>{order=value;await load();render();});
      else if (action === 'remove') {
        const item = order.items.find(i => i.id === id), orderId = order.id, version = order.version;
        showModal('Bỏ món khỏi đơn?', `<p>Bỏ <strong>${esc(item.name)}</strong> (×${item.quantity}) khỏi đơn đang phục vụ?</p>`, async () => {
          await write(`/api/orders/${orderId}/items/${id}?expectedOrderVersion=${version}`, 'DELETE'); await load(); render(); toast('Đã bỏ món khỏi đơn.');
        }, { submit: 'Xác nhận bỏ món' });
      }
      else if (action === 'transfer') {
        const available = tables.filter(t => t.isActive && t.status === 'Empty' && t.id !== tableId);
        if (!available.length) throw new Error('Chưa có bàn trống để chuyển.');
        const orderId = order.id, version = order.version;
        showModal('Chuyển bàn phục vụ', `<label class="field">Bàn mới<select name="tableId" required>${available.map(t => `<option value="${t.id}">${esc(t.name)}</option>`).join('')}</select></label>`, async data => {
          order = await write(`/api/orders/${orderId}/transfer`, 'POST', { tableId: Number(data.tableId), expectedOrderVersion: version }); tableId = order.tableId; await load(); render(); toast('Đã chuyển bàn.');
        }, { submit: 'Chuyển bàn' });
      }
      else if (action === 'pay') await payment();
      else if (action === 'receipt') await showReceipt(order.id, ctx.user);
    } catch (e) { ctx.error(e); }
    finally { busy = false; button.disabled = false; }
  };
  render();
  if(initialId>0 && matchMedia('(max-width:720px)').matches){host.classList.add('order-open');host.querySelector('.mobile-order-shortcut span').textContent='Đóng đơn';}
  const poll=async()=>{if(!ctx.isCurrent())return;try{if(order&&!document.querySelector('dialog[open]')){const fresh=await api('/api/orders/'+order.id);if(fresh.version!==order.version){order=fresh;await load();render();}}}catch{}if(ctx.isCurrent())setTimeout(poll,2000);};setTimeout(poll,2000);

}
