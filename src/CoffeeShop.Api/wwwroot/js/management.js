import { api, allProducts } from './api.js?v=20261208.6';
import {roleLabels} from './permissions.js?v=20261208.6';
import { esc, icon, money, empty, showModal, field, toast } from './ui.js?v=20261208.6';

const definitions = {
  products: { title: 'Thực đơn', eyebrow: 'NHỮNG HƯƠNG VỊ QUEN THUỘC', sub: 'Chăm chút thực đơn, sẵn sàng cho từng lượt khách.', add: 'Thêm món', singular: 'món' },
  categories: { title: 'Danh mục món', eyebrow: 'SẮP XẾP THẬT GỌN GÀNG', sub: 'Nhóm các hương vị để tìm món dễ dàng hơn.', add: 'Thêm danh mục', singular: 'danh mục' },
  tables: { title: 'Quản lý bàn', eyebrow: 'CHUẨN BỊ CHO MỖI LƯỢT KHÁCH', sub: 'Sắp xếp không gian và theo dõi trạng thái từng bàn.', add: 'Thêm bàn', singular: 'bàn' },
  users: { title: 'Đội ngũ của Mộc', eyebrow: 'CÙNG NHAU PHỤC VỤ TỐT HƠN', sub: 'Quản lý tài khoản và quyền truy cập của nhân viên.', add: 'Thêm nhân viên', singular: 'nhân viên' }
};
export async function mountManagement(ctx, type) {
  const { host } = ctx, def = definitions[type];
  let rows = [], categories = [], areas = [], search = '', activeFilter = '', busy = false;
  const endpoint = `/api/${type}`;
  async function load() {
    if (type === 'products') [rows, categories] = await Promise.all([allProducts(), api('/api/categories')]);
    else if(type === 'tables') [rows,areas]=await Promise.all([api(endpoint),api('/api/areas')]);
    else rows = await api(endpoint);
  }
  const filtered = () => rows.filter(r => `${r.name || r.fullName} ${r.code || r.userName || ''}`.toLocaleLowerCase('vi').includes(search.toLocaleLowerCase('vi')) && (!activeFilter || r.isActive === (activeFilter === 'active')));
  function toggle(action, id, on, label, disabled = false) {
    return `<button class="toggle ${on ? 'on' : ''}" role="switch" aria-checked="${on}" aria-label="${esc(label)}" data-action="${action}" data-id="${esc(id)}" ${disabled ? 'disabled' : ''}>${on ? 'Bật' : 'Tắt'}</button>`;
  }
  const edit = row => `<button class="icon-btn" data-action="edit" data-id="${esc(row.id)}" title="Chỉnh sửa" aria-label="Sửa ${esc(row.name || row.fullName)}">${icon('edit')}</button>`;
  function rowsHtml() {
    const list = filtered();
    if (!list.length) return `<tr><td colspan="7">${empty('Chưa tìm thấy dữ liệu', 'Thử thay đổi từ khóa hoặc bộ lọc.', 'search')}</td></tr>`;
    return list.map(r => {
      if (type === 'products') return `<tr><td class="name-cell"><div class="product-name-photo"><img class="product-photo product-thumb" src="${esc(r.imagePath||'/images/product-default.svg')}" alt="${esc(r.name)}" loading="lazy"><div>${esc(r.name)}<span class="cell-sub">${esc(r.description || '')}</span></div></div></td><td>${esc(categories.find(c => c.id === r.categoryId)?.name || '—')}</td><td><strong>${money(r.price)}</strong></td><td>${toggle('availability', r.id, r.isAvailable, `Khả dụng của ${r.name}`, !r.isActive || !ctx.can('prepare'))}</td>${ctx.admin ? `<td>${toggle('active', r.id, r.isActive, `Hoạt động của ${r.name}`)}</td><td>${edit(r)}<button class="btn secondary small" data-action="photo" data-id="${r.id}" aria-label="Ảnh ${esc(r.name)}">Ảnh</button></td>` : ''}</tr>`;
      if (type === 'categories') return `<tr><td class="muted">${String(r.id).padStart(2, '0')}</td><td class="name-cell">${esc(r.name)}</td><td>${toggle('active', r.id, r.isActive, `Hoạt động của ${r.name}`)}</td><td>${edit(r)}</td></tr>`;
      if (type === 'tables') return `<tr><td><strong>${esc(r.code)}</strong></td><td class="name-cell">${esc(r.name)}</td><td>${esc(r.areaName||'—')}</td><td><span class="badge ${!!r.openOrderId ? 'amber' : 'green'}">${r.status==='Proforma'?'Đã tạm tính':r.openOrderId?'Có khách':'Còn trống'}</span></td><td>${toggle('active', r.id, r.isActive, `Hoạt động của ${r.name}`, !!r.openOrderId)}</td><td><div class="row-actions">${edit(r)}${r.openOrderId ? `<button class="btn secondary small" data-action="open-order" data-id="${r.openOrderId}">Xem đơn${icon('arrow')}</button>` : ''}</div></td></tr>`;
      return `<tr><td class="name-cell">${esc(r.fullName)}<span class="cell-sub">${esc(roleLabels[r.role || r.roles?.[0] || 'Staff'])}</span></td><td>${esc(r.userName)}</td><td>${toggle('active', r.id, r.isActive, `Truy cập của ${r.fullName}`)}</td><td><div class="row-actions">${edit(r)}<button class="btn secondary small" data-action="password" data-id="${esc(r.id)}">${icon('lock')}Đặt lại mật khẩu</button></div></td></tr>`;
    }).join('');
  }
  function render() {
    if (!ctx.isCurrent()) return;
    const total = rows.length, active = rows.filter(r => r.isActive).length;
    const thirdCount = type === 'tables' ? rows.filter(r => r.isActive && !!r.openOrderId).length : type === 'products' ? rows.filter(r => r.isActive && r.isAvailable).length : total - active;
    const thirdLabel = type === 'tables' ? 'Bàn đang có khách' : type === 'products' ? 'Món sẵn sàng bán' : 'Đã ngừng hoạt động';
    const headers = type === 'products' ? ['MÓN TRONG THỰC ĐƠN', 'DANH MỤC', 'GIÁ BÁN', 'KHẢ DỤNG', ...(ctx.admin ? ['HOẠT ĐỘNG', ''] : [])]
      : type === 'categories' ? ['STT', 'TÊN DANH MỤC', 'HOẠT ĐỘNG', ''] : type === 'tables' ? ['MÃ BÀN', 'TÊN BÀN', 'KHU VỰC', 'TRẠNG THÁI', 'HOẠT ĐỘNG', ''] : ['NHÂN VIÊN', 'TÊN ĐĂNG NHẬP', 'TRUY CẬP', ''];
    host.innerHTML = `${ctx.heading(def.eyebrow, def.title, def.sub, `<button class="btn secondary" data-action="refresh" title="Làm mới">${icon('refresh')}</button>${ctx.admin ? `<button class="btn primary" data-action="create">${icon('plus')}${def.add}</button>` : ''}`)}<div class="stats-row"><div class="stat"><div class="stat-icon">${icon(type === 'users' ? 'users' : type === 'tables' ? 'table' : 'menu')}</div><div><strong>${total}</strong><small>Tổng ${def.singular}</small></div></div><div class="stat"><div class="stat-icon">${icon('check')}</div><div><strong>${active}</strong><small>Đang hoạt động</small></div></div><div class="stat"><div class="stat-icon">${icon(type === 'products' ? 'cup' : type === 'tables' ? 'users' : 'clock')}</div><div><strong>${thirdCount}</strong><small>${thirdLabel}</small></div></div></div>${type === 'users' ? `` : type === 'products' && !ctx.admin ? `` : ''}<section class="panel"><div class="toolbar"><div class="toolbar-left"><label class="search-wrap">${icon('search')}<span class="sr-only">Tìm ${def.singular}</span><input id="management-search" type="search" value="${esc(search)}" placeholder="Tìm ${def.singular}…" maxlength="100"></label><label><span class="sr-only">Lọc hoạt động</span><select class="select" id="management-filter"><option value="">Tất cả hoạt động</option><option value="active" ${activeFilter === 'active' ? 'selected' : ''}>Đang hoạt động</option><option value="inactive" ${activeFilter === 'inactive' ? 'selected' : ''}>Đã ngừng</option></select></label></div><span class="count-label" id="result-count">${filtered().length} ${def.singular}</span></div><div class="table-scroll"><table class="data-table"><thead><tr>${headers.map(h => `<th>${h}</th>`).join('')}</tr></thead><tbody id="management-rows">${rowsHtml()}</tbody></table></div></section>`;
  }
  function updateRows() { host.querySelector('#management-rows').innerHTML = rowsHtml(); host.querySelector('#result-count').textContent = `${filtered().length} ${def.singular}`; }
  function form(row) {
    if (!ctx.admin) return;
    let content;
    if (type === 'products') {
      const available = categories.filter(c => c.isActive);
      if (!available.length) throw new Error('Cần có danh mục hoạt động trước khi thêm hoặc sửa món.');
      content = `${field('Tên món', 'name', row?.name || '', 'maxlength="100" required')}<div class="form-grid"><label class="field">Danh mục<select name="categoryId" required><option value="">Chọn danh mục</option>${available.map(c => `<option value="${c.id}" ${row?.categoryId === c.id ? 'selected' : ''}>${esc(c.name)}</option>`).join('')}</select></label>${field('Giá bán (đồng)', 'price', row?.price ?? '', 'type="number" min="1" max="999999999999999" step="1" required')}</div><label class="field">Mô tả <span class="muted">(không bắt buộc)</span><textarea name="description" maxlength="1000" placeholder="Giới thiệu ngắn về món…">${esc(row?.description || '')}</textarea></label>`;
    } else if (type === 'categories') content = field('Tên danh mục', 'name', row?.name || '', 'maxlength="100" required');
    else if (type === 'tables') content = `${field('Mã bàn', 'code', row?.code || '', 'maxlength="20" placeholder="Ví dụ: B11" required')}${field('Tên bàn', 'name', row?.name || '', 'maxlength="50" placeholder="Ví dụ: Bàn 11" required')}`;
    else content = `${!row ? field('Tên đăng nhập', 'userName', '', 'maxlength="100" autocomplete="off" pattern="[a-zA-Z0-9._@+\\-]+" title="Dùng chữ không dấu, số và các ký tự . _ @ + -" required') : ''}${field('Họ và tên', 'fullName', row?.fullName || '', 'maxlength="100" required')}${!row ? field('Mật khẩu ban đầu', 'password', '', 'type="password" minlength="8" autocomplete="new-password" required') + '' : ''}`;
    if(type==='tables') content+=`<label class="field">Khu vực<select name="areaId" required><option value="">Chọn khu vực</option>${areas.filter(a=>a.isActive).map(a=>`<option value="${a.id}" ${row?.areaId===a.id?'selected':''}>${esc(a.name)}</option>`).join('')}</select></label>`;
    if(type==='users') content+=`<label class="field">Nhiệm vụ<select name="role">${['Staff','Cashier','Server','Barista'].map(role=>`<option value="${role}" ${(row?.role||row?.roles?.[0]||'Staff')===role?'selected':''}>${roleLabels[role]}</option>`).join('')}</select></label>`;
    if(type==='products') content+=`<label class="check-field"><input type="checkbox" name="requiresPreparation" ${(row?.requiresPreparation??true)?'checked':''}>Cần pha chế trước khi giao</label>`;
    const dialog=showModal(`${row ? 'Chỉnh sửa' : 'Thêm'} ${def.singular}`, content, async data => {
      const payload = { ...data }; Object.keys(payload).forEach(key => payload[key] = payload[key].trim());
      // Passwords are passed exactly as entered, including intentional spaces.
      if (type === 'users' && data.password !== undefined) payload.password = data.password;
      if (type === 'products') { payload.categoryId = Number(data.categoryId); payload.price = Number(data.price); payload.requiresPreparation=!!data.requiresPreparation; }
      if(type==='tables') payload.areaId=Number(data.areaId);
      await api(endpoint + (row ? `/${row.id}` : ''), { method: row ? 'PUT' : 'POST', body: payload });
      await load(); render(); toast(`Đã ${row ? 'cập nhật' : 'thêm'} ${def.singular}.`);
    }, { submit: row ? 'Lưu thay đổi' : def.add });
    if(type==='products')dialog.querySelector('[name=categoryId]').onchange=e=>{if(categories.find(c=>c.id===Number(e.target.value))?.name==='Món thêm')dialog.querySelector('[name=requiresPreparation]').checked=false;};
  }
  function photo(row){
    const d=showModal('Ảnh món '+row.name,`<img class="product-photo product-image-preview" id="product-image-preview" src="${esc(row.imagePath||'/images/product-default.svg')}" alt="${esc(row.name)}"><label class="field">Ảnh PNG / JPEG / WebP (tối đa 5 MB)<input type="file" name="file" accept="image/png,image/jpeg,image/webp" required></label>${row.imagePath?'<button type="button" class="btn ghost" id="remove-product-image">Dùng ảnh mặc định</button>':''}`,async(data,form)=>{
      const file=form.querySelector('[name=file]').files[0];if(!file)throw new Error('Chọn ảnh món.');const body=new FormData();body.append('file',file);await api('/api/products/'+row.id+'/image',{method:'POST',body});await load();render();toast('Đã cập nhật ảnh món.');
    },{submit:'Lưu ảnh'});
    let preview=null;d.querySelector('[name=file]').onchange=e=>{if(preview)URL.revokeObjectURL(preview);const f=e.target.files[0];if(f){preview=URL.createObjectURL(f);d.querySelector('#product-image-preview').src=preview;}};
    d.querySelector('#remove-product-image')?.addEventListener('click',async e=>{e.currentTarget.disabled=true;try{await api('/api/products/'+row.id+'/image',{method:'DELETE'});d.close();await load();render();toast('Đã dùng ảnh mặc định.');}catch(e){ctx.error(e);}});
    d.addEventListener('close',()=>{if(preview)URL.revokeObjectURL(preview);},{once:true});
  }
  host.oninput = event => { if (event.target.id === 'management-search') { search = event.target.value; updateRows(); } };
  host.onchange = event => { if (event.target.id === 'management-filter') { activeFilter = event.target.value; updateRows(); } };
  host.onclick = async event => {
    const button = event.target.closest('[data-action]'); if (!button || button.disabled || busy) return;
    const action = button.dataset.action, row = rows.find(r => String(r.id) === button.dataset.id);
    busy = true; button.disabled = true;
    try {
      if (action === 'create') form();
      else if (action === 'edit') form(row);
      else if(action==='photo'&&ctx.admin)photo(row);
      else if (action === 'refresh') { await load(); render(); toast('Đã tải dữ liệu mới nhất.'); }
      else if (action === 'open-order') location.hash = `pos?order=${button.dataset.id}`;
      else if (action === 'availability') {
        await api(`${endpoint}/${row.id}/availability`, { method: 'PUT', body: { isAvailable: !row.isAvailable } });
        await load(); render(); toast('Đã cập nhật khả dụng của món.');
      } else if (action === 'active') {
        const save = async () => { await api(`${endpoint}/${row.id}/active`, { method: 'PUT', body: { isActive: !row.isActive } }); await load(); render(); toast('Đã cập nhật trạng thái hoạt động.'); };
        if (type === 'users') showModal(row.isActive ? 'Khóa tài khoản nhân viên?' : 'Mở lại tài khoản?', `<p>${row.isActive ? 'Khóa quyền truy cập của' : 'Cho phép truy cập trở lại với'} <strong>${esc(row.fullName)}</strong>?</p>`, save, { submit: row.isActive ? 'Khóa truy cập' : 'Mở truy cập' });
        else await save();
      } else if (action === 'password') showModal('Đặt lại mật khẩu nhân viên', `${field('Mật khẩu mới', 'newPassword', '', 'type="password" minlength="8" autocomplete="new-password" required')}${field('Nhập lại mật khẩu mới', 'confirmPassword', '', 'type="password" minlength="8" autocomplete="new-password" required')}`, async data => {
        if (data.newPassword !== data.confirmPassword) throw new Error('Hai mật khẩu mới chưa khớp.');
        await api(`${endpoint}/${row.id}/password`, { method: 'PUT', body: { newPassword: data.newPassword } }); toast('Đã đặt lại mật khẩu nhân viên.');
      });
    } catch (e) { ctx.error(e); }
    finally { busy = false; button.disabled = false; }
  };
  await load(); render();
}
