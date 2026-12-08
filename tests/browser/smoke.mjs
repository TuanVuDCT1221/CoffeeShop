// Mock checks for recovery paths. Full business flow is checked by run-e2e.ps1.
import {createRequire} from 'node:module';
import assert from 'node:assert/strict';
import {mkdir} from 'node:fs/promises';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const require=createRequire(import.meta.url),{chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../..');await mkdir(path.join(root,'tmp/ui'),{recursive:true});
const browser=await chromium.launch({channel:'chrome',headless:true}),page=await browser.newPage({viewport:{width:390,height:844}});
let occupied=false,expired=false,createCount=0,payCount=0;
const user={id:'staff',userName:'staff',fullName:'Nhân viên thử nghiệm',roles:['Staff']};
const product={id:1,name:'Khăn lạnh',categoryId:1,price:2000,isActive:true,isAvailable:true,requiresPreparation:false};
const order={id:1,code:'CFMOCK000001',orderType:'DineIn',tableId:1,tableName:'Bàn 1',status:'Open',createdById:'staff',createdAt:new Date().toISOString(),version:3,proformaPrintedAt:null,items:[{id:1,productId:1,name:'Khăn lạnh',unitPrice:2000,quantity:1,note:'<script>alert(1)</script>',preparationStatus:'Delivered',lineTotal:2000}],total:2000,payment:null};
const errors=[];page.on('pageerror',e=>errors.push(e.message));
const send=(r,data,status=200)=>r.fulfill({status,contentType:'application/json',body:JSON.stringify(data)});
await page.route('**/api/**',async r=>{const q=r.request(),u=new URL(q.url()),p=u.pathname,d=q.postDataJSON();
  if(expired)return send(r,{title:'Phiên đã hết hạn'},401);
  if(p==='/api/auth/login')return d.password==='wrong'?send(r,{title:'Thông tin đăng nhập không hợp lệ'},401):send(r,{accessToken:'mock-token',user});
  if(p==='/api/notifications')return send(r,{unreadCount:0,items:[]});
  if(p==='/api/tables')return send(r,[{id:1,code:'B01',name:'Bàn 1',areaId:1,areaName:'Tầng trệt',isActive:true,status:occupied&&order.status==='Open'?'Occupied':'Empty',openOrderId:occupied&&order.status==='Open'?1:null}]);
  if(p==='/api/areas')return send(r,[{id:1,name:'Tầng trệt',isActive:true}]);
  if(p==='/api/categories')return send(r,[{id:1,name:'Món thêm',isActive:true}]);
  if(p==='/api/products')return send(r,{items:[product],totalCount:1,page:1,pageSize:100});
  if(p==='/api/orders'&&q.method()==='GET')return send(r,{items:occupied&&order.status==='Open'?[order]:[],totalCount:occupied&&order.status==='Open'?1:0,page:1,pageSize:100});
  if(p==='/api/orders'&&q.method()==='POST'){createCount++;occupied=true;return send(r,{title:'Bàn vừa có đơn khác',code:'TABLE_OCCUPIED'},409);}
  if(p==='/api/orders/1'||p==='/api/orders/1/receipt')return send(r,order);
  if(p==='/api/orders/1/payment'){payCount++;assert.equal(d.expectedOrderVersion,3);assert.equal(d.amount,undefined);order.version++;order.status='Paid';order.payment={amount:2000,method:d.method,cashReceived:d.cashReceived,changeAmount:d.cashReceived-2000,paidById:'staff',paidAt:new Date().toISOString()};return r.abort('failed');}
  if(p==='/api/settings/payment')return send(r,{id:1,bankName:'',accountNumber:'',accountName:'',qrImagePath:null});
  if(p==='/api/shifts/current')return send(r,{id:1});
  return send(r,{title:'Unexpected mock request '+p},500);
});
try{
  await page.goto(process.env.COFFEESHOP_URL||'http://localhost:5207');
  await page.locator('#username').fill('staff');await page.locator('#password').fill('wrong');await page.getByRole('button',{name:'Đăng nhập',exact:true}).click();await page.locator('#login-error').waitFor({state:'visible'});
  await page.locator('#password').fill('Test12345');await page.getByRole('button',{name:'Đăng nhập',exact:true}).click();await page.getByRole('heading',{name:'Không gian bán hàng',exact:true}).waitFor();
  assert.equal(await page.locator('[data-route=users]').count(),0);assert.equal(await page.locator('[data-route=reports]').count(),0);
  await page.getByRole('button',{name:'Bàn 1, trống',exact:true}).click();await page.locator('.mobile-order-shortcut').click();await page.getByRole('button',{name:'Mở đơn mới',exact:true}).click();
  await page.locator('.order-panel').getByText('Khăn lạnh',{exact:false}).first().waitFor();assert.equal(createCount,1);assert.equal(await page.locator('.order-line-note script').count(),0);
  await page.getByRole('button',{name:'Thanh toán',exact:true}).click();await page.locator('dialog [name=cashReceived]').fill('5000');await page.getByRole('button',{name:'Xác nhận thanh toán',exact:true}).click();
  await page.getByRole('heading',{name:'Hóa đơn',exact:true}).waitFor();assert.equal(payCount,1,'Do not retry payment after losing the response');
  await page.evaluate(()=>{window.print=()=>{window.__printed=true;};});await page.getByRole('button',{name:'In hóa đơn',exact:true}).click();assert.equal(await page.evaluate(()=>window.__printed),undefined);await page.getByRole('status').filter({hasText:'Đã in hóa đơn.'}).waitFor();
  await page.locator('dialog [data-close]').first().click();await page.locator('.mobile-order-shortcut').click();expired=true;await page.getByRole('button',{name:'Làm mới',exact:true}).click();await page.locator('#username').waitFor();assert.deepEqual(errors,[]);
  console.log('PASS mocked browser recovery: invalid login, Staff boundaries, occupied-table conflict, escaped notes, lost payment response without retry, print acknowledgement without native print and expired session.');
}catch(error){await page.screenshot({path:path.join(root,'tmp/ui/mock-failure.png'),fullPage:true});throw error;}finally{await browser.close();}
