import { createRequire } from 'node:module';
import { readFile, mkdir } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import assert from 'node:assert/strict';
const require = createRequire(import.meta.url);
const { chromium } = require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const settings = JSON.parse((await readFile(path.join(root, 'src/CoffeeShop.Api/appsettings.Local.json'), 'utf8')).replace(/^\uFEFF/, ''));
const output = path.join(root, 'tmp/ui'); await mkdir(output, { recursive: true });
const browser = await chromium.launch({ channel: 'chrome', headless: true });
try {
  const page = await browser.newPage({ viewport: { width: 1440, height: 1000 } });
  const errors = []; page.on('pageerror', error => errors.push(error.message));
  await page.goto(process.env.COFFEESHOP_URL || 'http://localhost:5207');
  await page.locator('#username').fill('admin'); await page.locator('#password').fill(settings.Bootstrap.AdminPassword);
  await page.getByRole('button', { name: 'Đăng nhập', exact: true }).click();
  await page.getByRole('heading', { name: 'Không gian bán hàng', exact: true }).waitFor();
  assert.ok(await page.locator('.table-tile').count() >= 10);
  assert.ok(await page.locator('.product-card').count() >= 18);
  await page.screenshot({ path: path.join(output, 'pos-desktop.png') });
  for (const [route, heading] of [['preparation', 'Góc pha chế'], ['orders', 'Đơn hàng'], ['products', 'Thực đơn'], ['categories', 'Danh mục món'], ['tables', 'Quản lý bàn'], ['users', 'Đội ngũ của Mộc'], ['areas','Khu vực phục vụ'], ['shifts','Ca thu ngân'], ['ingredients','Kho nguyên liệu'], ['recipes','Công thức pha chế'], ['receipts','Nhập kho nguyên liệu'], ['stocktakes','Kiểm kê kho'], ['reports','Báo cáo hoạt động'], ['settings','Cấu hình chuyển khoản'],['cancellations','Yêu cầu hủy']]) {
    await page.locator(`[data-route="${route}"]`).click();
    await page.getByRole('heading', { name: heading, exact: true }).waitFor();
  }
  await page.locator('[data-route="products"]').click(); await page.getByRole('heading', { name: 'Thực đơn', exact: true }).waitFor();
  await page.screenshot({ path: path.join(output, 'menu-desktop.png') });
  await page.setViewportSize({ width: 390, height: 844 });
  await page.locator('.mobile-nav-toggle').click();await page.locator('[data-route="pos"]').click(); await page.getByRole('heading', { name: 'Không gian bán hàng', exact: true }).waitFor();
  assert.ok(await page.evaluate(() => document.documentElement.scrollWidth <= window.innerWidth + 1), 'Mobile page must not overflow horizontally');
  await page.screenshot({ path: path.join(output, 'pos-mobile.png') });
  await page.locator('#account').click(); await page.locator('#account-logout').click();
  await page.locator('#username').waitFor(); await page.screenshot({ path: path.join(output, 'login-mobile.png') });
  assert.deepEqual(errors, []);
  console.log('PASS: real API login, all 16 pages, menu/table data, mobile width and logout. No sales data written.');
} finally { await browser.close(); }
