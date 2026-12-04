'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { spawn } = require('node:child_process');
const net = require('node:net');
const path = require('node:path');

const SERVER_JS = path.resolve(__dirname, '..', 'server.js');
const BASE = '/api/v1';
const TOKEN_ANA = 'mock-jwt-user-1';

function freePort() {
  return new Promise((resolve, reject) => {
    const server = net.createServer();
    server.listen(0, '127.0.0.1', () => {
      const { port } = server.address();
      server.close(() => resolve(port));
    });
    server.on('error', reject);
  });
}

async function startServer(t) {
  const port = await freePort();
  const child = spawn(process.execPath, [SERVER_JS], {
    env: { ...process.env, PORT: String(port), DELAY_MS: '0' },
    stdio: ['ignore', 'pipe', 'pipe'],
  });
  child.stdout.resume();
  child.stderr.resume();
  t.after(() => child.kill('SIGTERM'));

  const origin = `http://127.0.0.1:${port}`;
  const deadline = Date.now() + 5000;
  while (Date.now() < deadline) {
    try {
      const response = await fetch(`${origin}/health`);
      if (response.ok) return origin;
    } catch (_) {
      // aguardando servidor
    }
    await new Promise((resolve) => setTimeout(resolve, 50));
  }
  throw new Error(`MockServer did not start on ${port}`);
}

async function get(origin, route) {
  const response = await fetch(`${origin}${route}`, {
    headers: { Accept: 'application/json', Authorization: `Bearer ${TOKEN_ANA}` },
  });
  const text = await response.text();
  let body = null;
  if (text) {
    try {
      body = JSON.parse(text);
    } catch (_) {
      body = null;
    }
  }
  return { status: response.status, body, text };
}

test('a. GET /swaps nao cita Carlos Mendes nem Julia Santos', async (t) => {
  const origin = await startServer(t);
  const response = await get(origin, `${BASE}/swaps`);
  assert.equal(response.status, 200);
  assert.ok(!response.text.includes('Carlos Mendes'), 'swap seed ainda cita Carlos Mendes');
  assert.ok(!response.text.includes('Júlia Santos'), 'swap seed ainda cita Júlia Santos');
});

test('b. swap-1 e swap-2 citam Gabriel Silveira no subtitle', async (t) => {
  const origin = await startServer(t);
  const response = await get(origin, `${BASE}/swaps`);
  assert.equal(response.status, 200);
  const byId = new Map(response.body.items.map((item) => [item.id, item]));
  assert.equal(byId.get('swap-1').subtitle, 'Troca com colega de turno');
  assert.equal(byId.get('swap-2').subtitle, 'Troca com colega de turno');
});

test('c. notificacao de aceite nao cita Carlos Mendes', async (t) => {
  const origin = await startServer(t);
  const response = await get(origin, `${BASE}/notifications`);
  assert.equal(response.status, 200);
  const notice = response.body.items.find((item) => item.id === 'notice-2');
  assert.ok(notice, 'notice-2 ausente');
  assert.ok(!notice.body.includes('Carlos Mendes'), 'notice-2 ainda cita Carlos Mendes');
  assert.ok(!notice.body.includes('Gabriel Silveira'), 'notice-2 ainda cita Gabriel Silveira');
  assert.ok(!notice.body.includes('Júlia Santos'), 'notice-2 ainda cita Júlia Santos');
});
