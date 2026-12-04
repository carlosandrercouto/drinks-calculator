# API Contract — <TASK-ID>: <Título da Tarefa>

- **Status do Contrato:** <VERIFICADO VIA CURL | PARCIALMENTE VERIFICADO | MOCK / NÃO VERIFICADO VIA CURL>
- **Ambiente Testado:** <dev | staging | localhost | MockHelper (`USE_MOCK=true`)>
- **Base URL (`BASE_URL` no `.env`):** `<https://api-dev.exemplo.com/v1>`
- **Enum `ApiEndpoints`:** `<ApiEndpoints.novoEndpoint>` (`<GET/POST>` `</caminho>`)

---

## Endpoint 1 — `<MÉTODO> /caminho/do/recurso`

- **Finalidade:** <o que esta rota faz na feature ou no fluxo do bug>
- **Status da Verificação:** <✅ Verificado via curl | ⚠️ MockHelper / pendente de backend>

### Requisição Reprodutível (Sanitizada)
```bash
curl -sS -i -X GET "$BASE_URL/caminho/do/recurso" \
  -H "Authorization: Bearer <REDACTED>" \
  -H "Accept: application/json"
```

### Parâmetros (`ApiRequest`)
| Campo | Local (`path`/`query`/`body`) | Tipo | Obrigatório | Observações |
| :--- | :--- | :--- | :--- | :--- |
| `id` | `query` | `String` | Sim | — |

### Respostas Observadas

#### Sucesso (`200 OK`) — Fixture Sanitizada para `MockHelper` e Testes
```json
{
  "data": []
}
```

#### Erros Mapeados (`ApiResponseStatus`)
- `401` -> `ApiResponseStatus.errorSessionExpired` -> `SessionExpiredFailure`
- Timeout / `SocketException` -> `ApiResponseStatus.errorTimeout` -> `TimeoutFailure`
- Demais `4xx` / `5xx` -> `ApiResponseStatus.errorGeneric` -> `Left(null)`

### Notas de Parsing para `Model.fromMap`
- **Campos Nullable / Opcionais:** `<ex: description pode vir null>`
- **Coerção Numérica:** `<ex: (map['amount'] as num?)?.toDouble() ?? 0.0>`
- **Datas e Enums:** `<ex: ISO-8601 + fallback seguro>`

---

<!-- Manter somente em BUGFIX -->
## Diagnóstico de Triagem Front vs. Back (BUGFIX)
- **Origem do Defeito:** `<APP (Cliente) | API EXTERNA (Backend)>`
- **Evidência:** <explicação objetiva cruzando curl com `DataSource`/`Model.fromMap`>
