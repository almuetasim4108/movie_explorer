import 'package:flutter/material.dart';

import '../../app_routes.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_primary_button.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Icon(Icons.local_movies, size: 96, color: colorScheme.primary),
              const SizedBox(height: 28),
              Text(
                l10n.t('app.name'),
                style: textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.t('onboarding.message'),
                style: textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              AppPrimaryButton(
                label: l10n.t('onboarding.login'),
                icon: Icons.login,
                onPressed: () {
                  Navigator.of(context).pushNamed(AppRoutes.login);
                },
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamed(AppRoutes.signup);
                },
                icon: const Icon(Icons.person_add_outlined),
                label: Text(l10n.t('onboarding.createAccount')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
