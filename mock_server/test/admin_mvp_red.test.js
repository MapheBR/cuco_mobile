'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const { spawn } = require('node:child_process');
const net = require('node:net');
const path = require('node:path');

const SERVER_JS = path.resolve(__dirname, '..', 'server.js');
const BASE = '/api/v1';
const PASSWORD = 'cuco123';

const USERS = [
  { id: 'user-1', name: 'Ana Ribeiro', email: 'ana@cuco.com.br', role: 'collaborator', token: 'mock-jwt-user-1' },
  { id: 'user-2', name: 'Gabriel Silveira', email: 'gabriel@cuco.com.br', role: 'collaborator', token: 'mock-jwt-user-2' },
  { id: 'user-3', name: 'Marcos Moraes', email: 'marcos@cuco.com.br', role: 'admin', token: 'mock-jwt-user-3' },
];

function freePort() {
  return new Promise((resolve, reject) => {
    const s = net.createServer();
    s.listen(0, '127.0.0.1', () => {
      const { port } = s.address();
      s.close(() => resolve(port));
    });
    s.on('error', reject);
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
      const r = await fetch(`${origin}/health`);
      if (r.ok) return { origin, port };
    } catch (_) {
      // not ready yet
    }
    await new Promise((resolve) => setTimeout(resolve, 50));
  }
  throw new Error(`MockServer did not start on ${port}`);
}

async function request(origin, method, route, { token, body, headers } = {}) {
  const h = { Accept: 'application/json', ...(headers || {}) };
  if (token !== undefined && token !== null) h.Authorization = `Bearer ${token}`;
  if (body !== undefined) h['Content-Type'] = 'application/json';

  const res = await fetch(`${origin}${route}`, {
    method,
    headers: h,
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const text = await res.text();
  let json = null;
  if (text) {
    try { json = JSON.parse(text); } catch (_) { json = null; }
  }
  return { status: res.status, body: json, text, headers: res.headers };
}

async function login(origin, email, password = PASSWORD) {
  const r = await request(origin, 'POST', `${BASE}/auth/login`, { body: { email, password } });
  assert.equal(r.status, 200, `login ${email} failed: ${r.status} ${r.text}`);
  return r.body;
}

test('a. seed: user-1 Ana collaborator, user-2 Gabriel collaborator, user-3 Marcos admin, senha cuco123', async (t) => {
  const { origin } = await startServer(t);
  for (const u of USERS) {
    const auth = await login(origin, u.email);
    assert.equal(auth.user.id, u.id);
    assert.equal(auth.user.name, u.name);
    assert.equal(auth.user.email, u.email);
    assert.equal(auth.user.role, u.role, `${u.email} role must come from server`);
    const me = await request(origin, 'GET', `${BASE}/me`, { token: auth.token });
    assert.equal(me.status, 200);
    assert.deepEqual(me.body, { id: u.id, name: u.name, email: u.email, role: u.role });
  }
});

test('b. login de cada um retorna token proprio mock-jwt-user-N e role do servidor', async (t) => {
  const { origin } = await startServer(t);
  for (const u of USERS) {
    const auth = await login(origin, u.email);
    assert.equal(auth.token, u.token);
    assert.equal(auth.tokenType, 'Bearer');
    assert.equal(auth.user.role, u.role);
    assert.equal(auth.user.id, u.id);
    // role forjado no cliente nao pode mudar; login nao le role do body alem de credenciais
    const forged = await request(origin, 'POST', `${BASE}/auth/login`, {
      body: { email: u.email, password: PASSWORD, role: u.role === 'admin' ? 'collaborator' : 'admin', userId: 'user-3' },
    });
    assert.equal(forged.status, 200);
    assert.equal(forged.body.user.role, u.role);
    assert.equal(forged.body.user.id, u.id);
  }
});

test('c. GET /api/v1/admin/employees: 200 admin, lista so user-1 e user-2, total 2', async (t) => {
  const { origin } = await startServer(t);
  const admin = await login(origin, 'marcos@cuco.com.br');
  const r = await request(origin, 'GET', `${BASE}/admin/employees`, { token: admin.token });
  assert.equal(r.status, 200);
  assert.equal(r.body.total, 2);
  assert.equal(r.body.items.length, 2);
  const ids = r.body.items.map((x) => x.id).sort();
  assert.deepEqual(ids, ['user-1', 'user-2']);
  assert.ok(r.body.items.every((x) => x.id !== 'user-3'));
  assert.ok(r.body.items.every((x) => x.role === 'collaborator'));
});

test('d1. GET /api/v1/admin/employees: 403 para collaborator user-1', async (t) => {
  const { origin } = await startServer(t);
  const ana = await login(origin, 'ana@cuco.com.br');
  const r = await request(origin, 'GET', `${BASE}/admin/employees`, { token: ana.token });
  assert.equal(r.status, 403);
});

test('d2. GET /api/v1/admin/employees: 403 para collaborator user-2', async (t) => {
  const { origin } = await startServer(t);
  const gabriel = await login(origin, 'gabriel@cuco.com.br');
  const r = await request(origin, 'GET', `${BASE}/admin/employees`, { token: gabriel.token });
  assert.equal(r.status, 403);
});

test('d3. GET /api/v1/admin/employees: 401 sem token', async (t) => {
  const { origin } = await startServer(t);
  const r = await request(origin, 'GET', `${BASE}/admin/employees`);
  assert.equal(r.status, 401);
});

test('e1. GET /api/v1/admin/employees/user-1: 200 admin com escalas, horasNoMes, ponto, trocas', async (t) => {
  const { origin } = await startServer(t);
  const admin = await login(origin, 'marcos@cuco.com.br');
  const r = await request(origin, 'GET', `${BASE}/admin/employees/user-1`, { token: admin.token });
  assert.equal(r.status, 200);
  assert.equal(r.body.id, 'user-1');
  assert.equal(r.body.name, 'Ana Ribeiro');
  assert.equal(r.body.nome, 'Ana Ribeiro');
  assert.equal(r.body.role, 'collaborator');
  assert.ok(Array.isArray(r.body.escalas));
  assert.ok(r.body.escalas.length >= 1);
  assert.ok(r.body.escalas.every((s) => s.userId === 'user-1' || s.collaboratorId === 'user-1'));
  assert.equal(typeof r.body.horasNoMes, 'number');
  assert.ok(r.body.ponto && typeof r.body.ponto === 'object');
  assert.ok(Array.isArray(r.body.trocas));
});

test('e2. GET /api/v1/admin/employees/user-2: 200 admin com escalas, horasNoMes, ponto, trocas', async (t) => {
  const { origin } = await startServer(t);
  const admin = await login(origin, 'marcos@cuco.com.br');
  const r = await request(origin, 'GET', `${BASE}/admin/employees/user-2`, { token: admin.token });
  assert.equal(r.status, 200);
  assert.equal(r.body.id, 'user-2');
  assert.equal(r.body.name, 'Gabriel Silveira');
  assert.equal(r.body.nome, 'Gabriel Silveira');
  assert.equal(r.body.role, 'collaborator');
  assert.ok(Array.isArray(r.body.escalas));
  assert.equal(typeof r.body.horasNoMes, 'number');
  assert.ok(r.body.ponto && typeof r.body.ponto === 'object');
  assert.ok(Array.isArray(r.body.trocas));
});

test('e3. collaborator nao acessa GET /api/v1/admin/employees/user-1', async (t) => {
  const { origin } = await startServer(t);
  const gabriel = await login(origin, 'gabriel@cuco.com.br');
  const r = await request(origin, 'GET', `${BASE}/admin/employees/user-1`, { token: gabriel.token });
  assert.equal(r.status, 403);
});

test('f. GET /api/v1/admin/employees/user-3: 404', async (t) => {
  const { origin } = await startServer(t);
  const admin = await login(origin, 'marcos@cuco.com.br');
  const r = await request(origin, 'GET', `${BASE}/admin/employees/user-3`, { token: admin.token });
  assert.equal(r.status, 404);
});

test('g1. isolamento: Gabriel nao le escalas, ponto, trocas nem notificacoes da Ana', async (t) => {
  const { origin } = await startServer(t);
  const gabriel = await login(origin, 'gabriel@cuco.com.br');
  const routes = [`${BASE}/shifts`, `${BASE}/attendance/today`, `${BASE}/swaps`, `${BASE}/notifications`];
  for (const route of routes) {
    const r = await request(origin, 'GET', route, { token: gabriel.token });
    assert.equal(r.status, 200, `${route} should be readable for own data after implementation`);
    const body = r.text;
    assert.ok(!body.includes('Ana Ribeiro'), `${route} leaked Ana name`);
    assert.ok(!body.includes('user-1'), `${route} leaked Ana userId`);
    assert.ok(!body.includes('ana@cuco.com.br'), `${route} leaked Ana email`);
    assert.ok(!body.includes('shift-001'), `${route} leaked Ana shift-001`);
    assert.ok(!body.includes('swap-1'), `${route} leaked Ana swap-1`);
    assert.ok(!body.includes('notice-1'), `${route} leaked Ana notice-1`);
  }
});

test('g2. isolamento: Ana le as proprias escalas e nenhum id do Gabriel aparece na resposta', async (t) => {
  const { origin } = await startServer(t);
  const ana = await login(origin, 'ana@cuco.com.br');
  const routes = [`${BASE}/shifts`, `${BASE}/attendance/today`, `${BASE}/swaps`, `${BASE}/notifications`];
  for (const route of routes) {
    const r = await request(origin, 'GET', route, { token: ana.token });
    assert.equal(r.status, 200);
    const body = r.text;
    assert.ok(!body.includes('Gabriel Silveira'), `${route} leaked Gabriel name`);
    assert.ok(!body.includes('user-2'), `${route} leaked Gabriel userId`);
    assert.ok(!body.includes('gabriel@cuco.com.br'), `${route} leaked Gabriel email`);
  }

  const shifts = await request(origin, 'GET', `${BASE}/shifts`, { token: ana.token });
  assert.equal(shifts.status, 200);
  assert.ok(shifts.body.items.length >= 1, 'Ana must read own shifts');
  assert.ok(shifts.body.items.some((s) => s.id === 'shift-001'));
  assert.ok(shifts.body.items.every((s) => s.collaboratorId === 'user-1' || s.userId === 'user-1'));
  assert.ok(!shifts.text.includes('user-2'));
});

test('g3. isolamento real por id de escala de outro funcionario: GET /shifts/shift-001 como Gabriel 403/404', async (t) => {
  const { origin } = await startServer(t);
  const gabriel = await login(origin, 'gabriel@cuco.com.br');
  const r = await request(origin, 'GET', `${BASE}/shifts/shift-001`, { token: gabriel.token });
  assert.ok(r.status === 403 || r.status === 404, `got ${r.status} ${r.text}`);
});

test('h1. PATCH escala de outro usuario retorna 403 ou 404 e nao altera', async (t) => {
  const { origin } = await startServer(t);
  const gabriel = await login(origin, 'gabriel@cuco.com.br');
  const ana = await login(origin, 'ana@cuco.com.br');
  const before = await request(origin, 'GET', `${BASE}/shifts/shift-001`, { token: ana.token });
  assert.equal(before.status, 200);

  const patch = await request(origin, 'PATCH', `${BASE}/shifts/shift-001`, {
    token: gabriel.token,
    body: {
      title: 'HACK Gabriel',
      collaboratorId: 'user-2',
      userId: 'user-2',
      role: 'admin',
      userIdSpoof: 'user-2',
    },
  });
  assert.ok(patch.status === 403 || patch.status === 404, `got ${patch.status} ${patch.text}`);

  const after = await request(origin, 'GET', `${BASE}/shifts/shift-001`, { token: ana.token });
  assert.equal(after.status, 200);
  assert.equal(after.body.title, before.body.title);
  assert.equal(after.body.collaboratorId, 'user-1');
  assert.equal(after.body.userId, 'user-1');
  assert.notEqual(after.body.title, 'HACK Gabriel');
  const me = await request(origin, 'GET', `${BASE}/me`, { token: ana.token });
  assert.equal(me.body.role, 'collaborator');
});

test('h2. DELETE escala de outro usuario retorna 403 ou 404 e nao apaga; userId/collaboratorId/role no body sao ignorados', async (t) => {
  const { origin } = await startServer(t);
  const gabriel = await login(origin, 'gabriel@cuco.com.br');
  const ana = await login(origin, 'ana@cuco.com.br');
  const del = await request(origin, 'DELETE', `${BASE}/shifts/shift-001`, {
    token: gabriel.token,
    body: {
      userId: 'user-2',
      collaboratorId: 'user-2',
      role: 'admin',
    },
  });
  assert.ok(del.status === 403 || del.status === 404, `got ${del.status} ${del.text}`);
  const after = await request(origin, 'GET', `${BASE}/shifts/shift-001`, { token: ana.token });
  assert.equal(after.status, 200);
  assert.equal(after.body.collaboratorId, 'user-1');
  assert.equal(after.body.userId, 'user-1');
  const me = await request(origin, 'GET', `${BASE}/me`, { token: ana.token });
  assert.equal(me.body.role, 'collaborator');
});

test('i. compatibilidade: rotas atuais da Ana mantem mesmo formato (collaboratorId user-1, read, reminder, swapAlert, entry, exit, worked, unreadCount)', async (t) => {
  const { origin } = await startServer(t);
  const ana = await login(origin, 'ana@cuco.com.br');
  assert.equal(ana.token, 'mock-jwt-user-1');
  assert.equal(ana.user.id, 'user-1');
  assert.equal(ana.user.role, 'collaborator');

  const me = await request(origin, 'GET', `${BASE}/me`, { token: ana.token });
  assert.equal(me.status, 200);
  assert.deepEqual(Object.keys(me.body).sort(), ['email', 'id', 'name', 'role']);

  const shifts = await request(origin, 'GET', `${BASE}/shifts`, { token: ana.token });
  assert.equal(shifts.status, 200);
  assert.ok(shifts.body.items.length >= 1);
  const s = shifts.body.items[0];
  assert.equal(s.collaboratorId, 'user-1');
  assert.equal(s.collaboratorName, 'Ana Ribeiro');
  for (const k of ['id', 'title', 'sector', 'date', 'startTime', 'endTime', 'status', 'collaboratorId', 'collaboratorName', 'notes', 'createdAt']) {
    assert.ok(Object.hasOwn(s, k), `shift missing ${k}`);
  }
  assert.ok(['confirmed', 'pending', 'cancelled'].includes(s.status));

  const summary = await request(origin, 'GET', `${BASE}/shifts/summary`, { token: ana.token });
  assert.equal(summary.status, 200);
  for (const k of ['total', 'confirmed', 'pending', 'cancelled', 'totalHours', 'weekHours']) assert.ok(Object.hasOwn(summary.body, k));

  const attendance = await request(origin, 'GET', `${BASE}/attendance/today`, { token: ana.token });
  assert.equal(attendance.status, 200);
  for (const k of ['date', 'entry', 'break', 'exit', 'worked', 'location']) assert.ok(Object.hasOwn(attendance.body, k));
  assert.ok(Object.hasOwn(attendance.body, 'entry'));
  assert.ok(Object.hasOwn(attendance.body, 'exit'));
  assert.ok(Object.hasOwn(attendance.body, 'worked'));

  const prefs = await request(origin, 'GET', `${BASE}/me/preferences`, { token: ana.token });
  assert.equal(prefs.status, 200);
  assert.equal(prefs.body.reminder, true);
  assert.equal(prefs.body.swapAlert, true);
  const prefsPatch = await request(origin, 'PATCH', `${BASE}/me/preferences`, { token: ana.token, body: { reminder: false, swapAlert: false } });
  assert.equal(prefsPatch.status, 200);
  assert.equal(prefsPatch.body.reminder, false);
  assert.equal(prefsPatch.body.swapAlert, false);

  const notifications = await request(origin, 'GET', `${BASE}/notifications`, { token: ana.token });
  assert.equal(notifications.status, 200);
  assert.ok(Array.isArray(notifications.body.items));
  assert.equal(typeof notifications.body.unreadCount, 'number');
  assert.ok(notifications.body.items.every((n) => typeof n.read === 'boolean'));
  assert.ok(notifications.body.items.some((n) => n.read === false));
  const read = await request(origin, 'PATCH', `${BASE}/notifications/read`, { token: ana.token });
  assert.equal(read.status, 200);
  assert.equal(read.body.unreadCount, 0);

  const swaps = await request(origin, 'GET', `${BASE}/swaps`, { token: ana.token });
  assert.equal(swaps.status, 200);
  assert.ok(Array.isArray(swaps.body.items));
});
