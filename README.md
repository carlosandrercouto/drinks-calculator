# Calculadora de Bebidas (`drinks_calculator`)

Aplicativo Flutter para comparação rápida de custo-benefício (`R$/ml` e `R$/L`) de bebidas com catálogo dirigido por **Server-Driven UI (SDUI)**, cache offline-first de 24 horas e **Contador de Mesa & Racha Conta**.

## Funcionalidades do MVP

- **Calculadora de Custo-Benefício (SDUI):**
  - Abas dinâmicas por categoria (**Cerveja**, **Refrigerante**, **Energético**, **Suco**) carregadas de forma independente via API REST (Mockoon).
  - Máscara monetária BRL (`R$`), stepper livre `-` / `+` (padrão `1`) para cálculo de fardos fechados e suporte ilimitado a **Embalagem Livre** (`? ml`).
  - Tela de ranking ordenada pelo menor preço por mililitro, destaque **"Mais barato"**, percentual a mais nas demais opções e compartilhamento em **imagem PNG**.
- **Contador de Mesa & Racha Conta:**
  - Contador circular com botões `-1` / `+1` e feedback háptico.
  - Cálculo reativo de **Total Geral** e **Valor por Pessoa** com taxa de serviço configurável (padrão `10%`) e persistência local automática.
- **Ajustes & Style Guide:**
  - Acessado pelo menu `≡` no topo da Calculadora com troca de **Tema** (Claro/Escuro/Automático), **Idioma** (`pt_BR`/`en_US`), versão do app, contato do desenvolvedor e vitrine do **Style Guide**.

---

## Stack e Arquitetura

- **Flutter `3.41.6` (FVM)** / Dart `>=3.8.0 <4.0.0`
- **Clean Architecture Feature-First:** `lib/features/{calculator,table_counter,settings,shell}/{data,domain,presentation}` + `lib/core/`
- **Gerência de Estado:** `flutter_bloc` (`BLoC` + `Equatable`) e `provider` (`ThemeProvider`, `LocaleProvider`)
- **Programação Funcional:** `dartz` (`Either<Failure?, T>`)
- **Injeção de Dependência:** `get_it`
- **Observabilidade:** `firebase_core`, `firebase_crashlytics`, `firebase_performance`

---

## Configuração Local & Mockoon

1. Instale as dependências com FVM:
   ```bash
   fvm install
   fvm flutter pub get
   ```
2. Configure `.env` na raiz:
   ```text
   API_BASE_URL=http://localhost:3000
   ```
   *(Para Emulador Android use `http://10.0.2.2:3000`.)*
3. Abra `mocks/mock.json` no **Mockoon** (porta `3000`) para servir os endpoints SDUI independentes:
   - `GET /v1/beverages/categories`
   - `GET /v1/beverages/categories/beer`
   - `GET /v1/beverages/categories/soda`
   - `GET /v1/beverages/categories/energy_drink`
   - `GET /v1/beverages/categories/juice`

---

## Qualidade e Testes

```bash
fvm dart format --output=none --set-exit-if-changed .
fvm flutter analyze --fatal-infos --fatal-warnings
fvm flutter test --coverage
python3 .agents/skills/escrever-testes/scripts/coverage_report.py --html
```

---

## Licença

Este projeto está licenciado sob a **Apache License 2.0**. Consulte o arquivo [LICENSE](LICENSE) para mais detalhes.

