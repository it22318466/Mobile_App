// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:weather_app/main.dart';
import 'package:weather_app/core/providers/weather_provider.dart';
import 'package:weather_app/core/providers/favorites_provider.dart';
import 'package:weather_app/core/providers/alerts_provider.dart';
import 'package:weather_app/core/providers/auth_provider.dart';

void main() {
  group('App Smoke Tests', () {
    testWidgets('TC-000: Weather app smoke test', (WidgetTester tester) async {
      // Build our app and trigger a frame.
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AuthProvider()),
            ChangeNotifierProvider(create: (_) => WeatherProvider()),
            ChangeNotifierProvider(create: (_) => FavoritesProvider()),
            ChangeNotifierProvider(create: (_) => AlertsProvider()),
          ],
          child: const WeatherApp(),
        ),
      );

      // Verify that the app loads
      await tester.pump();
      expect(find.byType(WeatherApp), findsOneWidget);
    });

    testWidgets('TC-000: App providers initialized', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => AuthProvider()),
            ChangeNotifierProvider(create: (_) => WeatherProvider()),
            ChangeNotifierProvider(create: (_) => FavoritesProvider()),
            ChangeNotifierProvider(create: (_) => AlertsProvider()),
          ],
          child: const WeatherApp(),
        ),
      );

      await tester.pump();

      // Verify providers are accessible
      final context = tester.element(find.byType(WeatherApp));
      expect(context.read<WeatherProvider>(), isNotNull);
      expect(context.read<FavoritesProvider>(), isNotNull);
      expect(context.read<AlertsProvider>(), isNotNull);
      expect(context.read<AuthProvider>(), isNotNull);
    });
  });
}
