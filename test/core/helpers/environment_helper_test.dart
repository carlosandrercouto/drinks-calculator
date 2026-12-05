import 'package:drinks_calculator/core/helpers/environment_helper.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDotEnv extends Mock implements DotEnv {}

void main() {
  late EnvironmentHelper environmentHelper;
  late MockDotEnv mockDotEnv;

  setUp(() {
    mockDotEnv = MockDotEnv();
    environmentHelper = EnvironmentHelper(dotEnv: mockDotEnv);
  });

  tearDown(() {
    reset(mockDotEnv);
  });

  test(
    'deve carregar o arquivo env e configurar API_BASE_URL corretamente quando init for chamado',
    () async {
      // Arrange
      when(
        () => mockDotEnv.load(fileName: any(named: 'fileName')),
      ).thenAnswer((_) async {});
      when(
        () => mockDotEnv.maybeGet('API_BASE_URL', fallback: null),
      ).thenReturn('http://localhost:3000');

      // Act
      await environmentHelper.init();

      // Assert
      verify(() => mockDotEnv.load(fileName: '.env')).called(1);
      expect(environmentHelper.apiBaseUrl, 'http://localhost:3000');
      expect(environmentHelper.isDevEnvironment, isTrue);
    },
  );

  test(
    'deve lançar Exception e tratá-la quando API_BASE_URL estiver faltando',
    () async {
      // Arrange
      when(
        () => mockDotEnv.load(fileName: any(named: 'fileName')),
      ).thenAnswer((_) async {});
      when(
        () => mockDotEnv.maybeGet('API_BASE_URL', fallback: null),
      ).thenReturn(null);

      // Act
      await environmentHelper.init();

      // Assert
      verify(() => mockDotEnv.load(fileName: '.env')).called(1);
      expect(environmentHelper.apiBaseUrl, '');
      expect(environmentHelper.isDevEnvironment, isFalse);
    },
  );
}
