import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movie_explorer/app.dart';
import 'package:movie_explorer/app_routes.dart';
import 'package:movie_explorer/providers/auth_provider.dart';
import 'package:movie_explorer/screens/onboarding/onboarding_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('renders the Movie Explorer app shell', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      MovieExplorerApp(
        authProvider: AuthProvider(listenToAuthChanges: false),
        initialRoute: AppRoutes.onboarding,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byIcon(Icons.local_movies), findsOneWidget);
  });
}
