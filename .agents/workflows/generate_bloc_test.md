# Generate BLoC Test

Gera o esqueleto de testes unitários para um BLoC seguindo o padrão estrito de instanciamento limpo, asserções de estados (`isA`) e validação de propriedades no `verify`.

## Regras e Padrões Aplicados

1. **Instanciação Limpa no `build`:**
   - O BLoC deve ser **sempre** instanciado dentro do callback `build: () { ... }` do `blocTest`.
   - Mocks de repositórios ou usecases injetados no BLoC também têm seus comportamentos (`when`) configurados no `build`.
   - **NUNCA** instancie o BLoC dentro do `setUp()`. Isso garante o isolamento estrito exigido pelo `bloc_test`.
   - O `setUp` serve **apenas** para inicializar os mocks (ex: `mockRepository = MockRepository()`).
   - O `tearDown` serve para o `reset(mockRepository)`. O `bloc_test` já faz o `close()` internamente, então não é necessário chamar `bloc.close()`.

2. **Cenários Básicos Obrigatórios (No mínimo):**
   - **Estado Inicial**: Verifica se o estado inicial é do tipo correto.
   - **Sucesso (`Right`)**: Testa a sequência de loading -> sucesso e o mapeamento dos dados.
   - **Erros Específicos (`Left`)**: Timeout, SessionExpired, Erro Genérico.

3. **Uso de Asserções e Matchers:**
   - Na etapa `expect:`, limite-se a validar os tipos de estados utilizando iteradores e `isA<State>()`. Não utilize comparações estritas ou injeção de valores dinâmicos aqui.
     ```dart
     expect: () => [isA<LoadingState>(), isA<ErrorState>()],
     ```
   - Na etapa `verify:`, faça asserções mais profundas sobre os side-effects:
     - Utilize `verify(() => mock.call()).called(1)` e `verifyNoMoreInteractions(mock)`.
     - Recupere a tipagem do último estado em tela com `final lastState = bloc.state as ErrorState;`
     - Utilize `expect(lastState.property, equals(value))` para inspecionar que as props carregadas correspondem exatamente ao esperado.

## Instrução

Quando o usuário invocar `/generate_bloc_test` passando o caminho do BLoC, analise o código do BLoC e crie/substitua o arquivo de teste respectivo (`_test.dart`) aplicando rigorosamente os princípios acima, tomando como base direta a implementação em `test/features/clients/presentation/bloc/clients_bloc_test.dart`.
