import 'package:flutter/material.dart';

import '../../../core/di.dart';
import '../../../core/presentation/drawer_menu_button.dart';
import '../../../core/presentation/locale_controller.dart';
import '../../../l10n/app_localizations.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage(this.deps, {super.key});

  final AppDeps deps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: drawerMenuButton(context),
        title: Text(l10n.settings),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.language),
              title: Text(l10n.language),
              subtitle: Text(_languageName(l10n, deps.locale.locale)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                isScrollControlled: true,
                builder: (_) => _LanguageSheet(deps),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(deps.theme.icon),
              title: Text(l10n.theme),
              subtitle: Text(_themeName(l10n, deps.theme.label)),
              trailing: const Icon(Icons.chevron_right),
              onTap: deps.theme.cycle,
            ),
          ),
        ],
      ),
    );
  }

  String _languageName(AppLocalizations l10n, Locale locale) {
    return switch (locale.languageCode) {
      'ar' => l10n.arabic,
      'fr' => l10n.french,
      _ => l10n.english,
    };
  }

  String _themeName(AppLocalizations l10n, String label) {
    return switch (label) {
      'System' || 'Système' || 'النظام' => l10n.themeSystem,
      'Dark' || 'Sombre' || 'داكن' => l10n.themeDark,
      _ => l10n.themeLight,
    };
  }
}

class _LanguageSheet extends StatelessWidget {
  const _LanguageSheet(this.deps);

  final AppDeps deps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.language,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            for (final locale in LocaleController.supportedLocales)
              RadioListTile<Locale>(
                value: locale,
                groupValue: deps.locale.locale,
                title: Text(switch (locale.languageCode) {
                  'ar' => l10n.arabic,
                  'fr' => l10n.french,
                  _ => l10n.english,
                }),
                onChanged: (value) async {
                  if (value == null) return;
                  await deps.locale.setLocale(value);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }
}
