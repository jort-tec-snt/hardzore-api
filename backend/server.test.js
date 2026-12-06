const test = require('node:test');
const assert = require('node:assert');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { Store, createServer } = require('./server');

async function withServer(fn) {
  const file = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'hz-')), 'db.json');
  const server = createServer(new Store(file, path.join(__dirname, 'seed.json')));
  await new Promise((r) => server.listen(0, r));
  const base = `http://127.0.0.1:${server.address().port}`;
  try {
    await fn(base, file);
  } finally {
    server.close();
  }
}

const json = (method, url, body) =>
  fetch(url, { method, headers: { 'Content-Type': 'application/json' }, body: body && JSON.stringify(body) });

test('POST crea con id nuevo y persiste en el archivo', () =>
  withServer(async (base, file) => {
    const res = await json('POST', `${base}/products/add`, { title: 'Mouse', category: 'peripherals', price: 25.5, stock: 2 });
    assert.equal(res.status, 201);
    const created = await res.json();
    assert.ok(created.id > 0);
    const saved = JSON.parse(fs.readFileSync(file, 'utf8')).products;
    assert.ok(saved.some((p) => p.id === created.id && p.title === 'Mouse'));
    assert.equal((await (await fetch(`${base}/products/${created.id}`)).json()).title, 'Mouse');
  }));

test('PUT edita y DELETE elimina; luego devuelve 404', () =>
  withServer(async (base) => {
    const { id } = await (await json('POST', `${base}/products/add`, { title: 'A', category: 'x', price: 1, stock: 1 })).json();
    const put = await json('PUT', `${base}/products/${id}`, { price: 9.5 });
    assert.equal((await put.json()).price, 9.5);
    assert.equal((await json('DELETE', `${base}/products/${id}`)).status, 200);
    assert.equal((await fetch(`${base}/products/${id}`)).status, 404);
    assert.equal((await json('PUT', `${base}/products/${id}`, { price: 1 })).status, 404);
  }));

test('valida datos y filtra por categoría', () =>
  withServer(async (base) => {
    assert.equal((await json('POST', `${base}/products/add`, { title: '', category: 'x' })).status, 400);
    assert.equal((await json('POST', `${base}/products/add`, { title: 'A', category: 'x', price: -1 })).status, 400);
    const list = await (await fetch(`${base}/products/category/laptops`)).json();
    assert.ok(list.products.length > 0 && list.products.every((p) => p.category === 'laptops'));
  }));
