---
trigger: always_on
---

# Regras de Testes Unitários

## 1. Princípios de Escrita
- **Idioma:** Títulos em Português (Brasil) (ex: *"deve retornar o usuário..."*); código (nomes de classes, variáveis, métodos) em Inglês.
- **AAA (Arrange, Act, Assert):** Estrutura obrigatória para clareza.
- **Matchers:** Use específicos (`isTrue`, `isNull`, `isEmpty`, `isA<T>`) em vez de `equals()`.
- **Match de Blocs:** Use sempre `blocTest` com a seção `verify:` para side effects.
- **Legibilidade e Veracidade:** Os testes unitários devem ser o mais próximos possíveis do que um humano escreveria, extremamente legíveis, e de fato testar comportamentos reais e relevantes. Nunca crie testes redundantes ou falso-positivos (testes vazios ou puramente tautológicos criados apenas para aumentar a cobertura de linhas sem validar regras de negócio reais).


## 2. Organização e Nomenclatura
- **Estrutura:** Espelhe a pasta `/lib` dentro de `/test`.
- **Sufixos:**
  - Arquivos: `_test.dart`, `_mock.dart`.
  - Classes: `MockClass`, `FakeClass`.
  - Variáveis: `repositoryMock`, `validData`.
- **Limpeza:** Use `reset(mock)` no `tearDown()`, nunca no `setUp()`.

## 3. Padrões por Tipo de Teste

### UseCases
- **Mock do Repositório:** Teste o UseCase mockando a interface do `Repository` correspondente usando o `Mocktail`. Como a lógica complexa (parser, HTTP, etc.) já está 100% coberta nos testes de `DataSource`, os testes do UseCase devem focar puramente em regras de fluxo.
- **Cenários Básicos Obrigatórios:**
  - **Sucesso (`Deve retornar sucesso`):** Configura o mock do repositório para retornar `Right(EntityMock)` e valida o resultado `Right`.
  - **Falha (`Deve retornar erro`):** Configura o mock do repositório para retornar `Left(null)` ou a `Failure` apropriada e valida o resultado `Left`.

### Entities
- **Foco em Tipos:** O teste de Entity deve focar puramente na verificação de tipos de suas propriedades (assegurando o contrato de tipos da Entidade).
- **Cenário Único (`Check type`):**
  - A entidade de teste é instanciada e configurada com dados mockados fixos no `setUpAll`.
  - Verifica se a classe é do tipo correto: `expect(entity, allOf([isA<SeuEntity>()]));`.
  - Verifica o tipo exato de cada propriedade exposta (ex: `expect(entity.id, allOf([isA<String>()]));`).
  - Verifica se `props` retorna uma lista: `expect(entity.props, allOf([isA<List>()]));`.

### DataSources
- **Injeção de Mocks:** Use `ApiServiceMock` e `FirebaseCrashlyticsMock` configurados no `setUp`.
- **Configuração de Retorno:** Use `apiServiceMock.setupCall(ApiResponse)` para definir o retorno HTTP stubbed.
- **Asserções e Verificação:** Use `result.fold(...)` para validar o retorno do tipo `Either` e sempre use o `verify` do Mocktail para validar se a chamada foi feita com o endpoint correto e os parâmetros esperados.
- **Cenários Obrigatórios:**
  - Sucesso com mapeamento válido (`Right(Model)`).
  - Erro de parser / JSON malformado ou nulo (`Left(null)` + registro de erro no Crashlytics).
  - Timeout / SocketException da API (`Left(TimeoutFailure)`).
  - Sessão expirada (`Left(SessionExpiredFailure)`).
  - Erro genérico / Status code diferente de 200/201 (`Left(null)`).

### Blocs
- **Template:** Use `blocTest` com `build`, `act`, `expect` e `verify`.
- **Mocks & Instanciação:** 
  - Configure o comportamento dos mocks (ex: `when(...).thenAnswer(...)`) **dentro** do bloco `build`.
  - **Sempre** retorne uma **nova instância** do BLoC no `build`, passando os mocks. Nunca instancie o BLoC no `setUp`, para garantir o isolamento estrito requerido pelo `bloc_test`.
- **Asserções (Expect):**
  - No bloco `expect`, valide **apenas** a sequência e o tipo dos estados usando `isA<SeuEstado>()`. Exemplo: `isA<LoadingState>(), isA<ErrorState>()`.
- **Verificação (Verify):**
  - Valide as chamadas aos mocks com `verify(...).called(n)` e finalize com `verifyNoMoreInteractions(mock)`.
  - Recupere o último estado (`final lastState = bloc.state as SeuEstado;`) e valide as suas propriedades internas usando `expect(lastState.propriedade, equals(valor));`.

### Models
- **Foco em Mapeamento:** O teste de Model deve validar se o parsing de JSON/Map para o objeto Dart ocorre perfeitamente, garantindo tipos e valores corretos.
- **Cenários Obrigatórios:**
  - **Check type and if not null:** Garante que o Model herda da Entidade correspondente (`isA<SuaEntity>()`) e que todos os tipos de atributos e o `props` estão perfeitamente preservados após o parse.
  - **Check returned data:** Valida se cada atributo do Model foi mapeado com o valor exato contido no JSON/Map de entrada.
- **Fixtures:** Defina o mock JSON/Map diretamente como uma constante ou variável no arquivo de teste.
- **Equality:** Use `HelpersTestUtils.testObjectEquality` para testar `Equatable` (props, ==, hashCode) em entities/models.
- **Equality em Blocs:** Use `isA<State>()` no `expect` e verifique propriedades no `verify`.

## 4. Mocks
- **Mocks:**
  - Use `setupDefaults(mock)` estático para comportamentos comuns (ex: estar online).
  - Use métodos utilitários como `ApiServiceMock.createSuccessResponse()`.

## 5. Boas Práticas (Checklist)
- [ ] Títulos descritivos em Português?
- [ ] Testou cenários de erro (offline, timeout, etc.)?
- [ ] Injetou mocks corretamente (DataSource em UseCase)?
- [ ] Usou `verifyNoMoreInteractions()` para garantir limpeza?
- [ ] Usou `isA<Type>()` em Blocs em vez de instâncias específicas?
- [ ] `tearDown` possui os `reset()` necessários?
- [ ] Os testes são legíveis, realistas e validam regras de negócio reais (sem testes tautológicos ou falso-positivos)?

---
**Nota:** Este arquivo é complementar às [Regras de Documentação](documentation_rules.md).