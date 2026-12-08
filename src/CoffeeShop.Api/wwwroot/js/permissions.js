export const roleLabels = { Admin:'Quản lý',Staff:'Nhân viên',Cashier:'Thu ngân',Server:'Phục vụ',Barista:'Pha chế' };
export const roleLabel = user => user.roles.map(r=>roleLabels[r]||r).join(', ');
export function can(user, task) {
  if(user.roles.includes('Admin'))return true;
  const allowed={cancel:['Staff','Server','Cashier'],serve:['Staff','Server','Cashier'],prepare:['Barista'],cashier:['Staff','Cashier'],operate:['Staff','Server','Barista','Cashier']};
  return (allowed[task]||[]).some(r=>user.roles.includes(r));
}
export function allowedRoute(user,route){
  if(['pos'].includes(route))return can(user,'serve')||can(user,'cashier');
  if(route==='preparation')return can(user,'prepare');
  if(route==='cancellations')return can(user,'operate');
  if(route==='shifts')return can(user,'cashier');
  if(['products','orders'].includes(route))return can(user,'operate');
  return user.roles.includes('Admin');
}
