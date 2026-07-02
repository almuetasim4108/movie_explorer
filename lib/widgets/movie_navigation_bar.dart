import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../l10n/app_localizations.dart';

class MovieNavigationBar extends StatelessWidget {
  const MovieNavigationBar({super.key, required this.selectedIndex});

  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        if (index == selectedIndex) {
          return;
        }

        final route = switch (index) {
          0 => AppRoutes.home,
          1 => AppRoutes.favorites,
          _ => AppRoutes.settings,
        };

        Navigator.of(context).pushReplacementNamed(route);
      },
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.home_outlined),
          selectedIcon: const Icon(Icons.home),
          label: l10n.t('common.home'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.favorite_border),
          selectedIcon: const Icon(Icons.favorite),
          label: l10n.t('favorites.title'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.settings_outlined),
          selectedIcon: const Icon(Icons.settings),
          label: l10n.t('common.settings'),
        ),
      ],
    );
  }
}
