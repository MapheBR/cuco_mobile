'use strict';

const http = require('node:http');

const PORT = Number(process.env.PORT || 3000);
const DELAY_MS = Number(process.env.DELAY_MS || 300);

const user = {
  id: 'user-1',
  name: 'Ana Ribeiro',
  email: 'ana@cuco.com.br',
  role: 'collaborator',
};
const password = 'cuco123';
const token = 'mock-jwt-user-1';

function dateOffset(days) {
  const date = new Date();
  date.setHours(12, 0, 0, 0);
  date.setDate(date.getDate() + days);
  return date.toISOString().slice(0, 10);
}

let shifts = [
  {
    id: 'shift-001',
    title: 'Recepção — Turno da manhã',
    sector: 'Recepção',
    date: dateOffset(-2),
    startTime: '08:00',
    endTime: '16:00',
    status: 'confirmed',
    collaboratorId: user.id,
    collaboratorName: user.name,
    notes: 'Levar crachá.',
    createdAt: new Date().toISOString(),
  },
  {
    id: 'shift-002',
    title: 'Suporte — Turno da tarde',
    sector: 'Suporte',
    date: dateOffset(-1),
    startTime: '13:00',
    endTime: '21:00',
    status: 'confirmed',
    collaboratorId: user.id,
    collaboratorName: user.name,
    notes: null,
    createdAt: new Date().toISOString(),
  },
  {
    id: 'shift-003',
    title: 'Recepção — Turno da manhã',
    sector: 'Recepção',
    date: dateOffset(0),
    startTime: '08:00',
    endTime: '16:00',
    status: 'confirmed',
    collaboratorId: user.id,
    collaboratorName: user.name,
    notes: 'Encontro com a equipe às 7h45.',
    createdAt: new Date().toISOString(),
  },
  {
    id: 'shift-004',
    title: 'Coverage — Turno da noite',
    sector: 'Operações',
    date: dateOffset(1),
    startTime: '18:00',
    endTime: '22:00',
    status: 'pending',
    collaboratorId: user.id,
    collaboratorName: user.name,
    notes: 'Confirmar com o gestor.',
    createdAt: new Date().toISOString(),
  },
  {
    id: 'shift-005',
    title: 'Suporte — Turno da manhã',
    sector: 'Suporte',
    date: dateOffset(2),
    startTime: '09:00',
    endTime: '17:00',
    status: 'pending',
    collaboratorId: user.id,
    collaboratorName: user.name,
    notes: null,
    createdAt: new Date().toISOString(),
  },
  {
    id: 'shift-006',
    title: 'Recepção — Turno da tarde',
    sector: 'Recepção',
    date: dateOffset(-6),
    startTime: '13:00',
    endTime: '17:00',
    status: 'cancelled',
    collaboratorId: user.id,
    collaboratorName: user.name,
    notes: 'Cancelada pelo gestor.',
    createdAt: new Date().toISOString(),
  },
];

const headers = {
  'Content-Type': 'application/json; charset=utf-8',
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PATCH, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization',
};

function send(res, status, body) {
  res.writeHead(status, headers);
  if (status === 204) {
    res.end();
    return;
  }
  res.end(JSON.stringify(body));
}

function fail(res, status, code, message, details) {
  const payload = { error: { code, message } };
  if (details) payload.error.details = details;
  send(res, status, payload);
}

function readJson(req) {
  return new Promise((resolve, reject) => {
    let raw = '';
    req.on('data', (chunk) => {
      raw += chunk;
      if (raw.length > 1e6) reject(new Error('body too large'));
    });
    req.on('end', () => {
      if (!raw.trim()) return resolve({});
      try {
        resolve(JSON.parse(raw));
      } catch (_) {
        reject(new Error('invalid json'));
      }
    });
  });
}

function authorized(req) {
  const header = req.headers.authorization || '';
  return header === `Bearer ${token}`;
}

function hoursOf(shift) {
  const [sh, sm] = shift.startTime.split(':').map(Number);
  const [eh, em] = shift.endTime.split(':').map(Number);
  let minutes = eh * 60 + em - (sh * 60 + sm);
  if (minutes < 0) minutes += 24 * 60;
  return minutes / 60;
}

function summary() {
  const today = dateOffset(0);
  const weekEnd = dateOffset(7);
  const isThisWeek = (shift) => shift.date >= today && shift.date <= weekEnd;
  return {
    total: shifts.length,
    confirmed: shifts.filter((shift) => shift.status === 'confirmed').length,
    pending: shifts.filter((shift) => shift.status === 'pending').length,
    cancelled: shifts.filter((shift) => shift.status === 'cancelled').length,
    totalHours: shifts.reduce((sum, shift) => sum + hoursOf(shift), 0),
    weekHours: shifts
      .filter(isThisWeek)
      .reduce((sum, shift) => sum + hoursOf(shift), 0),
  };
}

const requiredShiftFields = ['title', 'sector', 'date', 'startTime', 'endTime'];

function missingFields(body) {
  return requiredShiftFields.filter(
    (field) => body[field] === undefined || body[field] === '',
  );
}

function newId() {
  const max = shifts.reduce((acc, shift) => {
    const number = Number(shift.id.replace('shift-', ''));
    return Number.isNaN(number) ? acc : Math.max(acc, number);
  }, 0);
  return `shift-${String(max + 1).padStart(3, '0')}`;
}

async function route(req, res) {
  const url = new URL(req.url, `http://${req.headers.host}`);
  const path = url.pathname;
  const method = req.method;

  if (method === 'OPTIONS') return send(res, 204);

  if (method === 'GET' && path === '/health') {
    return send(res, 200, {
      status: 'ok',
      service: 'cuco-mock-server',
      version: '1.0.0',
    });
  }

  if (method === 'POST' && path === '/api/v1/auth/login') {
    let body;
    try {
      body = await readJson(req);
    } catch (_) {
      return fail(res, 400, 'invalid_json', 'Corpo da requisição inválido.');
    }
    const emailValid = typeof body.email === 'string' && /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(body.email);
    const passwordValid = typeof body.password === 'string' && body.password.length >= 6;
    if (!emailValid || !passwordValid) {
      return fail(res, 422, 'validation_error', 'E-mail ou senha inválidos.');
    }
    if (body.email.toLowerCase() !== user.email || body.password !== password) {
      return fail(res, 401, 'invalid_credentials', 'E-mail ou senha incorretos.');
    }
    return send(res, 200, {
      token,
      tokenType: 'Bearer',
      expiresIn: 3600,
      user,
    });
  }

  if (!path.startsWith('/api/v1/')) {
    return fail(res, 404, 'not_found', 'Rota não encontrada.');
  }
  if (!authorized(req)) {
    return fail(res, 401, 'unauthorized', 'Token ausente ou inválido.');
  }

  if (method === 'POST' && path === '/api/v1/auth/logout') {
    return send(res, 204);
  }

  if (method === 'GET' && path === '/api/v1/me') {
    return send(res, 200, user);
  }

  if (method === 'GET' && path === '/api/v1/shifts/summary') {
    return send(res, 200, summary());
  }

  if (method === 'GET' && path === '/api/v1/shifts') {
    const status = url.searchParams.get('status');
    const from = url.searchParams.get('from');
    const to = url.searchParams.get('to');
    const page = Math.max(1, Number(url.searchParams.get('page')) || 1);
    const perPage = Math.min(
      50,
      Math.max(1, Number(url.searchParams.get('perPage')) || 20),
    );
    let items = [...shifts];
    if (status && status !== 'all') {
      items = items.filter((shift) => shift.status === status);
    }
    if (from) items = items.filter((shift) => shift.date >= from);
    if (to) items = items.filter((shift) => shift.date <= to);
    const total = items.length;
    const totalPages = Math.ceil(total / perPage);
    const paged = items.slice((page - 1) * perPage, page * perPage);
    return send(res, 200, {
      items: paged,
      page,
      perPage,
      total,
      totalPages,
    });
  }

  const detailMatch = path.match(/^\/api\/v1\/shifts\/([^/]+)$/);
  const confirmMatch = path.match(/^\/api\/v1\/shifts\/([^/]+)\/confirm$/);

  if (method === 'GET' && detailMatch) {
    const shift = shifts.find((item) => item.id === detailMatch[1]);
    if (!shift) return fail(res, 404, 'not_found', 'Escala não encontrada.');
    return send(res, 200, shift);
  }

  if (method === 'POST' && path === '/api/v1/shifts') {
    let body;
    try {
      body = await readJson(req);
    } catch (_) {
      return fail(res, 400, 'invalid_json', 'Corpo da requisição inválido.');
    }
    const missing = missingFields(body);
    if (missing.length) {
      return fail(
        res,
        422,
        'validation_error',
        `Campos obrigatórios ausentes: ${missing.join(', ')}`,
        missing,
      );
    }
    const shift = {
      id: newId(),
      title: body.title,
      sector: body.sector,
      date: body.date,
      startTime: body.startTime,
      endTime: body.endTime,
      status: body.status === 'confirmed' ? 'confirmed' : 'pending',
      collaboratorId: user.id,
      collaboratorName: user.name,
      notes: body.notes ?? null,
      createdAt: new Date().toISOString(),
    };
    shifts = [...shifts, shift];
    return send(res, 201, shift);
  }

  if (method === 'PATCH' && detailMatch) {
    const index = shifts.findIndex((item) => item.id === detailMatch[1]);
    if (index < 0) return fail(res, 404, 'not_found', 'Escala não encontrada.');
    let body;
    try {
      body = await readJson(req);
    } catch (_) {
      return fail(res, 400, 'invalid_json', 'Corpo da requisição inválido.');
    }
    const updated = { ...shifts[index], ...body, id: shifts[index].id };
    shifts = shifts.map((item, i) => (i === index ? updated : item));
    return send(res, 200, updated);
  }

  if (method === 'POST' && confirmMatch) {
    const index = shifts.findIndex((item) => item.id === confirmMatch[1]);
    if (index < 0) return fail(res, 404, 'not_found', 'Escala não encontrada.');
    if (shifts[index].status !== 'pending') {
      return fail(
        res,
        409,
        'invalid_state',
        'Esta escala não pode ser confirmada.',
      );
    }
    const confirmed = { ...shifts[index], status: 'confirmed' };
    shifts = shifts.map((item, i) => (i === index ? confirmed : item));
    return send(res, 200, confirmed);
  }

  if (method === 'DELETE' && detailMatch) {
    if (!shifts.some((item) => item.id === detailMatch[1])) {
      return fail(res, 404, 'not_found', 'Escala não encontrada.');
    }
    shifts = shifts.filter((item) => item.id !== detailMatch[1]);
    return send(res, 204);
  }

  return fail(res, 404, 'not_found', 'Rota não encontrada.');
}

const server = http.createServer((req, res) => {
  setTimeout(() => {
    route(req, res).catch(() => {
      if (!res.headersSent) {
        fail(res, 500, 'internal_error', 'Erro interno do mock server.');
      }
    });
  }, DELAY_MS);
});

server.listen(PORT, () => {
  console.log(`CUCO MockServer rodando em http://localhost:${PORT}`);
  console.log(`Delay simulado: ${DELAY_MS}ms`);
  console.log(`Login: ${user.email} / ${password}`);
});
