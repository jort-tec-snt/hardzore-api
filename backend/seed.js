// Genera seed.json con el catálogo inicial (una sola vez, con Internet).
// Uso: node seed.js
const fs = require('node:fs');
const path = require('node:path');

const categories = ['laptops', 'smartphones', 'tablets', 'mobile-accessories'];
const keep = ['id', 'title', 'description', 'brand', 'category', 'price', 'stock', 'rating', 'thumbnail'];

async function main() {
  const products = [];
  for (const category of categories) {
    const res = await fetch(`https://dummyjson.com/products/category/${category}?limit=0`);
    const body = await res.json();
    for (const p of body.products) {
      products.push(Object.fromEntries(keep.map((k) => [k, p[k] ?? (k === 'brand' ? 'Genérico' : '')])));
    }
  }
  fs.writeFileSync(path.join(__dirname, 'seed.json'), JSON.stringify({ products }, null, 2));
  console.log(`seed.json: ${products.length} productos`);
}

main();
