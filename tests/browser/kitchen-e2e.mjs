import {createRequire} from 'node:module';
import {readFile,mkdir,writeFile} from 'node:fs/promises';
import {fileURLToPath} from 'node:url';
import path from 'node:path';
import assert from 'node:assert/strict';
import {spawnSync} from 'node:child_process';
if(!/^coffee_shop_browser_[a-f0-9]{32}$/.test(process.env.COFFEESHOP_TEST_DATABASE||''))throw new Error('Cần database test riêng từ run-e2e.ps1');
const require=createRequire(import.meta.url),{chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../..'),base=process.env.COFFEESHOP_URL;
const config=JSON.parse((await readFile(path.join(root,'src/CoffeeShop.Api/appsettings.Local.json'),'utf8')).replace(/^\uFEFF/,''));
const output=path.join(root,'tmp/kitchen-ui');await mkdir(output,{recursive:true});
const browser=await chromium.launch({channel:'chrome',headless:true}),manager=await browser.newPage({viewport:{width:1440,height:1000}}),cashier=await browser.newPage({viewport:{width:390,height:844}}),chef=await browser.newPage({viewport:{width:390,height:844}});
const errors=[];for(const p of [manager,cashier,chef])p.on('pageerror',e=>errors.push(e.message));
const dialog=p=>p.locator('dialog');
async function login(p,name,password,hash='pos',heading='Không gian bán hàng'){await p.goto(base+'/#'+hash);await p.locator('#username').fill(name);await p.locator('#password').fill(password);await p.getByRole('button',{name:'Đăng nhập',exact:true}).click();await p.getByRole('heading',{name:heading,exact:true}).waitFor();}
async function nav(p,route,heading){const link=p.locator(`[data-route="${route}"]`);if(!await link.isVisible())await p.locator('.mobile-nav-toggle').click();await link.click();await p.getByRole('heading',{name:heading,exact:true}).waitFor();}
async function close(p){await dialog(p).locator('[data-close]').first().click();}
async function openOrder(p,id,name){await p.evaluate(hash=>location.hash=hash,'pos?order='+id);await p.getByRole('heading',{name:'Không gian bán hàng',exact:true}).waitFor();await p.locator('.order-panel').getByRole('heading',{name,exact:true}).waitFor();}
async function submit(p,label){await dialog(p).getByRole('button',{name:label,exact:true}).click();await p.waitForFunction(()=>{const d=document.querySelector('dialog');return !d.open||!!d.querySelector('.form-error:not([hidden])')?.textContent;});if(await dialog(p).isVisible())throw new Error(await dialog(p).locator('.form-error').innerText());}
async function notification(p,text){await p.waitForFunction(()=>Number(document.querySelector('.notification-count')?.textContent)>0,{timeout:25000});await p.locator('#notifications').click();await dialog(p).locator('.notification-entry').filter({hasText:text}).first().click();await p.getByRole('heading',{name:'Chi tiết yêu cầu hủy',exact:true}).waitFor();}
let token;
async function request(url,method='GET',body){const r=await fetch(base+url,{method,headers:{Authorization:'Bearer '+token,'Content-Type':'application/json'},body:body===undefined?undefined:JSON.stringify(body)});assert.ok(r.ok,await r.clone().text());return r.status===204?null:r.json();}
try{
  token=(await (await fetch(base+'/api/auth/login',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({userName:'admin',password:config.Bootstrap.AdminPassword})})).json()).accessToken;
  for(const[userName,role]of [['cashier.ui','Cashier'],['chef.ui','Barista']])await request('/api/users','POST',{userName,fullName:userName,password:'Demo123456!',role});
  await login(manager,'admin',config.Bootstrap.AdminPassword);
  const scroll=await manager.evaluate(()=>{const t=document.querySelector('.table-grid'),m=document.querySelector('.product-grid');return {page:document.documentElement.scrollHeight,view:innerHeight,table:t.scrollHeight>t.clientHeight,menu:m.scrollHeight>m.clientHeight};});
  assert.ok(scroll.page<=scroll.view+1,JSON.stringify(scroll));assert.ok(scroll.table);assert.ok(scroll.menu);
  const rows=await manager.locator('.table-grid').evaluate(g=>({columns:getComputedStyle(g).gridTemplateColumns.split(' ').length,rows:new Set([...g.querySelectorAll('.table-tile')].slice(0,15).map(e=>Math.round(e.getBoundingClientRect().top))).size,height:g.clientHeight}));
  assert.equal(rows.columns,5);assert.equal(rows.rows,3);assert.ok(rows.height>=296);assert.ok(await manager.locator('.menu-section').evaluate(e=>e.clientHeight>=480));
  const grid=manager.locator('.table-grid');await grid.hover();await manager.mouse.wheel(0,600);await manager.waitForFunction(()=>document.querySelector('.table-grid').scrollTop>0);assert.equal(await manager.evaluate(()=>scrollY),0);
  const tableScroll=await grid.evaluate(e=>e.scrollTop);await manager.locator('.product-grid').hover();await manager.mouse.wheel(0,600);await manager.waitForFunction(()=>document.querySelector('.product-grid').scrollTop>0);assert.equal(await grid.evaluate(e=>e.scrollTop),tableScroll);assert.equal(await manager.evaluate(()=>scrollY),0);
  await manager.screenshot({path:path.join(output,'desktop-independent-scroll.png')});
  await nav(manager,'products','Thực đơn');await manager.getByRole('button',{name:'Ảnh Cà phê sữa',exact:true}).click();
  const imageFile=path.join(output,'upload-test.png');await writeFile(imageFile,Buffer.from('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jF1sAAAAASUVORK5CYII=','base64'));
  await dialog(manager).locator('[name=file]').setInputFiles(imageFile);await submit(manager,'Lưu ảnh');
  await nav(manager,'pos','Không gian bán hàng');assert.match(await manager.getByRole('button',{name:'Thêm Cà phê sữa',exact:true}).locator('img').getAttribute('src'),/^\/uploads\/products\//);
  assert.equal(await manager.getByRole('button',{name:'Thêm Cà phê đen',exact:true}).locator('img').getAttribute('src'),'/images/product-default.svg');
  const products=(await request('/api/products?pageSize=100')).items,coffee=products.find(p=>p.name==='Cà phê sữa'),towel=products.find(p=>p.name==='Khăn lạnh'),tea=products.find(p=>p.name==='Trà đào');
  const coffeeStock=async()=>(await request('/api/inventory/ingredients')).find(i=>i.name==='Cà phê rang xay').stockQuantity;
  async function timingOrder(tableId){let o=await request('/api/orders','POST',{orderType:'DineIn',tableId});o=await request(`/api/orders/${o.id}/items`,'POST',{productId:coffee.id,quantity:1,expectedOrderVersion:o.version});return request(`/api/orders/${o.id}/submit`,'POST',{expectedOrderVersion:o.version});}
  const yellow=await timingOrder(3);let red=await timingOrder(4);red=await request(`/api/orders/${red.id}/items/${red.items[0].id}/preparation`,'PUT',{status:'Preparing',expectedOrderVersion:red.version});
  const yellowId=yellow.items[0].id,redId=red.items[0].id;assert.ok(Number.isSafeInteger(yellowId)&&Number.isSafeInteger(redId));
  const aged=spawnSync('C:/Program Files/MySQL/MySQL Server 8.0/bin/mysql.exe',['--host=127.0.0.1','--user=root','--database='+process.env.COFFEESHOP_TEST_DATABASE,'--execute',`UPDATE OrderItems SET SentAt=UTC_TIMESTAMP(6)-INTERVAL 70 SECOND WHERE Id=${yellowId}; UPDATE OrderItems SET StartedAt=UTC_TIMESTAMP(6)-INTERVAL 310 SECOND WHERE Id=${redId};`],{encoding:'utf8'});assert.equal(aged.status,0,aged.stderr);
  const initial=await coffeeStock();let order=await request('/api/orders','POST',{orderType:'DineIn',tableId:1});
  async function add(productId,quantity=1){order=await request(`/api/orders/${order.id}/items`,'POST',{productId,quantity,expectedOrderVersion:order.version});}
  async function send(){order=await request(`/api/orders/${order.id}/submit`,'POST',{expectedOrderVersion:order.version});}
  await add(coffee.id,2);await add(towel.id);await send();
  await login(chef,'chef.ui','Demo123456!','preparation','Góc pha chế');
  await chef.locator(`[data-prep-item="${yellowId}"].prep-waiting`).waitFor();await chef.locator(`[data-prep-item="${redId}"].prep-late`).waitFor();
  assert.equal(await chef.getByRole('button',{name:/^Yêu cầu hủy Cà phê/}).count(),0);assert.equal(await chef.getByRole('button',{name:/^Đã giao /}).count(),0);
  await chef.screenshot({path:path.join(output,'kitchen-timing-alerts.png')});
  await chef.getByRole('button',{name:'Hoàn tất Cà phê sữa của Bàn 4',exact:true}).click();await chef.locator(`[data-prep-item="${redId}"].prep-completed`).waitFor();
  assert.match(await chef.locator(`[data-prep-item="${redId}"] .kitchen-clock`).innerText(),/Hoàn tất trong/);
  await openOrder(manager,red.id,'Bàn 4');assert.equal(await manager.getByRole('button',{name:/^Bắt đầu /}).count(),0);assert.equal(await manager.getByRole('button',{name:/^Hoàn tất Cà phê/}).count(),0);assert.match(await manager.locator('.item-preparation-time').innerText(),/Hoàn tất trong/);
  await login(cashier,'cashier.ui','Demo123456!','pos?order='+red.id);
  assert.equal(await cashier.locator('[data-route=preparation]').count(),0);assert.equal(await cashier.getByRole('button',{name:/^Bắt đầu /}).count(),0);
  await cashier.evaluate(()=>{window.__nativePrintCount=0;window.print=()=>window.__nativePrintCount++;});
  await cashier.getByRole('button',{name:'Tạm tính',exact:true}).click();await cashier.getByRole('button',{name:'In tạm tính',exact:true}).click();await cashier.getByRole('status').filter({hasText:'Đã in phiếu tạm tính.'}).waitFor();assert.equal(await cashier.evaluate(()=>window.__nativePrintCount),0);await close(cashier);
  await cashier.getByRole('button',{name:'Đã giao Cà phê sữa',exact:true}).click();await cashier.getByRole('button',{name:'Đã giao Cà phê sữa',exact:true}).waitFor({state:'hidden'});
  await nav(cashier,'shifts','Ca thu ngân');await cashier.getByRole('button',{name:'Mở ca',exact:true}).click();await dialog(cashier).locator('[name=openingCash]').fill('0');await submit(cashier,'Mở ca');
  await openOrder(cashier,red.id,'Bàn 4');await cashier.getByRole('button',{name:'Thanh toán',exact:true}).click();await dialog(cashier).locator('[name=cashReceived]').fill('30000');await cashier.getByRole('button',{name:'Xác nhận thanh toán',exact:true}).click();await cashier.getByRole('heading',{name:'Hóa đơn',exact:true}).waitFor();await cashier.getByRole('button',{name:'In hóa đơn',exact:true}).click();assert.equal(await cashier.evaluate(()=>window.__nativePrintCount),0);await close(cashier);
  await openOrder(cashier,order.id,'Bàn 1');
  await cashier.locator('.order-panel').getByRole('heading',{name:'Bàn 1',exact:true}).waitFor();
  await cashier.getByRole('button',{name:'Yêu cầu hủy Cà phê sữa',exact:true}).click();await dialog(cashier).locator('[name=reason]').fill('Khách muốn đổi cà phê');await submit(cashier,'Gửi yêu cầu hủy');
  await notification(chef,'Khách muốn đổi cà phê');await dialog(chef).locator('tbody').getByText('Cà phê sữa',{exact:false}).waitFor();
  await dialog(chef).getByRole('button',{name:'Từ chối hủy',exact:true}).click();await dialog(chef).locator('[name=reason]').fill('Bếp đề nghị khách giữ món');await submit(chef,'Xác nhận từ chối');
  await notification(cashier,'Bếp đề nghị khách giữ món');assert.match(await dialog(cashier).innerText(),/Đã từ chối/);assert.equal(await dialog(cashier).getByRole('button',{name:'Đồng ý hủy',exact:true}).count(),0);await close(cashier);
  assert.equal(await coffeeStock(),initial-40);
  await openOrder(cashier,order.id,'Bàn 1');await cashier.getByRole('button',{name:'Yêu cầu hủy',exact:true}).click();
  await dialog(cashier).locator('[name=itemIds]').first().waitFor();for(const input of await dialog(cashier).locator('[name=itemIds]').all())await input.check();await dialog(cashier).locator('[name=reason]').fill('Khách xác nhận bỏ hai món');await submit(cashier,'Gửi yêu cầu hủy');
  await notification(chef,'Khách xác nhận bỏ hai món');assert.equal(await dialog(chef).locator('tbody tr').count(),2);
  await dialog(chef).getByRole('button',{name:'Đồng ý hủy',exact:true}).click();await dialog(chef).locator('[name=reason]').fill('Bếp xác nhận hủy các món đã chọn');await submit(chef,'Xác nhận đồng ý');
  assert.equal(await coffeeStock(),initial);await notification(cashier,'Bếp xác nhận hủy các món đã chọn');await close(cashier);
  order=await request('/api/orders/'+order.id);assert.equal(order.total,0);assert.equal(order.items.filter(i=>i.preparationStatus==='Cancelled').length,2);
  await openOrder(cashier,order.id,'Bàn 1');assert.equal(await cashier.locator('.order-panel .order-audit').count(),0);assert.equal(await cashier.locator('.order-panel .order-line').count(),0);
  await add(coffee.id);await add(tea.id);await send();
  await nav(chef,'preparation','Góc pha chế');await chef.getByRole('button',{name:'Bắt đầu Cà phê sữa của Bàn 1',exact:true}).click();await chef.getByRole('button',{name:'Hoàn tất Cà phê sữa của Bàn 1',exact:true}).waitFor();
  await openOrder(cashier,order.id,'Bàn 1');await cashier.getByRole('button',{name:'Yêu cầu hủy',exact:true}).click();await dialog(cashier).locator('[name=wholeOrder]').check();await dialog(cashier).locator('[name=reason]').fill('Khách rời quán, hủy toàn bộ đơn');await submit(cashier,'Gửi yêu cầu hủy');
  await notification(chef,'Khách rời quán, hủy toàn bộ đơn');await chef.screenshot({path:path.join(output,'mobile-kitchen-request.png')});await dialog(chef).getByRole('button',{name:'Đồng ý hủy',exact:true}).click();await dialog(chef).locator('[name=reason]').fill('Đã dừng pha chế, xác nhận hủy đơn');await submit(chef,'Xác nhận đồng ý');
  await notification(cashier,'Đã dừng pha chế, xác nhận hủy đơn');await cashier.screenshot({path:path.join(output,'mobile-cashier-feedback.png')});await close(cashier);
  const cancelled=await request('/api/orders/'+order.id);assert.equal(cancelled.status,'Cancelled');assert.equal(await coffeeStock(),initial-20);assert.equal((await request('/api/tables')).find(t=>t.id===1).status,'Empty');
  await nav(manager,'cancellations','Yêu cầu hủy');assert.equal(await manager.locator('.data-table tbody tr').count(),3);await manager.screenshot({path:path.join(output,'manager-cancellation-history.png')});
  await nav(manager,'products','Thực đơn');await manager.getByRole('button',{name:'Ảnh Cà phê sữa',exact:true}).click();await dialog(manager).getByRole('button',{name:'Dùng ảnh mặc định',exact:true}).click();await dialog(manager).waitFor({state:'hidden'});
  await nav(cashier,'pos','Không gian bán hàng');assert.ok(await cashier.evaluate(()=>document.documentElement.scrollHeight<=innerHeight+1));
  await cashier.locator('.table-grid').hover();await cashier.mouse.wheel(0,400);await cashier.waitForFunction(()=>document.querySelector('.table-grid').scrollTop>0);assert.equal(await cashier.evaluate(()=>scrollY),0);
  await cashier.screenshot({path:path.join(output,'mobile-independent-scroll.png')});
  assert.deepEqual(errors,[]);console.log('PASS isolated MySQL + real UI: 3x5 tables and taller menu, current-order-only panel, acknowledgement-only printing, split serving/kitchen roles, yellow/red kitchen timers and completion durations, photos and two-person cancellation workflow.');
}catch(error){for(const[p,name]of [[manager,'manager'],[cashier,'cashier'],[chef,'chef']])await p.screenshot({path:path.join(output,'failure-'+name+'.png'),fullPage:true});throw error;}finally{await browser.close();}
