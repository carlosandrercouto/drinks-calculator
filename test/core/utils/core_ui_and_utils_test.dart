import 'package:drinks_calculator/core/enums/app_theme_type_enum.dart';
import 'package:drinks_calculator/core/localization/app_localizations.dart';
import 'package:drinks_calculator/core/services/apis/api_endpoints.dart';
import 'package:drinks_calculator/core/services/shared_preferences_service/shared_preferences_service.dart';
import 'package:drinks_calculator/core/ui/ui_export.dart';
import 'package:drinks_calculator/core/utils/brl_currency_formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../mock_utils/widget_test_pump.dart';

void main() {
  group('CurrencyFormatUtils & BrlCurrencyInputFormatter', () {
    test('deve formatar valores BRL, custo por ml, percentual e converter centavos', () {
      expect(CurrencyFormatUtils.formatBrl(8.0), contains('8,00'));
      expect(CurrencyFormatUtils.formatInputDigits(0.0), isEmpty);
      expect(CurrencyFormatUtils.formatInputDigits(12.34), '12,34');
      expect(CurrencyFormatUtils.formatPricePerMl(0.008), contains('0,008'));
      expect(CurrencyFormatUtils.formatPricePerMl(0.0085), contains('0,0085'));
      expect(CurrencyFormatUtils.formatPercentageMore(13.333), '+13,33%');
      expect(CurrencyFormatUtils.parseCentsText('R\$ 1.234,56'), 1234.56);
      expect(CurrencyFormatUtils.parseCentsText(''), 0.0);

      const formatter = BrlCurrencyInputFormatter(maxDigits: 5);
      final updated = formatter.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '750'),
      );
      expect(updated.text, '7,50');

      final cleared = formatter.formatEditUpdate(
        updated,
        const TextEditingValue(text: '00'),
      );
      expect(cleared.text, isEmpty);
    });
  });

  group('ApiEndpoints, ThemeExtensions, AppStyles & SharedPreferences raw keys', () {
    test('ApiEndpoints.fromCategoryId deve resolver as 4 categorias e retornar null para desconhecida', () {
      expect(ApiEndpoints.fromCategoryId('beer'), ApiEndpoints.getBeerCatalog);
      expect(ApiEndpoints.fromCategoryId('soda'), ApiEndpoints.getSodaCatalog);
      expect(ApiEndpoints.fromCategoryId('energy_drink'), ApiEndpoints.getEnergyDrinkCatalog);
      expect(ApiEndpoints.fromCategoryId('juice'), ApiEndpoints.getJuiceCatalog);
      expect(ApiEndpoints.fromCategoryId('other'), isNull);
    });

    test('ThemeExtensions e AppStyles devem operar corretamente em MonLight e MonDark', () {
      final lightTheme = appThemeData[AppThemeType.MonLight]!;
      final darkTheme = appThemeData[AppThemeType.MonDark]!;

      final lightDrinks = lightTheme.extension<DrinksThemeColors>()!;
      final darkDrinks = darkTheme.extension<DrinksThemeColors>()!;
      expect(lightDrinks.copyWith(activeCardBorder: Colors.teal).activeCardBorder, Colors.teal);
      expect(lightDrinks.lerp(darkDrinks, 0.5), isA<DrinksThemeColors>());
      expect(lightDrinks.lerp(null, 0.5), same(lightDrinks));

      final lightText = lightTheme.extension<TextColors>()!;
      final darkText = darkTheme.extension<TextColors>()!;
      final copiedText = lightText.copyWith(general: Colors.black) as TextColors;
      expect(copiedText.general, Colors.black);
      expect(lightText.lerp(darkText, 0.5), isA<TextColors>());
      expect(lightText.lerp(null, 0.5), same(lightText));

      final lightBg = lightTheme.extension<BackgroundExtensionColors>()!;
      final darkBg = darkTheme.extension<BackgroundExtensionColors>()!;
      expect(lightBg.copyWith(surface: Colors.white).surface, Colors.white);
      expect(lightBg.lerp(darkBg, 0.5), isA<BackgroundExtensionColors>());
      expect(lightBg.lerp(null, 0.5), same(lightBg));

      final styles = [
        AppStyles.light10(),
        AppStyles.light12(),
        AppStyles.light14(),
        AppStyles.light16(),
        AppStyles.light17(),
        AppStyles.light18(),
        AppStyles.light20(),
        AppStyles.light24(),
        AppStyles.light28(),
        AppStyles.light32(),
        AppStyles.regular16(),
        AppStyles.regular17(),
        AppStyles.regular18(),
        AppStyles.regular20(),
        AppStyles.regular24(),
        AppStyles.regular28(),
        AppStyles.regular32(),
        AppStyles.medium14(),
        AppStyles.medium17(),
        AppStyles.medium18(),
        AppStyles.medium20(),
        AppStyles.medium24(),
        AppStyles.medium28(),
        AppStyles.medium32(),
        AppStyles.semiBold10(),
        AppStyles.semiBold17(),
        AppStyles.semiBold18(),
        AppStyles.semiBold20(),
        AppStyles.semiBold24(),
        AppStyles.semiBold28(),
        AppStyles.semiBold32(),
        AppStyles.bold10(),
        AppStyles.bold14(),
        AppStyles.bold17(),
        AppStyles.bold24(),
        AppStyles.bold28(),
        AppStyles.bold32(),
        AppStyles.extraBold10(),
        AppStyles.extraBold12(),
        AppStyles.extraBold14(),
        AppStyles.extraBold16(),
        AppStyles.extraBold17(),
        AppStyles.extraBold18(),
        AppStyles.extraBold24(),
      ];
      expect(styles.every((s) => s.fontFamily == 'OpenSans'), isTrue);
    });

    test('SharedPreferencesService raw keys e AppLocalizations fallback devem funcionar', () async {
      await WidgetTestPump.setupGlobalTestDependencies();
      final prefs = GetIt.I<SharedPreferencesService>();

      expect(await prefs.saveRawStringValue(key: 'sdui_test', value: '{"v":1}'), isTrue);
      expect(prefs.getRawStringValue(key: 'sdui_test'), '{"v":1}');
      expect(await prefs.removeRawKey(key: 'sdui_test'), isTrue);
      expect(prefs.getRawStringValue(key: 'sdui_test'), isNull);

      final loc = GetIt.I<AppLocalizations>();
      expect(loc.translate(''), isEmpty);
      expect(loc.translate('missing_token_xyz'), 'missing_token_xyz');
      await loc.load(locale: const Locale('fr', 'FR')); // fallback para 'pt'
      expect(loc.translate('app_title'), 'Calculadora de Bebidas');
    });
  });
}
