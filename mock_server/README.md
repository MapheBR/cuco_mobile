# CUCO MockServer

Servidor HTTP local, sem dependências externas, que implementa **todos** os endpoints de `docs/03-api-contracts.md`.

## Rodar

```sh
cd mock_server
npm start
# ou: node server.js
```

Por padrão escuta na porta `3000` com delay de `300ms`. Para alterar:

```sh
$env:PORT=4000; $env:DELAY_MS=0; node server.js     # PowerShell
```

## Credenciais de teste

```
E-mail: ana@cuco.com.br
Senha:  cuco123
```

Token Bearer: `mock-jwt-user-1`.

## Endpoints

| Método | Rota | Auth |
|---|---|---|
| GET | `/health` | não |
| POST | `/api/v1/auth/login` | não |
| POST | `/api/v1/auth/forgot-password` | não |
| POST | `/api/v1/auth/logout` | sim |
| GET | `/api/v1/me` | sim |
| GET | `/api/v1/me/preferences` | sim |
| PATCH | `/api/v1/me/preferences` | sim |
| GET | `/api/v1/notifications` | sim |
| PATCH | `/api/v1/notifications/read` | sim |
| GET | `/api/v1/swaps` | sim |
| POST | `/api/v1/swaps` | sim |
| DELETE | `/api/v1/swaps/:id` | sim |
| GET | `/api/v1/attendance/today` | sim |
| POST | `/api/v1/attendance/clock` | sim |
| GET | `/api/v1/shifts/summary` | sim |
| GET | `/api/v1/shifts` | sim |
| GET | `/api/v1/shifts/:id` | sim |
| POST | `/api/v1/shifts` | sim |
| PATCH | `/api/v1/shifts/:id` | sim |
| POST | `/api/v1/shifts/:id/confirm` | sim |
| DELETE | `/api/v1/shifts/:id` | sim |

> 21 entradas incluindo `/health`; as 20 rotas `/api/v1` são as documentadas em [`docs/03-api-contracts.md`](../docs/03-api-contracts.md). `PATCH /me/preferences` e `PATCH /shifts/:id` mesclam campos; `POST /attendance/clock` aceita `entry`, `break` e `exit`.

## Exemplo rápido

```sh
curl http://localhost:3000/health
curl -X POST http://localhost:3000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"ana@cuco.com.br","password":"cuco123"}'
curl http://localhost:3000/api/v1/shifts \
  -H "Authorization: Bearer mock-jwt-user-1"
```

Os dados ficam em memória e são reiniciados a cada execução.
