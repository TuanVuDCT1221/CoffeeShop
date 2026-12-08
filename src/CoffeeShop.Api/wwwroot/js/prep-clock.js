import {esc} from './ui.js?v=20261208.6';
export const timeMs=value=>value?Date.parse(/[zZ]|[+-]\d\d:\d\d$/.test(value)?value:value+'Z'):NaN;
export function elapsedText(milliseconds){const seconds=Math.max(0,Math.floor(milliseconds/1000));return `${Math.floor(seconds/60)} phút ${String(seconds%60).padStart(2,'0')} giây`;}
export function kitchenClock(item,now=Date.now()){
  const sent=timeMs(item.sentAt||item.createdAt),started=timeMs(item.startedAt),completed=timeMs(item.completedAt);
  if(Number.isFinite(started)&&Number.isFinite(completed))return {level:'done',text:'Hoàn tất trong '+elapsedText(completed-started)};
  if(item.preparationStatus==='Preparing'&&Number.isFinite(started))return {level:now-started>300000?'late':'working',text:'Đang làm '+elapsedText(now-started)};
  if(item.preparationStatus==='Pending'&&Number.isFinite(sent))return {level:now-sent>60000?'waiting':'normal',text:'Chờ bắt đầu '+elapsedText(now-sent)};
  return {level:'normal',text:''};
}
export function itemTimingHtml(item){
  if(!item.startedAt || !item.completedAt)return '';
  const value=kitchenClock(item);
  return `<span class="item-preparation-time ${value.level==='done'?'completed-time':''}">${esc(value.text)}</span>`;
}
