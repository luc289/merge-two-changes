'use strict';

const { test, before, after } = require('node:test');
const assert = require('node:assert/strict');
const { createServer } = require('../src/server.js');
const { version } = require('../package.json');

let server;
let base;

before(async () => {
  server = createServer();
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  base = `http://127.0.0.1:${server.address().port}`;
});

after(() => server.close());

test('/health répond ok avec la version', async () => {
  const res = await fetch(`${base}/health`);
  assert.equal(res.status, 200);
  assert.deepEqual(await res.json(), { status: 'ok', version });
});

test('/version renvoie la version du paquet', async () => {
  const res = await fetch(`${base}/version`);
  assert.deepEqual(await res.json(), { version });
});

test('route inconnue → 404', async () => {
  const res = await fetch(`${base}/nope`);
  assert.equal(res.status, 404);
});
