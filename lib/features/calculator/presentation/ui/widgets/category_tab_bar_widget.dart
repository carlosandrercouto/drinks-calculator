import 'package:drinks_calculator/core/localization/app_localizations_extension.dart';
import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_background.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:flutter/material.dart';

import '../../../domain/entities/beverage_category_index_entity.dart';

/// Barra de abas horizontais roláveis renderizada a partir do índice SDUI.
class CategoryTabBarWidget extends StatelessWidget {
  /// Categorias ordenadas disponíveis.
  final List<BeverageCategoryIndexEntity> categories;

  /// Identificador da categoria atualmente ativa.
  final String selectedCategoryId;

  /// Callback disparado ao selecionar uma aba.
  final ValueChanged<String> onSelectCategory;

  const CategoryTabBarWidget({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelectCategory,
  });

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();
    final bgColors = Theme.of(context).extension<BackgroundExtensionColors>();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: bgColors?.onSurface ?? Theme.of(context).dividerColor,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: categories.map((cat) {
            final isSelected = cat.categoryId == selectedCategoryId;
            return InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => onSelectCategory(cat.categoryId),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48, minWidth: 72),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        context.translate(cat.titleKey),
                        style: (isSelected ? AppStyles.bold16() : AppStyles.medium16()).copyWith(
                          color: isSelected ? AppColors.primary : textColors?.secondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      AnimatedContainer(
                        duration: disableAnimations ? Duration.zero : const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        height: 3,
                        width: isSelected ? 40 : 0,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
