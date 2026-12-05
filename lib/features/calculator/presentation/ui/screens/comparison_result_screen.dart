import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:drinks_calculator/core/localization/app_localizations_extension.dart';
import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_background.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:drinks_calculator/core/ui/widgets/app_ghost_button.dart';
import 'package:drinks_calculator/core/ui/widgets/app_primary_button.dart';
import 'package:drinks_calculator/core/utils/snackbar_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../domain/entities/comparison_result_item_entity.dart';
import '../widgets/widgets_export.dart';

/// Argumentos de navegação para a tela de ranking (`ComparisonResultScreen`).
class ComparisonResultArgs {
  /// Token de tradução do título da categoria comparada.
  final String categoryTitleKey;

  /// Lista ordenada de resultados (1º item é o mais barato).
  final List<ComparisonResultItemEntity> ranking;

  /// Callback opcional injetável em testes para customizar a captura dos bytes PNG.
  final Future<Uint8List> Function(GlobalKey boundaryKey)? capturePngBytes;

  /// Callback opcional injetável em testes para interceptar o compartilhamento da imagem PNG.
  final Future<void> Function(Uint8List pngBytes, String caption)? onSharePngBytes;

  const ComparisonResultArgs({
    required this.categoryTitleKey,
    required this.ranking,
    this.capturePngBytes,
    this.onSharePngBytes,
  });
}

/// Tela de Ranking de Custo-Benefício com captura de print em PNG para compartilhamento.
class ComparisonResultScreen extends StatefulWidget {
  final ComparisonResultArgs args;

  const ComparisonResultScreen({
    super.key,
    required this.args,
  });

  @override
  State<ComparisonResultScreen> createState() => _ComparisonResultScreenState();
}

class _ComparisonResultScreenState extends State<ComparisonResultScreen> {
  final GlobalKey _repaintBoundaryKey = GlobalKey();
  bool _isSharing = false;

  Future<Uint8List> _defaultCapturePng(GlobalKey key) async {
    final boundary = key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      throw StateError('RepaintBoundary not found');
    }

    final ui.Image image = await boundary.toImage(pixelRatio: 2.5);
    final ByteData? byteData = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    if (byteData == null) {
      throw StateError('Empty PNG byteData');
    }
    return byteData.buffer.asUint8List();
  }

  Future<void> _shareAsImage() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);

    final shareTitle = context.translate('best_value_title', listen: false);
    final categoryLabel = context.translate(widget.args.categoryTitleKey, listen: false);
    final shareErrorMsg = context.translate('share_error', listen: false);

    try {
      final captureFn = widget.args.capturePngBytes ?? _defaultCapturePng;
      final Uint8List pngBytes = await captureFn(_repaintBoundaryKey);
      final caption = '$shareTitle — $categoryLabel';

      if (widget.args.onSharePngBytes != null) {
        await widget.args.onSharePngBytes!(pngBytes, caption);
      } else {
        final Directory tempDir = await getTemporaryDirectory();
        final File tempFile = File(
          '${tempDir.path}/drinks_ranking_${DateTime.now().millisecondsSinceEpoch}.png',
        );
        await tempFile.writeAsBytes(pngBytes, flush: true);

        await Share.shareXFiles(
          [XFile(tempFile.path, mimeType: 'image/png')],
          text: caption,
        );
      }
    } catch (error, stackTrace) {
      log(
        'Error sharing ranking image: $error\n$stackTrace',
        name: 'ComparisonResultScreen',
      );
      if (mounted) {
        SnackBarUtils.showSnackBarBlack(
          context: context,
          message: shareErrorMsg,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();
    final bgColors = Theme.of(context).extension<BackgroundExtensionColors>();
    final ranking = widget.args.ranking;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.translate('best_value_title'),
          style: AppStyles.bold20().copyWith(color: textColors?.general),
        ),
      ),
      body: SafeArea(
        child: ranking.isEmpty
            ? Center(
                child: Text(
                  context.translate('fill_at_least_one_item'),
                  style: AppStyles.medium16().copyWith(color: textColors?.secondary),
                ),
              )
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: RepaintBoundary(
                        key: _repaintBoundaryKey,
                        child: Container(
                          color: bgColors?.background ?? Theme.of(context).scaffoldBackgroundColor,
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  '${context.translate('app_title')} • ${context.translate(widget.args.categoryTitleKey)}',
                                  style: AppStyles.semiBold14().copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              BestOptionHighlightCardWidget(winner: ranking.first),
                              if (ranking.length > 1) ...[
                                const SizedBox(height: 16),
                                ...ranking
                                    .skip(1)
                                    .map(
                                      (item) => Padding(
                                        padding: const EdgeInsets.only(bottom: 10),
                                        child: RankedOptionTileWidget(item: item),
                                      ),
                                    ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppPrimaryButton(
                          label: context.translate('share_result'),
                          icon: Icons.share_rounded,
                          isLoading: _isSharing,
                          onPressed: _shareAsImage,
                        ),
                        const SizedBox(height: 10),
                        AppGhostButton(
                          label: context.translate('recalculate'),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
