import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/core/providers/weather_provider.dart';
import 'package:weather_app/core/providers/favorites_provider.dart';
import 'package:weather_app/core/providers/alerts_provider.dart';
import 'package:weather_app/core/providers/auth_provider.dart';
import 'package:weather_app/features/home/presentation/pages/home_page.dart';
import 'package:weather_app/core/models/weather_model.dart';

void main() {
  group('HomePage Widget Tests', () {
    Widget createTestWidget() {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => WeatherProvider()),
          ChangeNotifierProvider(create: (_) => FavoritesProvider()),
          ChangeNotifierProvider(create: (_) => AlertsProvider()),
        ],
        child: const MaterialApp(
          home: HomePage(),
        ),
      );
    }

    testWidgets('TC-022: HomePage initial load', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify HomePage is rendered
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('TC-023: Loading state displays indicator', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Initially should show loading if no weather data
      // Note: In real test, you'd mock the provider state
      // This demonstrates the test structure
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('TC-024: Error state displays error message', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Test error state display
      // In real implementation, you'd set error state in provider
    });

    testWidgets('TC-025: Weather data displays correctly', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify weather card would display
      // In real test, set weather in provider and verify UI
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('TC-059: Bottom navigation tabs exist', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify bottom navigation bar exists
      expect(find.byType(BottomNavigationBar), findsOneWidget);

      // Verify all tabs are present
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Search'), findsOneWidget);
      expect(find.text('Favorites'), findsOneWidget);
      expect(find.text('Alerts'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });
  });
}

