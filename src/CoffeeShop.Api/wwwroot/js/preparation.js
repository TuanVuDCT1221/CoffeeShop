import {api} from './api.js?v=20261208.6';
import {esc,icon,dateTime,shortCode,badge,empty,toast} from './ui.js?v=20261208.6';
import {showDetail} from './receipt.js?v=20261208.6';
import {kitchenClock,timeMs} from './prep-clock.js?v=20261208.6';
export async function mountPreparation(ctx){
  const {host}=ctx;let items=[],tables=[],busy=false,offset=0;
  async function load(){[items,tables]=await Promise.all([api('/api/preparation/items'),api('/api/tables')]);if(items[0]?.serverTime)offset=timeMs(items[0].serverTime)-Date.now();}
  const next=i=>i.cancellationPending?null:i.preparationStatus==='Pending'?'Preparing':i.preparationStatus==='Preparing'?'Done':null;
  function updateClocks(){
    if(!ctx.isCurrent())return;
    for(const row of host.querySelectorAll('[data-prep-item]')){
      const item=items.find(i=>i.itemId===Number(row.dataset.prepItem));if(!item)continue;
      const clock=kitchenClock(item,Date.now()+offset);row.classList.toggle('prep-waiting',clock.level==='waiting');row.classList.toggle('prep-late',clock.level==='late');row.classList.toggle('prep-completed',clock.level==='done');row.querySelector('.kitchen-clock').textContent=clock.text;
    }
    for(const card of host.querySelectorAll('.prep-card')){card.classList.toggle('prep-card-late',!!card.querySelector('.prep-late'));card.classList.toggle('prep-card-waiting',!card.querySelector('.prep-late')&&!!card.querySelector('.prep-waiting'));}
  }
  function render(){
    if(!ctx.isCurrent())return;const groups=new Map();items.forEach(i=>{if(!groups.has(i.orderId))groups.set(i.orderId,[]);groups.get(i.orderId).push(i);});
    host.innerHTML=ctx.heading('','Góc pha chế','',`<button class="btn secondary" data-action="refresh">${icon('refresh')}Làm mới</button><button class="btn primary" data-action="cancellations">Duyệt hủy</button>`)+`<div class="stats-row"><div class="stat"><strong>${items.filter(i=>i.preparationStatus==='Pending').length}</strong><small>Chờ bắt đầu</small></div><div class="stat"><strong>${items.filter(i=>i.preparationStatus==='Preparing').length}</strong><small>Đang pha chế</small></div><div class="stat"><strong>${items.filter(i=>i.preparationStatus==='Done').length}</strong><small>Hoàn tất / chờ giao</small></div></div>`+(groups.size?`<div class="prep-grid">${[...groups.values()].map(lines=>{const first=lines[0],table=tables.find(t=>t.id===first.tableId);return `<article class="prep-card"><header class="prep-card-header"><div><h3>${esc(first.orderType==='Takeaway'?'Mang đi':table?.name||'Tại bàn')}</h3><small>${shortCode(first.orderCode)} · ${dateTime(first.sentAt||first.createdAt)}</small>${first.orderPreparationMinutes!=null?`<p class="completed-time">Đơn hoàn tất trong ${Number(first.orderPreparationMinutes).toLocaleString('vi-VN',{maximumFractionDigits:2})} phút</p>`:''}</div><button class="icon-btn" data-action="view" data-id="${first.orderId}" aria-label="Xem đơn ${shortCode(first.orderCode)}">${icon('receipt')}</button></header>${lines.map(i=>{const target=next(i),label=target==='Preparing'?'Bắt đầu':'Hoàn tất';return `<div class="prep-item" data-prep-item="${i.itemId}"><div><div><span class="prep-qty">${i.quantity}</span><h4>${esc(i.name)}</h4></div>${i.note?`<p>${esc(i.note)}</p>`:''}${badge(i.preparationStatus)}<p class="kitchen-clock" aria-live="off"></p>${i.cancellationPending?'<span class="badge amber">Chờ duyệt hủy</span>':''}</div>${target?`<button class="btn secondary" data-action="advance" data-id="${i.itemId}" aria-label="${label} ${esc(i.name)} của ${esc(table?.name||'đơn mang đi')}">${label}</button>`:''}</div>`;}).join('')}</article>`;}).join('')}</div>`:`<div class="panel">${empty('Không có món đang chờ','','check')}</div>`);updateClocks();
  }
  host.onclick=async event=>{const button=event.target.closest('[data-action]');if(!button||button.disabled||busy)return;busy=true;button.disabled=true;
    try{if(button.dataset.action==='advance'){const item=items.find(i=>i.itemId===Number(button.dataset.id));await api(`/api/orders/${item.orderId}/items/${item.itemId}/preparation`,{method:'PUT',body:{expectedOrderVersion:item.orderVersion,status:next(item)}});await load();render();toast('Đã cập nhật trạng thái món.');}
      else if(button.dataset.action==='cancellations')location.hash='cancellations';
      else if(button.dataset.action==='view'){const order=await api('/api/orders/'+button.dataset.id);if(ctx.isCurrent())showDetail(order,{context:ctx});}
      else{await load();render();}}
    catch(e){if(e.status===409){await load().catch(()=>{});render();}ctx.error(e);}finally{busy=false;button.disabled=false;}
  };
  await load();render();
  const tick=()=>{if(!ctx.isCurrent())return;updateClocks();setTimeout(tick,1000);};setTimeout(tick,1000);
  const poll=async()=>{if(!ctx.isCurrent())return;try{if(!busy&&!document.querySelector('dialog[open]')){await load();render();}}catch{}if(ctx.isCurrent())setTimeout(poll,5000);};setTimeout(poll,5000);
}
