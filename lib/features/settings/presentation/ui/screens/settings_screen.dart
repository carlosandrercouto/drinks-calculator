import 'package:drinks_calculator/core/localization/app_localizations_extension.dart';
import 'package:drinks_calculator/core/routes/routes_list.dart';
import 'package:drinks_calculator/core/ui/constants/app_colors.dart';
import 'package:drinks_calculator/core/ui/constants/app_styles.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_background.dart';
import 'package:drinks_calculator/core/ui/constants/extension_colors_text.dart';
import 'package:drinks_calculator/core/ui/widgets/locale_selector.dart';
import 'package:drinks_calculator/core/ui/widgets/theme_selector_widget.dart';
import 'package:drinks_calculator/core/utils/snackbar_utils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Tela de Ajustes acessada pelo menu `≡` no topo da Calculadora.
class SettingsScreen extends StatefulWidget {
  /// Loader opcional de versão do app para facilitar injeção em testes.
  final Future<String> Function()? versionLoader;

  /// Sobrescreve o modo debug para exibir o Style Guide; usa [kDebugMode].
  final bool? isDebugMode;

  const SettingsScreen({
    super.key,
    this.versionLoader,
    this.isDebugMode,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const String _developerName = 'Carlos André Couto';
  static const String _developerEmail = 'carlosandrecouto@live.com';

  String _appVersion = '1.0.0+1';

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    try {
      final String version;
      if (widget.versionLoader != null) {
        version = await widget.versionLoader!();
      } else {
        final info = await PackageInfo.fromPlatform();
        version = '${info.version}+${info.buildNumber}';
      }
      if (mounted && version.isNotEmpty) {
        setState(() => _appVersion = version);
      }
    } catch (_) {
      // Mantém versão padrão de fallback quando o canal nativo não está ativo.
    }
  }

  Future<void> _copyDeveloperEmail() async {
    final copiedMsg = context.translate('email_copied', listen: false);
    await Clipboard.setData(const ClipboardData(text: _developerEmail));
    if (mounted) {
      SnackBarUtils.showSnackBarBlack(
        context: context,
        message: copiedMsg,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();
    final bgColors = Theme.of(context).extension<BackgroundExtensionColors>();
    final showStyleGuide = widget.isDebugMode ?? kDebugMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.translate('settings'),
          style: AppStyles.bold20().copyWith(color: textColors?.general),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SettingsSectionCard(
              bgColors: bgColors,
              child: const ThemeSelectorWidget(),
            ),
            const SizedBox(height: 16),
            _SettingsSectionCard(
              bgColors: bgColors,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.translate('language_label'),
                    style: AppStyles.bold18().copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: 12),
                  const LocaleSelector(),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (showStyleGuide) ...[
              _SettingsSectionCard(
                bgColors: bgColors,
                child: ListTile(
                  leading: const Icon(Icons.palette_outlined, color: AppColors.primary),
                  title: Text(
                    context.translate('view_style_guide'),
                    style: AppStyles.semiBold16().copyWith(color: textColors?.general),
                  ),
                  trailing: Icon(Icons.chevron_right_rounded, color: textColors?.secondary),
                  onTap: () {
                    Navigator.of(context).pushNamed(RoutesList.StyleGuideScreen.routeName);
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],
            _SettingsSectionCard(
              bgColors: bgColors,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.translate('about_section'),
                    style: AppStyles.bold18().copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: 14),
                  _InfoRow(
                    icon: Icons.info_outline_rounded,
                    label: context.translate('app_version_label'),
                    value: _appVersion,
                  ),
                  const Divider(height: 24),
                  _InfoRow(
                    icon: Icons.person_outline_rounded,
                    label: context.translate('developer_contact_label'),
                    value: _developerName,
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: _copyDeveloperEmail,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: _InfoRow(
                        icon: Icons.email_outlined,
                        label: context.translate('developer_email_label'),
                        value: _developerEmail,
                        trailing: const Icon(
                          Icons.copy_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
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

class _SettingsSectionCard extends StatelessWidget {
  final BackgroundExtensionColors? bgColors;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const _SettingsSectionCard({
    required this.bgColors,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: bgColors?.onSurface ?? Theme.of(context).dividerColor,
        ),
      ),
      child: child,
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final textColors = Theme.of(context).extension<TextColors>();

    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppStyles.regular12().copyWith(color: textColors?.secondary),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppStyles.semiBold14().copyWith(color: textColors?.general),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}
