import {requestCancellationDialog,cancellationHistoryHtml} from './cancellations.js?v=20261208.6';
import {api} from './api.js?v=20261208.6';
import {esc,money,dateTime,showModal,field,toast} from './ui.js?v=20261208.6';

export function cancelItemDialog(order,item,ctx,onChanged){return requestCancellationDialog(order,[item.id],ctx,onChanged);}

export async function moveItemsDialog(order,merge,onChanged){
  const all=await api('/api/tables');
  const tables=all.filter(t=>t.isActive&&t.id!==order.tableId&&(!merge||t.openOrderId));
  if(!tables.length)throw new Error(merge?'Không có bàn đang phục vụ để gộp.':'Không có bàn khác để nhận món.');
  const targets=new Map();await Promise.all(tables.filter(t=>t.openOrderId).map(async t=>targets.set(t.id,await api('/api/orders/'+t.openOrderId))));
  const active=order.items.filter(i=>i.preparationStatus!=='Cancelled');
  if(!active.length)throw new Error('Đơn không có món để chuyển.');
  const dialog=showModal(merge?'Gộp bàn':'Tách món sang bàn',`<div class="detail-meta"><div><small>Bàn nguồn</small>${esc(order.tableName)}</div><div><small>Tổng tiền</small>${money(order.total)}</div></div><label class="field">Bàn nhận<select name="targetTableId" required>${tables.map(t=>`<option value="${t.id}">${esc(t.areaName||'')} · ${esc(t.name)}${t.openOrderId?' — Có khách':' — Trống'}</option>`).join('')}</select></label><div id="move-target-total" class="move-total"></div>${merge?'':`<div class="table-scroll"><table class="detail-lines split-lines"><thead><tr><th>Món</th><th>Hiện có</th><th>SL tách</th></tr></thead><tbody>${active.map(i=>`<tr><td>${esc(i.name)}<span class="cell-sub">${money(i.unitPrice)}</span></td><td>${i.quantity}</td><td><input type="number" data-move-item="${i.id}" aria-label="Số lượng tách ${esc(i.name)}" value="0" min="0" max="${i.quantity}" step="1" required></td></tr>`).join('')}</tbody></table></div>`}`,async(data,form)=>{
    const targetTableId=Number(data.targetTableId),target=targets.get(targetTableId);
    const body={targetTableId,expectedOrderVersion:order.version,expectedTargetOrderVersion:target?.version??null};
    if(!merge){body.items=[...form.querySelectorAll('[data-move-item]')].filter(e=>Number(e.value)>0).map(e=>({itemId:Number(e.dataset.moveItem),quantity:Number(e.value)}));if(!body.items.length)throw new Error('Chọn số lượng ít nhất một món.');}
    const result=await api(`/api/orders/${order.id}/${merge?'merge':'split'}`,{method:'POST',body});
    await onChanged(result);toast(merge?'Đã gộp bàn.':'Đã tách món sang bàn nhận.');
  },{submit:merge?'Xác nhận gộp bàn':'Tách món',wide:!merge});
  const select=dialog.querySelector('[name=targetTableId]');
  const update=()=>{const target=targets.get(Number(select.value));dialog.querySelector('#move-target-total').textContent=`Bàn nhận: ${money(target?.total||0)}${merge?' → Sau gộp: '+money((target?.total||0)+order.total):''}`;};select.onchange=update;update();
}

export function orderAuditHtml(order){
  const cancelled=order.items.filter(i=>i.preparationStatus==='Cancelled');
  const operations=order.operations||[];
  return cancellationHistoryHtml(order)+`${cancelled.length?`<section class="order-audit"><h3>Món đã hủy</h3>${cancelled.map(i=>`<div class="audit-entry"><strong>${esc(i.name)} × ${i.quantity}</strong><span>${esc(i.cancelReason)}</span><small>${esc(i.cancelledByName||'')} · ${dateTime(i.cancelledAt)} · ${i.stockReturned?'Đã hoàn nguyên liệu':'Không hoàn kho'}</small></div>`).join('')}</section>`:''}${operations.length?`<section class="order-audit"><h3>Lịch sử chuyển món</h3>${operations.map(op=>{let items=[];try{items=JSON.parse(op.detailsJson);}catch{}return `<div class="audit-entry"><strong>${op.type==='Merge'?'Gộp bàn':'Tách món'}: ${esc(op.sourceTable)} → ${esc(op.targetTable)}</strong><span>${items.map(i=>`${esc(i.name)} × ${i.quantity}`).join(', ')}</span><small>${esc(op.createdByName)} · ${dateTime(op.createdAt)}</small></div>`;}).join('')}</section>`:''}`;
}
