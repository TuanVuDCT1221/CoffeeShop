let token = null;
let expired = () => {};
export function setToken(value) { token = value; }
export function onUnauthorized(callback) { expired = callback; }
export async function api(path, { method = 'GET', body, ...options } = {}) {
  const headers = new Headers(options.headers);
  if (token) headers.set('Authorization', `Bearer ${token}`);
  const multipart=body instanceof FormData;
  if (body !== undefined && !multipart) headers.set('Content-Type', 'application/json');
  let response;
  try { response = await fetch(path, { ...options, method, headers, body: body === undefined ? undefined : multipart?body:JSON.stringify(body) }); }
  catch { const e = new Error('Không kết nối được máy chủ. Kiểm tra mạng và tải lại đơn trước khi thử lại.'); e.status = 0; throw e; }
  const data = response.status === 204 ? null : await response.json().catch(() => null);
  if (!response.ok) {
    const messages = data?.errors ? Object.values(data.errors).flat().join(' ') : data?.title;
    const error = new Error(messages || `Không thực hiện được thao tác (${response.status}).`);
    error.status = response.status; error.code = data?.code;
    if (response.status === 401 && token) { token = null; expired(); }
    throw error;
  }
  return data;
}
export async function allProducts() {
  const items = [];
  for (let page = 1; ; page++) {
    const result = await api(`/api/products?page=${page}&pageSize=100`);
    items.push(...result.items);
    if (items.length >= result.totalCount || !result.items.length) return items;
  }
}
