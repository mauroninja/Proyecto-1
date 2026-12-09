// Pruebas automaticas de la API. Se ejecutan con: npm test
// Usan el ejecutor de pruebas integrado de Node (node:test), sin dependencias extra.
const test = require('node:test');
const assert = require('node:assert');
const app = require('../app');

let server;
let base;

test.before(async () => {
  server = app.listen(0); // puerto libre aleatorio
  await new Promise((resolve) => server.once('listening', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});

test.after(() => server.close());

test('GET /health responde estado ok', async () => {
  const res = await fetch(`${base}/health`);
  assert.strictEqual(res.status, 200);
  assert.deepStrictEqual(await res.json(), { estado: 'ok' });
});

test('GET / devuelve mensaje, contenedor y fecha', async () => {
  const res = await fetch(`${base}/`);
  assert.strictEqual(res.status, 200);
  const body = await res.json();
  assert.match(body.mensaje, /Hola/);
  assert.ok(body.contenedor, 'falta el nombre del contenedor');
  assert.ok(!Number.isNaN(Date.parse(body.fecha)), 'la fecha no es valida');
});

test('una ruta inexistente responde 404', async () => {
  const res = await fetch(`${base}/no-existe`);
  assert.strictEqual(res.status, 404);
});
