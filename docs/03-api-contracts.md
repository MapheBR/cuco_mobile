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
  "token": "mock-jwt-anа-ribeiro",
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

```json
{ "error": { "code": "invalid_credentials", "message": "E-mail ou senha incorretos." } }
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
| `weekHours` | double | horas da semana corrente |

```json
{
  "total": 6,
  "confirmed": 3,
  "pending": 2,
  "cancelled": 1,
  "totalHours": 48.0,
  "weekHours": 24.0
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

**Response 200** — objeto atualizado.

**Response 404** — `not_found`. **Response 422** — `validation_error`.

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

## Matriz de status codes

| Rota | 200 | 201 | 204 | 400 | 401 | 404 | 409 | 422 |
|---|---|---|---|---|---|---|---|---|
| `GET /health` | ✓ | | | | | | | |
| `POST /auth/login` | ✓ | | | | ✓ | | | ✓ |
| `POST /auth/logout` | | | ✓ | | ✓ | | | |
| `GET /me` | ✓ | | | | ✓ | | | |
| `GET /shifts` | ✓ | | | | ✓ | | | |
| `GET /shifts/summary` | ✓ | | | | ✓ | | | |
| `GET /shifts/:id` | ✓ | | | | ✓ | ✓ | | |
| `POST /shifts` | | ✓ | | | ✓ | | | ✓ |
| `PATCH /shifts/:id` | ✓ | | | | ✓ | ✓ | | ✓ |
| `POST /shifts/:id/confirm` | ✓ | | | | ✓ | ✓ | ✓ | |
| `DELETE /shifts/:id` | | | ✓ | | ✓ | ✓ | | |

> A constante `400` está reservada para JSON malformado em qualquer rota com corpo.
