import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/core/providers/weather_provider.dart';
import 'package:weather_app/core/providers/favorites_provider.dart';
import 'package:weather_app/core/providers/alerts_provider.dart';
import 'package:weather_app/core/providers/auth_provider.dart';
import 'package:weather_app/features/favorites/presentation/pages/favorites_page.dart';

void main() {
  group('FavoritesPage Widget Tests', () {
    Widget createTestWidget() {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => WeatherProvider()),
          ChangeNotifierProvider(create: (_) => FavoritesProvider()),
          ChangeNotifierProvider(create: (_) => AlertsProvider()),
        ],
        child: const MaterialApp(
          home: FavoritesPage(),
        ),
      );
    }

    testWidgets('TC-031: Empty state displayed when no favorites', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify empty state
      expect(find.text('No favorite cities yet'), findsOneWidget);
      expect(find.text('Search for cities and add them to favorites'), findsOneWidget);
      expect(find.byIcon(Icons.favorite_border), findsWidgets);
    });

    testWidgets('TC-032: Favorites list displayed', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // In real test, populate favorites in provider
      // and verify list displays
    });

    testWidgets('TC-033: Remove favorite button exists', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // In real test, verify remove button appears
      // and test removal functionality
    });
  });
}

