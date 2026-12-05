# API Contract — TASK-001-drinks-calculator-mvp: Calculadora de Bebidas (SDUI)

- **Status do Contrato:** `MOCK / MOCKOON ENVIRONMENT GERADO (mocks/mock.json)`
- **Ambiente Testado:** Mockoon Local (`http://localhost:3000` / Android Emulator `http://10.0.2.2:3000`) + espelho em `MockHelper` (`USE_MOCK=true`)
- **Base URL (`API_BASE_URL` no `.env`):** `http://localhost:3000` (iOS Simulator / macOS) ou `http://10.0.2.2:3000` (Android Emulator)
- **Enum `ApiEndpoints` (`lib/core/services/apis/api_endpoints.dart`):**
  - `ApiEndpoints.getBeverageCategories` (`GET /v1/beverages/categories`)
  - `ApiEndpoints.getBeerCatalog` (`GET /v1/beverages/categories/beer`)
  - `ApiEndpoints.getSodaCatalog` (`GET /v1/beverages/categories/soda`)
  - `ApiEndpoints.getEnergyDrinkCatalog` (`GET /v1/beverages/categories/energy_drink`)
  - `ApiEndpoints.getJuiceCatalog` (`GET /v1/beverages/categories/juice`)

---

## Como Subir o Servidor Mockoon Localmente
1. Abra o **Mockoon Desktop** -> **File > Open environment** -> selecione `mocks/mock.json` (ou via CLI: `mockoon-cli start --data mocks/mock.json --port 3000`).
2. O servidor escutará em `http://localhost:3000` com CORS habilitado.
3. Para simular falha `500 Internal Server Error` em qualquer rota (validando o fallback de cache local de 24h ou o estado de erro isolado por aba), adicione a query string `?simulateError=true`.

---

## Endpoint 1 — `GET /v1/beverages/categories`

- **Finalidade:** Retornar o índice ordenado das abas/categorias SDUI disponíveis e o TTL recomendado de cache.
- **Status da Verificação:** ⚠️ Environment Mockoon gerado e validado sintaticamente em `mocks/mock.json`.

### Requisição Reprodutível
```bash
curl -sS -i -X GET "http://localhost:3000/v1/beverages/categories" \
  -H "Accept: application/json"
```

### Parâmetros (`ApiRequest`)
| Campo | Local (`path`/`query`/`body`) | Tipo | Obrigatório | Observações |
| :--- | :--- | :--- | :--- | :--- |
| `simulateError` | `query` | `String` | Não | Quando `"true"`, o Mockoon retorna `500` para teste de resiliência |

### Respostas Observadas

#### Sucesso (`200 OK`) — Fixture Sanitizada
```json
{
  "version": 1,
  "cacheTtlHours": 24,
  "categories": [
    {
      "categoryId": "beer",
      "titleKey": "category_beer",
      "endpoint": "/v1/beverages/categories/beer",
      "order": 1
    },
    {
      "categoryId": "soda",
      "titleKey": "category_soda",
      "endpoint": "/v1/beverages/categories/soda",
      "order": 2
    },
    {
      "categoryId": "energy_drink",
      "titleKey": "category_energy_drink",
      "endpoint": "/v1/beverages/categories/energy_drink",
      "order": 3
    },
    {
      "categoryId": "juice",
      "titleKey": "category_juice",
      "endpoint": "/v1/beverages/categories/juice",
      "order": 4
    }
  ]
}
```

---

## Endpoints 2 a 5 — `GET /v1/beverages/categories/<categoryId>`

- **Rotas Independentes:**
  - `GET /v1/beverages/categories/beer` (9 embalagens)
  - `GET /v1/beverages/categories/soda` (10 embalagens)
  - `GET /v1/beverages/categories/energy_drink` (6 embalagens)
  - `GET /v1/beverages/categories/juice` (4 embalagens)
- **Finalidade:** Retornar de forma **independente** o catálogo SDUI de embalagens pré-definidas de uma única categoria, permitindo carregamento, cache local (TTL 24h) e tratamento de erro isolados por aba.

### Requisição Reprodutível
```bash
curl -sS -i -X GET "http://localhost:3000/v1/beverages/categories/beer" \
  -H "Accept: application/json"
```

### Sucesso (`200 OK`) — Fixture Sanitizada (`beer`)
```json
{
  "categoryId": "beer",
  "titleKey": "category_beer",
  "order": 1,
  "allowCustomPackages": true,
  "defaultCustomSlots": 1,
  "updatedAt": "2026-12-04T12:00:00Z",
  "packages": [
    {
      "id": "beer_litrao_1000",
      "nameKey": "pkg_beer_litrao",
      "volumeMl": 1000,
      "iconKey": "beer_litrao",
      "defaultMultiplier": 1,
      "order": 1
    },
    {
      "id": "beer_garrafa_600",
      "nameKey": "pkg_beer_garrafa",
      "volumeMl": 600,
      "iconKey": "beer_garrafa",
      "defaultMultiplier": 1,
      "order": 2
    },
    {
      "id": "beer_latao_550",
      "nameKey": "pkg_beer_latao",
      "volumeMl": 550,
      "iconKey": "beer_latao",
      "defaultMultiplier": 1,
      "order": 3
    },
    {
      "id": "beer_latao_473",
      "nameKey": "pkg_beer_latao",
      "volumeMl": 473,
      "iconKey": "beer_latao",
      "defaultMultiplier": 1,
      "order": 4
    },
    {
      "id": "beer_long_neck_355",
      "nameKey": "pkg_beer_long_neck",
      "volumeMl": 355,
      "iconKey": "beer_long_neck",
      "defaultMultiplier": 1,
      "order": 5
    },
    {
      "id": "beer_lata_350",
      "nameKey": "pkg_beer_lata",
      "volumeMl": 350,
      "iconKey": "beer_lata",
      "defaultMultiplier": 1,
      "order": 6
    },
    {
      "id": "beer_garrafinha_300",
      "nameKey": "pkg_beer_garrafinha",
      "volumeMl": 300,
      "iconKey": "beer_garrafa",
      "defaultMultiplier": 1,
      "order": 7
    },
    {
      "id": "beer_latinha_269",
      "nameKey": "pkg_beer_latinha",
      "volumeMl": 269,
      "iconKey": "beer_latinha",
      "defaultMultiplier": 1,
      "order": 8
    },
    {
      "id": "beer_shot_250",
      "nameKey": "pkg_beer_shot",
      "volumeMl": 250,
      "iconKey": "beer_latinha",
      "defaultMultiplier": 1,
      "order": 9
    }
  ]
}
```

### Resumo das Demais Categorias em `mocks/mock.json`
- **`soda` (`category_soda`):** `soda_pet_3000` (`3000`), `soda_pet_2500` (`2500`), `soda_pet_2000` (`2000`), `soda_garrafa_pet_1500` (`1500`), `soda_pet_1000` (`1000`), `soda_pet_600` (`600`), `soda_lata_350` (`350`), `soda_ks_290` (`290`), `soda_latinha_220` (`220`), `soda_caculinha_200` (`200`).
- **`energy_drink` (`category_energy_drink`):** `energy_garrafa_2000` (`2000`), `energy_garrafa_1000` (`1000`), `energy_latao_473` (`473`), `energy_lata_355` (`355`), `energy_lata_padrao_269` (`269`), `energy_lata_slim_250` (`250`).
- **`juice` (`category_juice`):** `juice_caixa_garrafa_1500` (`1500`), `juice_caixa_garrafa_1000` (`1000`), `juice_lata_garrafinha_330` (`330`), `juice_caixinha_200` (`200`).

---

## Erros Mapeados (`ApiResponseStatus`) & Política de Cache (TTL 24h)
- Timeout / `SocketException` -> `ApiResponseStatus.errorTimeout` -> se houver cache local (`SharedPreferencesService`), retorna o cache local (`Right(cachedModel)`); caso contrário, retorna `Left(TimeoutFailure())`.
- `4xx` / `5xx` -> `ApiResponseStatus.errorStatusCode` -> se houver cache local, retorna o cache local; caso contrário, retorna `Left(ServerFailure())`.
- `FormatException` / JSON malformado -> `ApiResponseStatus.errorJsonDecode` -> registra erro no `FirebaseCrashlytics` e tenta fallback para cache local válido; sem cache, retorna `Left(ServerFailure())`.

### Envelope de Cache Local (`SharedPreferencesService`)
Chave por categoria: `sdui_category_cache_<categoryId>`
```json
{
  "cachedAt": "2026-12-04T12:30:00.000Z",
  "payload": { "...objeto JSON retornado pela API..." }
}
```
- **Validade:** `DateTime.now().toUtc().difference(DateTime.parse(cachedAt)).inHours < 24`.

### Notas de Parsing Seguro para `Model.fromMap`
- **Strings obrigatórias com fallback:** `map['categoryId']?.toString() ?? ''`, `map['titleKey']?.toString() ?? ''`, `map['iconKey']?.toString() ?? 'custom_livre'`.
- **Coerção Numérica (`int`):** `(map['volumeMl'] as num?)?.toInt() ?? 0`, `(map['defaultMultiplier'] as num?)?.toInt() ?? 1`, `(map['order'] as num?)?.toInt() ?? 0`, `(map['defaultCustomSlots'] as num?)?.toInt() ?? 1`.
- **Booleanos:** `map['allowCustomPackages'] as bool? ?? true`.
- **Lista `packages`:** validar `map['packages'] is List`, converter cada item `Map<String, dynamic>` via `BeveragePackageModel.fromMap`, ordenar por `order` crescente e ignorar entradas com `volumeMl <= 0`.
