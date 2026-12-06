// Backend REST de HardZone: servidor HTTP en Node sin dependencias.
// Guarda los productos en db.json (se crea desde seed.json la primera vez).
//
//   GET    /products                      lista todos
//   GET    /products/category/:categoria  lista por categoría
//   GET    /products/:id                  uno
//   POST   /products/add                  crea (asigna id)
//   PUT    /products/:id                  edita
//   DELETE /products/:id                  elimina
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');

const FIELDS = ['title', 'description', 'brand', 'category', 'price', 'stock', 'rating', 'thumbnail'];

/** Capa de datos: lee y escribe el archivo JSON. */
class Store {
  constructor(file, seedFile) {
    this.file = file;
    if (!fs.existsSync(file)) fs.copyFileSync(seedFile, file);
  }

  read() {
    return JSON.parse(fs.readFileSync(this.file, 'utf8')).products;
  }

  write(products) {
    fs.writeFileSync(this.file, JSON.stringify({ products }, null, 2));
  }
}

/** Valida el cuerpo; devuelve un mensaje de error o null. */
function validate(body, { partial }) {
  if (typeof body !== 'object' || body === null) return 'Cuerpo JSON inválido';
  if (!partial) {
    for (const k of ['title', 'category']) {
      if (typeof body[k] !== 'string' || !body[k].trim()) return `Falta el campo ${k}`;
    }
  }
  if ('price' in body && !(typeof body.price === 'number' && body.price >= 0)) return 'price inválido';
  if ('stock' in body && !(Number.isInteger(body.stock) && body.stock >= 0)) return 'stock inválido';
  return null;
}

function pick(body) {
  return Object.fromEntries(FIELDS.filter((k) => k in body).map((k) => [k, body[k]]));
}

function createServer(store, log = () => {}) {
  return http.createServer(async (req, res) => {
    const send = (status, data) => {
      const payload = JSON.stringify(data);
      res.writeHead(status, { 'Content-Type': 'application/json; charset=utf-8' });
      res.end(payload);
      log(`${req.method} ${req.url} -> ${status}`);
    };

    try {
      const url = new URL(req.url, 'http://localhost');
      const parts = url.pathname.split('/').filter(Boolean); // ['products', ...]
      if (parts[0] !== 'products') return send(404, { message: 'Ruta no encontrada' });

      let body;
      if (['POST', 'PUT'].includes(req.method)) {
        const chunks = [];
        for await (const c of req) chunks.push(c);
        try {
          body = JSON.parse(Buffer.concat(chunks).toString() || '{}');
        } catch {
          return send(400, { message: 'JSON mal formado' });
        }
      }

      const products = store.read();

      // GET /products
      if (req.method === 'GET' && parts.length === 1) {
        return send(200, { products, total: products.length });
      }
      // GET /products/category/:c
      if (req.method === 'GET' && parts[1] === 'category' && parts[2]) {
        const list = products.filter((p) => p.category === parts[2]);
        return send(200, { products: list, total: list.length });
      }
      // POST /products/add
      if (req.method === 'POST' && parts[1] === 'add') {
        const error = validate(body, { partial: false });
        if (error) return send(400, { message: error });
        const id = products.reduce((m, p) => Math.max(m, p.id), 0) + 1;
        const product = { id, ...pick(body) };
        store.write([...products, product]);
        return send(201, product);
      }

      // /products/:id
      const id = Number(parts[1]);
      if (parts.length === 2 && Number.isInteger(id)) {
        const index = products.findIndex((p) => p.id === id);
        if (index === -1) return send(404, { message: `Product with id '${id}' not found` });

        if (req.method === 'GET') return send(200, products[index]);
        if (req.method === 'PUT') {
          const error = validate(body, { partial: true });
          if (error) return send(400, { message: error });
          products[index] = { ...products[index], ...pick(body) };
          store.write(products);
          return send(200, products[index]);
        }
        if (req.method === 'DELETE') {
          const [removed] = products.splice(index, 1);
          store.write(products);
          return send(200, removed);
        }
      }
      return send(405, { message: 'Método no permitido' });
    } catch (e) {
      console.error(e);
      send(500, { message: 'Error interno' });
    }
  });
}

module.exports = { Store, createServer };

if (require.main === module) {
  const port = Number(process.env.PORT) || 3000;
  const store = new Store(path.join(__dirname, 'db.json'), path.join(__dirname, 'seed.json'));
  createServer(store, (line) => console.log(`[${new Date().toLocaleTimeString()}] ${line}`)).listen(
    port,
    '0.0.0.0',
    () => console.log(`HardZone API en http://0.0.0.0:${port}`),
  );
}
