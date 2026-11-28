# 03 â€” Contratos da API (CUCO)

**Base URL:** `http://localhost:3000/api/v1` (desktop) Â· `http://10.0.2.2:3000/api/v1` (emulador Android)

O app sobrescreve a base URL por build flag:

```sh
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1
```

## ConvenÃ§Ãµes

- `Content-Type: application/json` em todas as requisiÃ§Ãµes com corpo.
- AutenticaÃ§Ã£o via `Authorization: Bearer <token>` (exceto login e health).
- Todas as respostas de erro seguem o formato:

```json
{
  "error": {
    "code": "invalid_credentials",
    "message": "E-mail ou senha incorretos."
  }
}
```

- O MockServer aplica ~300ms de delay para que os estados de loading apareÃ§am na UI.

---

## 1. Health check

**`GET /health`** â€” pÃºblica, sem autenticaÃ§Ã£o.

**Response 200**
```json
{ "status": "ok", "service": "cuco-mock-server", "version": "1.0.0" }
```

---

## 2. Login

**`POST /api/v1/auth/login`** â€” pÃºblica.

### Request

| Campo | Tipo | ObrigatÃ³rio | Regra |
|---|---|---|---|
| `email` | string | sim | formato de e-mail vÃ¡lido |
| `password` | string | sim | mÃ­nimo 6 caracteres |

```json
{ "email": "ana@cuco.com.br", "password": "cuco123" }
```

### Response 200

| Campo | Tipo | DescriÃ§Ã£o |
|---|---|---|
| `token` | string | JWT mock (opaco para o app) |
| `tokenType` | string | sempre `"Bearer"` |
| `expiresIn` | int | segundos atÃ© expirar (3600) |
| `user` | object | usuÃ¡rio autenticado |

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
| 422 | `validation_error` | e-mail invÃ¡lido ou senha curta |
| 401 | `invalid_credentials` | credenciais nÃ£o conferem |

```json
{ "error": { "code": "invalid_credentials", "message": "E-mail ou senha incorretos." } }
```

---

## 3. Logout

**`POST /api/v1/auth/logout`** â€” requer Bearer.

**Response 204** â€” sem corpo.

---

## 4. UsuÃ¡rio atual

**`GET /api/v1/me`** â€” requer Bearer.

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
{ "error": { "code": "unauthorized", "message": "Token ausente ou invÃ¡lido." } }
```

---

## 5. Listar escalas

**`GET /api/v1/shifts`** â€” requer Bearer.

### Query params

| ParÃ¢metro | Tipo | PadrÃ£o | DescriÃ§Ã£o |
|---|---|---|---|
| `status` | string | `all` | `all`, `confirmed`, `pending`, `cancelled` |
| `from` | `YYYY-MM-DD` | â€” | filtro inÃ­cio |
| `to` | `YYYY-MM-DD` | â€” | filtro fim |
| `page` | int | `1` | pÃ¡gina (1-based) |
| `perPage` | int | `20` | itens por pÃ¡gina (mÃ¡x. 50) |

### Response 200

```json
{
  "items": [
    {
      "id": "shift-001",
      "title": "RecepÃ§Ã£o â€” Turno da manhÃ£",
      "sector": "RecepÃ§Ã£o",
      "date": "2026-11-28",
      "startTime": "08:00",
      "endTime": "16:00",
      "status": "confirmed",
      "collaboratorId": "user-1",
      "collaboratorName": "Ana Ribeiro",
      "notes": "Levar crachÃ¡.",
      "createdAt": "2026-11-20T10:00:00Z"
    }
  ],
  "page": 1,
  "perPage": 20,
  "total": 6,
  "totalPages": 1
}
```

> `items` Ã© uma lista; quando nÃ£o hÃ¡ resultados, vem `[]` (nÃ£o `null`).

---

## 6. Resumo do dashboard

**`GET /api/v1/shifts/summary`** â€” requer Bearer.

**Response 200**

| Campo | Tipo | DescriÃ§Ã£o |
|---|---|---|
| `total` | int | total de escalas do colaborador |
| `confirmed` | int | escalas confirmadas |
| `pending` | int | escalas aguardando confirmaÃ§Ã£o |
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

**`GET /api/v1/shifts/:id`** â€” requer Bearer.

**Response 200** â€” mesmo objeto de `items` acima.

**Response 404**
```json
{ "error": { "code": "not_found", "message": "Escala nÃ£o encontrada." } }
```

---

## 8. Criar escala

**`POST /api/v1/shifts`** â€” requer Bearer.

### Request â€” campos obrigatÃ³rios: `title`, `sector`, `date`, `startTime`, `endTime`

```json
{
  "title": "Coverage â€” Turno da tarde",
  "sector": "Suporte",
  "date": "2026-12-01",
  "startTime": "13:00",
  "endTime": "21:00",
  "status": "pending",
  "notes": "Confirmar com o gestor."
}
```

**Response 201** â€” objeto da escala criada (`id` gerado pelo servidor, `status` padrÃ£o `pending`).

**Response 422**
```json
{
  "error": {
    "code": "validation_error",
    "message": "Campos obrigatÃ³rios ausentes: title, startTime",
    "details": ["title", "startTime"]
  }
}
```

---

## 9. Atualizar escala

**`PATCH /api/v1/shifts/:id`** â€” requer Bearer. Corpo parcial com os mesmos campos do item.

**Response 200** â€” objeto atualizado. **Response 404** â€” `not_found`. **Response 400** â€” JSON malformado.

> O MockServer mescla campos sem validar o corpo; nÃ£o devolve 422 nesta rota. O cliente deve enviar apenas campos conhecidos.

---

## 10. Confirmar escala

**`POST /api/v1/shifts/:id/confirm`** â€” requer Bearer. Sem corpo.

**Response 200** â€” escala com `status: "confirmed"`.

| Status | `code` | Quando |
|---|---|---|
| 404 | `not_found` | id inexistente |
| 409 | `invalid_state` | escala jÃ¡ confirmada ou cancelada |

---

## 11. Excluir escala

**`DELETE /api/v1/shifts/:id`** â€” requer Bearer.

**Response 204** â€” sem corpo. **Response 404** â€” `not_found`.

---

## 12. Recuperar senha

**`POST /api/v1/auth/forgot-password`** â€” pÃºblica, sem Bearer.

| Campo | Tipo | ObrigatÃ³rio | Regra |
|---|---|---|---|
| `email` | string | sim | formato de e-mail vÃ¡lido |

```json
{ "email": "ana@cuco.com.br" }
```

**Response 202**
```json
{ "message": "Se houver uma conta para este e-mail, enviamos um link." }
```
**Response 422** â€” `validation_error` com `details: ["email"]`. A resposta nunca revela se a conta existe.

---

## 13. NotificaÃ§Ãµes

**`GET /api/v1/notifications`** â€” requer Bearer.

**Response 200**

| Campo | Tipo | DescriÃ§Ã£o |
|---|---|---|
| `items` | array | `id`, `title`, `body`, `type` (`shift`/`swap`/`attendance`), `read` |
| `unreadCount` | int | total de itens nÃ£o lidos |

```json
{
  "items": [
    {
      "id": "notice-1",
      "title": "Escala publicada",
      "body": "Sua escala de sÃ¡bado foi publicada.",
      "type": "shift",
      "read": false
    }
  ],
  "unreadCount": 1
}
```

**`PATCH /api/v1/notifications/read`** â€” requer Bearer, sem corpo.

**Response 200** â€” `{ "unreadCount": 0 }`.

---

## 14. Trocas

**`GET /api/v1/swaps`** â€” requer Bearer. **Response 200** â€” `{ "items": [...] }`, cada item com `id`, `title`, `subtitle`, `status` (`awaiting`/`accepted`/`rejected`), `createdAt`.

**`POST /api/v1/swaps`** â€” requer Bearer.

| Campo | Tipo | ObrigatÃ³rio |
|---|---|---|
| `title` | string | sim |
| `subtitle` | string | sim (destinatÃ¡rio) |

```json
{ "title": "PrÃ³ximo turno", "subtitle": "Para Carlos Mendes" }
```

**Response 201** â€” item criado com `status: "awaiting"`. **Response 422** â€” `validation_error` com `details` dos campos ausentes.

**`DELETE /api/v1/swaps/:id`** â€” requer Bearer. **Response 204**. **Response 404** â€” `not_found`.

---

## 15. Registro de ponto

**`GET /api/v1/attendance/today`** â€” requer Bearer.

**Response 200**

| Campo | Tipo | DescriÃ§Ã£o |
|---|---|---|
| `date` | string | `AAAA-MM-DD` |
| `entry` | string? | `HH:mm` |
| `break` | string? | `HH:mm` |
| `exit` | string? | `HH:mm` |
| `worked` | string? | `HHhMM` calculado pelo servidor |
| `location` | string | local confirmado |

**`POST /api/v1/attendance/clock`** â€” requer Bearer.

| Campo | Tipo | ObrigatÃ³rio | Regra |
|---|---|---|---|
| `action` | string | sim | `entry`, `break` ou `exit` |
| `time` | string | nÃ£o | `HH:mm`; se ausente, o servidor usa a hora atual |

```json
{ "action": "exit", "time": "16:00" }
```

**Response 200** â€” estado atualizado. **Response 422** â€” `validation_error` com `details: ["action"]`.

---

## 16. PreferÃªncias

**`GET /api/v1/me/preferences`** â€” requer Bearer. **Response 200** â€” `{ "reminder": true, "swapAlert": true }`.

**`PATCH /api/v1/me/preferences`** â€” requer Bearer.

```json
{ "reminder": false, "swapAlert": true }
```

**Response 200** â€” preferÃªncias mescladas. **Response 422** â€” campo nÃ£o booleano.

---

## Matriz de status codes

| Rota | 200 | 201 | 202 | 204 | 400 | 401 | 404 | 409 | 422 |
|---|---|---|---|---|---|---|---|---|---|
| `GET /health` | ✓ | | | | | | | | |
| `POST /auth/login` | ✓ | | | | | ✓ | | | ✓ |
| `POST /auth/logout` | | | | ✓ | | ✓ | | | |
| `GET /me` | ✓ | | | | | ✓ | | | |
| `POST /auth/forgot-password` | | | ✓ | | | | | | ✓ |
| `GET /notifications` | ✓ | | | | | ✓ | | | |
| `PATCH /notifications/read` | ✓ | | | | | ✓ | | | |
| `GET /swaps` | ✓ | | | | | ✓ | | | |
| `POST /swaps` | | ✓ | | | | ✓ | | | ✓ |
| `DELETE /swaps/:id` | | | | ✓ | | ✓ | ✓ | | |
| `GET /attendance/today` | ✓ | | | | | ✓ | | | |
| `POST /attendance/clock` | ✓ | | | | | ✓ | | | ✓ |
| `GET /me/preferences` | ✓ | | | | | ✓ | | | |
| `PATCH /me/preferences` | ✓ | | | | | ✓ | | | ✓ |
| `GET /shifts` | ✓ | | | | | ✓ | | | |
| `GET /shifts/summary` | ✓ | | | | | ✓ | | | |
| `GET /shifts/:id` | ✓ | | | | | ✓ | ✓ | | |
| `POST /shifts` | | ✓ | | | | ✓ | | | ✓ |
| `PATCH /shifts/:id` | ✓ | | | | | ✓ | ✓ | | |
| `POST /shifts/:id/confirm` | ✓ | | | | | ✓ | ✓ | ✓ | |
| `DELETE /shifts/:id` | | | | ✓ | | ✓ | ✓ | | |

> A constante `400` estÃ¡ reservada para JSON malformado em qualquer rota com corpo.
