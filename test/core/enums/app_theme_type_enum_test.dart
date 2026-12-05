import 'package:drinks_calculator/core/enums/app_theme_type_enum.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppThemeType', () {
    test('deve conter os valores corretos para cada keyName', () {
      expect(AppThemeType.MonLight.keyName, 'AppTheme.MonLight');
      expect(AppThemeType.MonDark.keyName, 'AppTheme.MonDark');
      expect(AppThemeType.System.keyName, 'AppTheme.System');
    });

    group('getAppThemeType', () {
      test('deve retornar o AppThemeType correspondente para um valor válido', () {
        expect(AppThemeType.getAppThemeType('AppTheme.MonLight'), AppThemeType.MonLight);
        expect(AppThemeType.getAppThemeType('AppTheme.MonDark'), AppThemeType.MonDark);
        expect(AppThemeType.getAppThemeType('AppTheme.System'), AppThemeType.System);
      });

      test('deve retornar MonLight como fallback quando o valor for inválido ou nulo', () {
        expect(AppThemeType.getAppThemeType('AppTheme.Invalid'), AppThemeType.MonLight);
        expect(AppThemeType.getAppThemeType(''), AppThemeType.MonLight);
      });
    });
  });
}
