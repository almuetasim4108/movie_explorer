import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app_routes.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/app_snack_bar.dart';
import '../../widgets/movie_navigation_bar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.logout();

    if (!context.mounted) {
      return;
    }

    if (!authProvider.isAuthenticated) {
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
      return;
    }

    AppSnackBar.show(
      context,
      icon: Icons.error_outline,
      message: context.l10n.t(authProvider.errorKey ?? 'error.logoutFailed'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.t('settings.title'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SettingsSection(
                title: l10n.t('settings.account'),
                children: [
                  ListTile(
                    leading: const Icon(Icons.account_circle_outlined),
                    title: Text(l10n.t('settings.loggedInAs')),
                    subtitle: Text(
                      authProvider.user?.email ?? l10n.t('common.signedIn'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SettingsSection(
                title: l10n.t('settings.preferences'),
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: Text(l10n.t('settings.darkMode')),
                    value: themeProvider.isDarkMode,
                    onChanged: themeProvider.setDarkMode,
                  ),
                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    child: DropdownButtonFormField<Locale>(
                      key: ValueKey(localeProvider.locale.languageCode),
                      initialValue: localeProvider.locale,
                      decoration: InputDecoration(
                        labelText: l10n.t('settings.language'),
                        prefixIcon: const Icon(Icons.language),
                      ),
                      items: LocaleProvider.supportedLocales.map((locale) {
                        return DropdownMenuItem(
                          value: locale,
                          child: Text(
                            AppLocalizations.languageName(locale.languageCode),
                          ),
                        );
                      }).toList(),
                      onChanged: (locale) {
                        if (locale != null) {
                          localeProvider.setLocale(locale);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: authProvider.isLoading
                    ? null
                    : () => _logout(context),
                icon: const Icon(Icons.logout),
                label: Text(l10n.t('common.logout')),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const MovieNavigationBar(selectedIndex: 2),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Text(
            title,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      ],
    );
  }
}
