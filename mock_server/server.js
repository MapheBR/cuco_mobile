'use strict';

const http = require('node:http');

const PORT = Number(process.env.PORT || 3000);
const DELAY_MS = Number(process.env.DELAY_MS || 300);

const users = [
  {
    id: 'user-1',
    name: 'Ana Ribeiro',
    email: 'ana@cuco.com.br',
    role: 'collaborator',
    cargo: 'Colaboradora',
    dadosDemonstracao: true,
    password: 'cuco123',
    token: 'mock-jwt-user-1',
  },
  {
    id: 'user-2',
    name: 'Gabriel Silveira',
    email: 'gabriel@cuco.com.br',
    role: 'collaborator',
    cargo: 'Colaborador',
    dadosDemonstracao: true,
    password: 'cuco123',
    token: 'mock-jwt-user-2',
  },
  {
    id: 'user-3',
    name: 'Marcos Moraes',
    email: 'marcos@cuco.com.br',
    role: 'admin',
    cargo: 'Administrador',
    dadosDemonstracao: true,
    password: 'cuco123',
    token: 'mock-jwt-user-3',
  },
];
const user = users[0];
const password = user.password;
const token = user.token;
const MAX_LOGIN_ATTEMPTS = 5;
const LOCKOUT_WINDOW_MS = 60 * 1000;

// Tentativas por e-mail: reiniciam após a janela de bloqueio.
const failedAttempts = new Map();

// Estado do protótipo: notificações, trocas, ponto e preferências.
const notifications = [
  {
    id: 'notice-1',
    title: 'Escala publicada',
    body: 'Sua escala de sábado foi publicada.',
    type: 'shift',
    read: false,
    createdAt: dateOffset(-1),
    userId: 'user-1',
    dadosDemonstracao: true,
  },
  {
    id: 'notice-2',
    title: 'Troca solicitada',
    body: 'Um colega aceitou cobrir seu turno.',
    type: 'swap',
    read: false,
    createdAt: dateOffset(0),
    userId: 'user-1',
    dadosDemonstracao: true,
  },
  {
    id: 'notice-3',
    title: 'Ponto registrado',
    body: 'Entrada registrada às 08:00.',
    type: 'attendance',
    read: true,
    createdAt: dateOffset(0),
    userId: 'user-1',
    dadosDemonstracao: true,
  },
  // Gabriel (user-2): notificações próprias, mesma forma.
  {
    id: 'notice-g1',
    title: 'Escala publicada',
    body: 'Sua escala de expedição foi publicada.',
    type: 'shift',
    read: false,
    createdAt: dateOffset(-1),
    userId: 'user-2',
    dadosDemonstracao: true,
  },
  {
    id: 'notice-g2',
    title: 'Troca solicitada',
    body: 'Um colega quer cobrir seu turno da noite.',
    type: 'swap',
    read: false,
    createdAt: dateOffset(0),
    userId: 'user-2',
    dadosDemonstracao: true,
  },
];

let swaps = [
  {
    id: 'swap-1',
    title: 'Sábado 28',
    status: 'awaiting',
    subtitle: 'Troca com colega de turno',
    createdAt: dateOffset(-1),
    userId: 'user-1',
    dadosDemonstracao: true,
  },
  {
    id: 'swap-2',
    title: 'Sábado 5',
    status: 'accepted',
    subtitle: 'Troca com colega de turno',
    createdAt: dateOffset(-8),
    userId: 'user-1',
    dadosDemonstracao: true,
  },
  {
    id: 'swap-g1',
    title: 'Noite de expedição',
    status: 'awaiting',
    subtitle: 'Troca no almoxarifado com colega',
    createdAt: dateOffset(-1),
    userId: 'user-2',
    dadosDemonstracao: true,
  },
];

let attendanceByUser = {
  'user-1': {
    userId: 'user-1',
    dadosDemonstracao: true,
    date: dateOffset(0),
    entry: '08:00',
    break: null,
    exit: null,
    worked: null,
    location: 'Recepção',
  },
  'user-2': {
    userId: 'user-2',
    dadosDemonstracao: true,
    date: dateOffset(0),
    entry: '07:00',
    break: null,
    exit: null,
    worked: null,
    location: 'Expedição',
  },
};

const preferencesByUser = {
  'user-1': { userId: 'user-1', dadosDemonstracao: true, reminder: true, swapAlert: true },
  'user-2': { userId: 'user-2', dadosDemonstracao: true, reminder: true, swapAlert: true },
  'user-3': { userId: 'user-3', dadosDemonstracao: true, reminder: true, swapAlert: true },
};

function attendanceFor(userId) {
  return attendanceByUser[userId] || null;
}

function preferencesFor(userId) {
  return preferencesByUser[userId] || null;
}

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
    userId: user.id,
    dadosDemonstracao: true,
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
    userId: user.id,
    dadosDemonstracao: true,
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
    userId: user.id,
    dadosDemonstracao: true,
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
    userId: user.id,
    dadosDemonstracao: true,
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
    userId: user.id,
    dadosDemonstracao: true,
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
    userId: user.id,
    dadosDemonstracao: true,
    notes: 'Cancelada pelo gestor.',
    createdAt: new Date().toISOString(),
  },
  // Gabriel (user-2): registros próprios, mesma forma, conteúdo diferente.
  {
    id: 'shift-g01',
    title: 'Expedição — Turno da manhã',
    sector: 'Expedição',
    date: dateOffset(0),
    startTime: '07:00',
    endTime: '15:00',
    status: 'confirmed',
    collaboratorId: 'user-2',
    collaboratorName: 'Gabriel Silveira',
    userId: 'user-2',
    dadosDemonstracao: true,
    notes: 'Conferir volumes na doca.',
    createdAt: new Date().toISOString(),
  },
  {
    id: 'shift-g02',
    title: 'Almoxarifado — Turno da tarde',
    sector: 'Almoxarifado',
    date: dateOffset(1),
    startTime: '12:00',
    endTime: '20:00',
    status: 'pending',
    collaboratorId: 'user-2',
    collaboratorName: 'Gabriel Silveira',
    userId: 'user-2',
    dadosDemonstracao: true,
    notes: 'Confirmar disponibilidade.',
    createdAt: new Date().toISOString(),
  },
  {
    id: 'shift-g03',
    title: 'Expedição — Turno da noite',
    sector: 'Expedição',
    date: dateOffset(-3),
    startTime: '20:00',
    endTime: '04:00',
    status: 'confirmed',
    collaboratorId: 'user-2',
    collaboratorName: 'Gabriel Silveira',
    userId: 'user-2',
    dadosDemonstracao: true,
    notes: null,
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

function fail(res, status, code, message, details, retryAfter) {
  const payload = { error: { code, message } };
  if (details) payload.error.details = details;
  if (retryAfter) payload.error.retryAfter = retryAfter;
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

function publicUser(value) {
  return {
    id: value.id,
    name: value.name,
    email: value.email,
    role: value.role,
  };
}

function currentUser(req) {
  const header = req.headers.authorization || '';
  const match = header.match(/^Bearer (.+)$/);
  if (!match) return null;
  return users.find((candidate) => candidate.token === match[1]) || null;
}

function authorized(req) {
  return currentUser(req) != null;
}

function forbidden(res) {
  return fail(res, 403, 'forbidden', 'Acesso negado.');
}

function hoursOf(shift) {
  const [sh, sm] = shift.startTime.split(':').map(Number);
  const [eh, em] = shift.endTime.split(':').map(Number);
  let minutes = eh * 60 + em - (sh * 60 + sm);
  if (minutes < 0) minutes += 24 * 60;
  return minutes / 60;
}

function adminSummary(employee) {
  return {
    id: employee.id,
    name: employee.name,
    nome: employee.name,
    email: employee.email,
    role: employee.role,
    cargo: employee.cargo,
    dadosDemonstracao: true,
  };
}

function hoursThisMonth(userId, month) {
  return shifts
    .filter((shift) => shift.userId === userId || shift.collaboratorId === userId)
    .filter((shift) => shift.date.startsWith(month))
    .filter((shift) => shift.status !== 'cancelled')
    .reduce((sum, shift) => sum + hoursOf(shift), 0);
}

function adminEmployee(employee) {
  const userId = employee.id;
  const now = new Date();
  const month = `${now.getFullYear()}-${String(now.getMonth() + 1).padStart(2, '0')}`;
  const escalas = shifts.filter((shift) => shift.userId === userId || shift.collaboratorId === userId);
  return {
    ...adminSummary(employee),
    escalas,
    schedules: escalas,
    horasNoMes: hoursThisMonth(userId, month),
    ponto: attendanceFor(userId) || {
      userId,
      dadosDemonstracao: true,
      date: dateOffset(0),
      entry: null,
      break: null,
      exit: null,
      worked: null,
      location: 'Recepção',
    },
    trocas: swaps.filter((swap) => swap.userId === userId),
  };
}

function summary(userId) {
  const today = dateOffset(0);
  const weekEnd = dateOffset(7);
  const isThisWeek = (shift) => shift.date >= today && shift.date <= weekEnd;
  const owned = shifts.filter((shift) => shift.userId === userId || shift.collaboratorId === userId);
  return {
    total: owned.length,
    confirmed: owned.filter((shift) => shift.status === 'confirmed').length,
    pending: owned.filter((shift) => shift.status === 'pending').length,
    cancelled: owned.filter((shift) => shift.status === 'cancelled').length,
    totalHours: owned.reduce((sum, shift) => sum + hoursOf(shift), 0),
    weekHours: owned
      .filter(isThisWeek)
      .reduce((sum, shift) => sum + hoursOf(shift), 0),
    dadosDemonstracao: true,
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
    const email = body.email.toLowerCase();
    const foundUser = users.find((candidate) => candidate.email === email);
    if (foundUser == null || body.password !== foundUser.password) {
      const now = Date.now();
      let attempt = failedAttempts.get(email);
      if (attempt == null || now - attempt.firstAt > LOCKOUT_WINDOW_MS) {
        attempt = { count: 0, firstAt: now };
      }
      attempt.count += 1;
      failedAttempts.set(email, attempt);
      if (attempt.count >= MAX_LOGIN_ATTEMPTS) {
        return fail(
          res,
          423,
          'too_many_attempts',
          'Muitas tentativas. Tente novamente em alguns minutos.',
          undefined,
          LOCKOUT_WINDOW_MS / 1000,
        );
      }
      return fail(res, 401, 'invalid_credentials', 'E-mail ou senha incorretos.');
    }
    failedAttempts.delete(email);
    return send(res, 200, {
      token: foundUser.token,
      tokenType: 'Bearer',
      expiresIn: 3600,
      user: publicUser(foundUser),
    });
  }

  if (method === 'POST' && path === '/api/v1/auth/forgot-password') {
    let body;
    try {
      body = await readJson(req);
    } catch (_) {
      return fail(res, 400, 'invalid_json', 'Corpo da requisição inválido.');
    }
    const emailValid =
      typeof body.email === 'string' &&
      /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(body.email);
    if (!emailValid) {
      return fail(res, 422, 'validation_error', 'E-mail inválido.', ['email']);
    }
    // Resposta neutra: nunca revela se a conta existe.
    return send(res, 202, {
      message: 'Se houver uma conta para este e-mail, enviamos um link.',
    });
  }

  if (!path.startsWith('/api/v1/')) {
    return fail(res, 404, 'not_found', 'Rota não encontrada.');
  }
  const session = currentUser(req);
  if (session == null) {
    return fail(res, 401, 'unauthorized', 'Token ausente ou inválido.');
  }
  const sessionUserId = session.id;

  if (method === 'POST' && path === '/api/v1/auth/logout') {
    return send(res, 204);
  }

  if (method === 'GET' && path === '/api/v1/me') {
    return send(res, 200, publicUser(session));
  }

  if (method === 'GET' && path === '/api/v1/admin/employees') {
    if (session.role !== 'admin') return forbidden(res);
    const items = users.filter((candidate) => candidate.role === 'collaborator').map(adminSummary);
    return send(res, 200, { items, total: items.length, dadosDemonstracao: true });
  }

  const adminEmployeeMatch = path.match(/^\/api\/v1\/admin\/employees\/([^/]+)$/);
  if (method === 'GET' && adminEmployeeMatch) {
    if (session.role !== 'admin') return forbidden(res);
    const employee = users.find((candidate) => candidate.id === adminEmployeeMatch[1]);
    if (employee == null || employee.role !== 'collaborator') {
      return fail(res, 404, 'not_found', 'Funcionário não encontrado.');
    }
    return send(res, 200, adminEmployee(employee));
  }

  if (method === 'GET' && path === '/api/v1/me/preferences') {
    return send(res, 200, preferencesFor(sessionUserId));
  }

  if (method === 'PATCH' && path === '/api/v1/me/preferences') {
    let body;
    try {
      body = await readJson(req);
    } catch (_) {
      return fail(res, 400, 'invalid_json', 'Corpo da requisição inválido.');
    }
    for (const key of ['reminder', 'swapAlert']) {
      if (key in body && typeof body[key] !== 'boolean') {
        return fail(res, 422, 'validation_error', `${key} deve ser booleano.`, [key]);
      }
    }
    const current = preferencesFor(sessionUserId) || { userId: sessionUserId, reminder: true, swapAlert: true };
    const next = {
      ...current,
      reminder: 'reminder' in body ? body.reminder : current.reminder,
      swapAlert: 'swapAlert' in body ? body.swapAlert : current.swapAlert,
      userId: sessionUserId,
      dadosDemonstracao: true,
    };
    preferencesByUser[sessionUserId] = next;
    return send(res, 200, next);
  }

  if (method === 'GET' && path === '/api/v1/notifications') {
    const items = notifications.filter((item) => item.userId === sessionUserId);
    return send(res, 200, {
      items,
      unreadCount: items.filter((item) => !item.read).length,
      dadosDemonstracao: true,
    });
  }

  if (method === 'PATCH' && path === '/api/v1/notifications/read') {
    notifications.forEach((item) => {
      if (item.userId === sessionUserId) item.read = true;
    });
    return send(res, 200, { unreadCount: 0, dadosDemonstracao: true });
  }

  const swapMatch = path.match(/^\/api\/v1\/swaps\/([^/]+)$/);

  if (method === 'GET' && path === '/api/v1/swaps') {
    return send(res, 200, { items: swaps.filter((item) => item.userId === sessionUserId), dadosDemonstracao: true });
  }

  if (method === 'POST' && path === '/api/v1/swaps') {
    let body;
    try {
      body = await readJson(req);
    } catch (_) {
      return fail(res, 400, 'invalid_json', 'Corpo da requisição inválido.');
    }
    if (
      typeof body.title !== 'string' ||
      !body.title.trim() ||
      typeof body.subtitle !== 'string' ||
      !body.subtitle.trim()
    ) {
      return fail(res, 422, 'validation_error', 'Título e destinatário são obrigatórios.', [
        'title',
        'subtitle',
      ]);
    }
    const swap = {
      id: `swap-${Date.now()}`,
      title: body.title.trim(),
      subtitle: body.subtitle.trim(),
      status: 'awaiting',
      createdAt: new Date().toISOString(),
      userId: sessionUserId,
      dadosDemonstracao: true,
    };
    swaps = [swap, ...swaps];
    return send(res, 201, swap);
  }

  if (method === 'DELETE' && swapMatch) {
    const swap = swaps.find((item) => item.id === swapMatch[1]);
    if (!swap) return fail(res, 404, 'not_found', 'Troca não encontrada.');
    if (swap.userId !== sessionUserId) return forbidden(res);
    swaps = swaps.filter((item) => item.id !== swapMatch[1]);
    return send(res, 204);
  }

  if (method === 'GET' && path === '/api/v1/attendance/today') {
    return send(res, 200, attendanceFor(sessionUserId) || {
      userId: sessionUserId,
      dadosDemonstracao: true,
      date: dateOffset(0),
      entry: null,
      break: null,
      exit: null,
      worked: null,
      location: 'Recepção',
    });
  }

  if (method === 'POST' && path === '/api/v1/attendance/clock') {
    let body;
    try {
      body = await readJson(req);
    } catch (_) {
      return fail(res, 400, 'invalid_json', 'Corpo da requisição inválido.');
    }
    if (!['entry', 'break', 'exit'].includes(body.action)) {
      return fail(res, 422, 'validation_error', 'Ação inválida.', ['action']);
    }
    const time =
      typeof body.time === 'string' && /^\d{2}:\d{2}$/.test(body.time)
        ? body.time
        : new Date().toTimeString().slice(0, 5);
    const current = attendanceFor(sessionUserId) || {
      userId: sessionUserId,
      dadosDemonstracao: true,
      date: dateOffset(0),
      entry: null,
      break: null,
      exit: null,
      worked: null,
      location: 'Recepção',
    };
    let next = {
      ...current,
      [body.action]: time,
      userId: sessionUserId,
      dadosDemonstracao: true,
    };
    if (next.entry && next.exit) {
      const minutes = (value) => {
        const [hour, minute] = value.split(':').map(Number);
        return hour * 60 + minute;
      };
      const worked = minutes(next.exit) - minutes(next.entry);
      const hours = Math.max(0, worked) / 60;
      next = {
        ...next,
        worked: `${String(Math.floor(hours)).padStart(2, '0')}h${String(
          Math.round((hours % 1) * 60),
        ).padStart(2, '0')}`,
      };
    }
    attendanceByUser[sessionUserId] = next;
    return send(res, 200, next);
  }

  if (method === 'GET' && path === '/api/v1/shifts/summary') {
    return send(res, 200, summary(sessionUserId));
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
    let items = shifts.filter((shift) => shift.userId === sessionUserId || shift.collaboratorId === sessionUserId);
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
      dadosDemonstracao: true,
    });
  }

  const detailMatch = path.match(/^\/api\/v1\/shifts\/([^/]+)$/);
  const confirmMatch = path.match(/^\/api\/v1\/shifts\/([^/]+)\/confirm$/);

  if (method === 'GET' && detailMatch) {
    const shift = shifts.find((item) => item.id === detailMatch[1]);
    if (!shift) return fail(res, 404, 'not_found', 'Escala não encontrada.');
    if (shift.userId !== sessionUserId && shift.collaboratorId !== sessionUserId) return forbidden(res);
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
      collaboratorId: sessionUserId,
      collaboratorName: session.name,
      userId: sessionUserId,
      dadosDemonstracao: true,
      notes: body.notes ?? null,
      createdAt: new Date().toISOString(),
    };
    shifts = [...shifts, shift];
    return send(res, 201, shift);
  }

  if (method === 'PATCH' && detailMatch) {
    const index = shifts.findIndex((item) => item.id === detailMatch[1]);
    if (index < 0) return fail(res, 404, 'not_found', 'Escala não encontrada.');
    const existing = shifts[index];
    if (existing.userId !== sessionUserId && existing.collaboratorId !== sessionUserId) return forbidden(res);
    let body;
    try {
      body = await readJson(req);
    } catch (_) {
      return fail(res, 400, 'invalid_json', 'Corpo da requisição inválido.');
    }
    const {
      id: _id,
      userId: _userId,
      collaboratorId: _collaboratorId,
      collaboratorName: _collaboratorName,
      role: _role,
      dadosDemonstracao: _dadosDemonstracao,
      ...changes
    } = body;
    const updated = {
      ...existing,
      ...changes,
      id: existing.id,
      userId: sessionUserId,
      collaboratorId: sessionUserId,
      collaboratorName: existing.collaboratorName,
      dadosDemonstracao: true,
    };
    shifts = shifts.map((item, i) => (i === index ? updated : item));
    return send(res, 200, updated);
  }

  if (method === 'POST' && confirmMatch) {
    const index = shifts.findIndex((item) => item.id === confirmMatch[1]);
    if (index < 0) return fail(res, 404, 'not_found', 'Escala não encontrada.');
    const existing = shifts[index];
    if (existing.userId !== sessionUserId && existing.collaboratorId !== sessionUserId) return forbidden(res);
    if (existing.status !== 'pending') {
      return fail(
        res,
        409,
        'invalid_state',
        'Esta escala não pode ser confirmada.',
      );
    }
    const confirmed = { ...existing, status: 'confirmed' };
    shifts = shifts.map((item, i) => (i === index ? confirmed : item));
    return send(res, 200, confirmed);
  }

  if (method === 'DELETE' && detailMatch) {
    const shift = shifts.find((item) => item.id === detailMatch[1]);
    if (!shift) return fail(res, 404, 'not_found', 'Escala não encontrada.');
    if (shift.userId !== sessionUserId && shift.collaboratorId !== sessionUserId) return forbidden(res);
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
