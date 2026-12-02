# 03 — Contratos da API (CUCO)

**Base URL:** `http://localhost:3000/api/v1` (desktop) · `http://10.0.2.2:3000/api/v1` (emulador Android)

O app sobrescreve a base URL por build flag:

```sh
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1
```

## Convenções

- `Content-Type: application/json` em todas as requisições com corpo.
- Autenticação via `Authorization: Bearer <token>` (exceto login e health).
- Todas as respostas de erro seguem o formato:

```json
{
  "error": {
    "code": "invalid_credentials",
    "message": "E-mail ou senha incorretos."
  }
}
```

- O MockServer aplica ~300ms de delay para que os estados de loading apareçam na UI.

---

## 1. Health check

**`GET /health`** — pública, sem autenticação.

**Response 200**
```json
{ "status": "ok", "service": "cuco-mock-server", "version": "1.0.0" }
```

---

## 2. Login

**`POST /api/v1/auth/login`** — pública.

### Request

| Campo | Tipo | Obrigatório | Regra |
|---|---|---|---|
| `email` | string | sim | formato de e-mail válido |
| `password` | string | sim | mínimo 6 caracteres |

```json
{ "email": "ana@cuco.com.br", "password": "cuco123" }
```

### Response 200

| Campo | Tipo | Descrição |
|---|---|---|
| `token` | string | JWT mock (opaco para o app) |
| `tokenType` | string | sempre `"Bearer"` |
| `expiresIn` | int | segundos até expirar (3600) |
| `user` | object | usuário autenticado |

```json
{
  "token": "mock-jwt-user-1",
  "tokenType": "Bearer",
  "expiresIn": 3600,
  "user": {
    "id": "user-1",
    "name": "Ana Ribeiro",
    "email": "ana@cuco.com.br",
    "role": "collaborator"
  }
}
```

### Erros

| Status | `code` | Quando |
|---|---|---|
| 422 | `validation_error` | e-mail inválido ou senha curta |
| 401 | `invalid_credentials` | credenciais não conferem |
| 423 | `too_many_attempts` | 5 tentativas falhas em menos de 60 s; `retryAfter: 60` |

Após 5 falhas com o mesmo e-mail, o servidor devolve `retryAfter` em segundos; a UI usa esse valor para o contador regressivo e libera o botão ao zerar. A mensagem é genérica e não revela se a conta existe.

```json
{
  "error": {
    "code": "too_many_attempts",
    "message": "Muitas tentativas. Tente novamente em alguns minutos.",
    "retryAfter": 60
  }
}
```

---

## 3. Logout

**`POST /api/v1/auth/logout`** — requer Bearer.

**Response 204** — sem corpo.

---

## 4. Usuário atual

**`GET /api/v1/me`** — requer Bearer.

**Response 200**
```json
{
  "id": "user-1",
  "name": "Ana Ribeiro",
  "email": "ana@cuco.com.br",
  "role": "collaborator"
}
```

**Response 401**
```json
{ "error": { "code": "unauthorized", "message": "Token ausente ou inválido." } }
```

---

## 5. Listar escalas

**`GET /api/v1/shifts`** — requer Bearer.

### Query params

| Parâmetro | Tipo | Padrão | Descrição |
|---|---|---|---|
| `status` | string | `all` | `all`, `confirmed`, `pending`, `cancelled` |
| `from` | `YYYY-MM-DD` | — | filtro início |
| `to` | `YYYY-MM-DD` | — | filtro fim |
| `page` | int | `1` | página (1-based) |
| `perPage` | int | `20` | itens por página (máx. 50) |

### Response 200

```json
{
  "items": [
    {
      "id": "shift-001",
      "title": "Recepção — Turno da manhã",
      "sector": "Recepção",
      "date": "2026-11-28",
      "startTime": "08:00",
      "endTime": "16:00",
      "status": "confirmed",
      "collaboratorId": "user-1",
      "collaboratorName": "Ana Ribeiro",
      "notes": "Levar crachá.",
      "createdAt": "2026-11-20T10:00:00Z"
    }
  ],
  "page": 1,
  "perPage": 20,
  "total": 6,
  "totalPages": 1
}
```

> `items` é uma lista; quando não há resultados, vem `[]` (não `null`).

---

## 6. Resumo do dashboard

**`GET /api/v1/shifts/summary`** — requer Bearer.

**Response 200**

| Campo | Tipo | Descrição |
|---|---|---|
| `total` | int | total de escalas do colaborador |
| `confirmed` | int | escalas confirmadas |
| `pending` | int | escalas aguardando confirmação |
| `cancelled` | int | escalas canceladas |
| `totalHours` | double | horas somadas de todas as escalas |
| `weekHours` | double | horas de hoje até +7 dias (janela usada pelo mock) |

```json
{
  "total": 6,
  "confirmed": 3,
  "pending": 2,
  "cancelled": 1,
  "totalHours": 40.0,
  "weekHours": 20.0
}
```

---

## 7. Detalhe da escala

**`GET /api/v1/shifts/:id`** — requer Bearer.

**Response 200** — mesmo objeto de `items` acima.

**Response 404**
```json
{ "error": { "code": "not_found", "message": "Escala não encontrada." } }
```

---

## 8. Criar escala

**`POST /api/v1/shifts`** — requer Bearer.

### Request — campos obrigatórios: `title`, `sector`, `date`, `startTime`, `endTime`

```json
{
  "title": "Coverage — Turno da tarde",
  "sector": "Suporte",
  "date": "2026-12-01",
  "startTime": "13:00",
  "endTime": "21:00",
  "status": "pending",
  "notes": "Confirmar com o gestor."
}
```

**Response 201** — objeto da escala criada (`id` gerado pelo servidor, `status` padrão `pending`).

**Response 422**
```json
{
  "error": {
    "code": "validation_error",
    "message": "Campos obrigatórios ausentes: title, startTime",
    "details": ["title", "startTime"]
  }
}
```

---

## 9. Atualizar escala

**`PATCH /api/v1/shifts/:id`** — requer Bearer. Corpo parcial com os mesmos campos do item.

**Response 200** — objeto atualizado. **Response 404** — `not_found`. **Response 400** — JSON malformado.

> O MockServer mescla campos sem validar o corpo; não devolve 422 nesta rota. O cliente deve enviar apenas campos conhecidos.

---

## 10. Confirmar escala

**`POST /api/v1/shifts/:id/confirm`** — requer Bearer. Sem corpo.

**Response 200** — escala com `status: "confirmed"`.

| Status | `code` | Quando |
|---|---|---|
| 404 | `not_found` | id inexistente |
| 409 | `invalid_state` | escala já confirmada ou cancelada |

---

## 11. Excluir escala

**`DELETE /api/v1/shifts/:id`** — requer Bearer.

**Response 204** — sem corpo. **Response 404** — `not_found`.

---

## 12. Recuperar senha

**`POST /api/v1/auth/forgot-password`** — pública, sem Bearer.

| Campo | Tipo | Obrigatório | Regra |
|---|---|---|---|
| `email` | string | sim | formato de e-mail válido |

```json
{ "email": "ana@cuco.com.br" }
```

**Response 202**
```json
{ "message": "Se houver uma conta para este e-mail, enviamos um link." }
```
**Response 422** — `validation_error` com `details: ["email"]`. A resposta nunca revela se a conta existe.

---

## 13. Notificações

**`GET /api/v1/notifications`** — requer Bearer.

**Response 200**

| Campo | Tipo | Descrição |
|---|---|---|
| `items` | array | `id`, `title`, `body`, `type` (`shift`/`swap`/`attendance`), `read` |
| `unreadCount` | int | total de itens não lidos |

```json
{
  "items": [
    {
      "id": "notice-1",
      "title": "Escala publicada",
      "body": "Sua escala de sábado foi publicada.",
      "type": "shift",
      "read": false
    }
  ],
  "unreadCount": 1
}
```

**`PATCH /api/v1/notifications/read`** — requer Bearer, sem corpo.

**Response 200** — `{ "unreadCount": 0 }`.

---

## 14. Trocas

**`GET /api/v1/swaps`** — requer Bearer. **Response 200** — `{ "items": [...] }`, cada item com `id`, `title`, `subtitle`, `status` (`awaiting`/`accepted`/`rejected`), `createdAt`.

**`POST /api/v1/swaps`** — requer Bearer.

| Campo | Tipo | Obrigatório |
|---|---|---|
| `title` | string | sim |
| `subtitle` | string | sim (destinatário) |

```json
{ "title": "Próximo turno", "subtitle": "Para Carlos Mendes" }
```

**Response 201** — item criado com `status: "awaiting"`. **Response 422** — `validation_error` com `details` dos campos ausentes.

**`DELETE /api/v1/swaps/:id`** — requer Bearer. **Response 204**. **Response 404** — `not_found`.

---

## 15. Registro de ponto

**`GET /api/v1/attendance/today`** — requer Bearer.

**Response 200**

| Campo | Tipo | Descrição |
|---|---|---|
| `date` | string | `AAAA-MM-DD` |
| `entry` | string? | `HH:mm` |
| `break` | string? | `HH:mm` |
| `exit` | string? | `HH:mm` |
| `worked` | string? | `HHhMM` calculado pelo servidor |
| `location` | string | local confirmado |

**`POST /api/v1/attendance/clock`** — requer Bearer.

| Campo | Tipo | Obrigatório | Regra |
|---|---|---|---|
| `action` | string | sim | `entry`, `break` ou `exit` |
| `time` | string | não | `HH:mm`; se ausente, o servidor usa a hora atual |

```json
{ "action": "exit", "time": "16:00" }
```

**Response 200** — estado atualizado. **Response 422** — `validation_error` com `details: ["action"]`.

---

## 16. Preferências

**`GET /api/v1/me/preferences`** — requer Bearer. **Response 200** — `{ "reminder": true, "swapAlert": true }`.

**`PATCH /api/v1/me/preferences`** — requer Bearer.

```json
{ "reminder": false, "swapAlert": true }
```

**Response 200** — preferências mescladas. **Response 422** — campo não booleano.

---

## Matriz de status codes

| Rota | 200 | 201 | 202 | 204 | 400 | 401 | 404 | 409 | 422 | 423 |
|---|---|---|---|---|---|---|---|---|---|---|
| `GET /health` | ✓ | | | | | | | | | |
| `POST /auth/login` | ✓ | | | | | ✓ | | | ✓ | ✓ |
| `POST /auth/logout` | | | | ✓ | | ✓ | | | | |
| `GET /me` | ✓ | | | | | ✓ | | | | |
| `POST /auth/forgot-password` | | | ✓ | | | | | | ✓ | |
| `GET /notifications` | ✓ | | | | | ✓ | | | | |
| `PATCH /notifications/read` | ✓ | | | | | ✓ | | | | |
| `GET /swaps` | ✓ | | | | | ✓ | | | | |
| `POST /swaps` | | ✓ | | | | ✓ | | | ✓ | |
| `DELETE /swaps/:id` | | | | ✓ | | ✓ | ✓ | | | |
| `GET /attendance/today` | ✓ | | | | | ✓ | | | | |
| `POST /attendance/clock` | ✓ | | | | | ✓ | | | ✓ | |
| `GET /me/preferences` | ✓ | | | | | ✓ | | | | |
| `PATCH /me/preferences` | ✓ | | | | | ✓ | | | ✓ | |
| `GET /shifts` | ✓ | | | | | ✓ | | | | |
| `GET /shifts/summary` | ✓ | | | | | ✓ | | | | |
| `GET /shifts/:id` | ✓ | | | | | ✓ | ✓ | | | |
| `POST /shifts` | | ✓ | | | | ✓ | | | ✓ | |
| `PATCH /shifts/:id` | ✓ | | | | | ✓ | ✓ | | | |
| `POST /shifts/:id/confirm` | ✓ | | | | | ✓ | ✓ | ✓ | | |
| `DELETE /shifts/:id` | | | | ✓ | | ✓ | ✓ | | | |

> A constante `400` está reservada para JSON malformado em qualquer rota com corpo.
