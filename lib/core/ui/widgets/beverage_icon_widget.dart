import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:flutter/material.dart';

/// Renderiza o ícone PNG da bebida correspondente ao [iconKey] e ao tema ativo (`dark` ou `light`).
class BeverageIconWidget extends StatelessWidget {
  /// Chave semântica do ícone vinda do contrato SDUI (ex.: `beer_litrao`).
  final String iconKey;

  /// Largura da área do ícone.
  final double width;

  /// Altura da área do ícone.
  final double height;

  const BeverageIconWidget({
    super.key,
    required this.iconKey,
    this.width = 44,
    this.height = 58,
  });

  static const Set<String> validIconKeys = {
    'beer_litrao',
    'beer_garrafa',
    'beer_latao',
    'beer_lata',
    'beer_long_neck',
    'beer_latinha',
    'custom_livre',
    'soda_pet_3000',
    'soda_pet_2000',
    'soda_pet_1500',
    'soda_pet_600',
    'soda_lata_350',
    'soda_ks_290',
    'soda_caculinha_200',
    'energy_garrafa_2000',
    'energy_latao_473',
    'energy_lata_slim',
    'juice_caixa_1000',
    'juice_garrafa_1500',
    'juice_caixinha_200',
  };

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final folder = isDark ? 'dark' : 'light';
    final normalizedKey = validIconKeys.contains(iconKey) ? iconKey : 'custom_livre';
    final assetPath = 'assets/icons/beverages/$folder/$normalizedKey.png';

    return SizedBox(
      width: width,
      height: height,
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        alignment: Alignment.bottomCenter,
        errorBuilder: (_, _, _) => Icon(
          Icons.local_drink_rounded,
          color: AppColors.primary,
          size: width * 0.75,
        ),
      ),
    );
  }
}
