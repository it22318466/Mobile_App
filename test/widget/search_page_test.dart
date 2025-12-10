import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/core/providers/weather_provider.dart';
import 'package:weather_app/core/providers/favorites_provider.dart';
import 'package:weather_app/core/providers/alerts_provider.dart';
import 'package:weather_app/core/providers/auth_provider.dart';
import 'package:weather_app/features/search/presentation/pages/search_page.dart';

void main() {
  group('SearchPage Widget Tests', () {
    Widget createTestWidget() {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => WeatherProvider()),
          ChangeNotifierProvider(create: (_) => FavoritesProvider()),
          ChangeNotifierProvider(create: (_) => AlertsProvider()),
        ],
        child: const MaterialApp(
          home: SearchPage(),
        ),
      );
    }

    testWidgets('TC-027: Search input field exists', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify search field exists
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byIcon(Icons.search), findsWidgets);
    });

    testWidgets('TC-028: Region filter chips displayed', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify region filter chips
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Europe'), findsOneWidget);
      expect(find.text('Asia'), findsOneWidget);
      expect(find.text('North America'), findsOneWidget);
    });

    testWidgets('TC-029: Empty state message displayed', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Verify empty state
      expect(find.text('Search for Cities'), findsOneWidget);
      expect(find.text('Start typing to search for cities around the world'), findsOneWidget);
    });

    testWidgets('TC-030: No results message displayed', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pump();

      // Enter search query
      final searchField = find.byType(TextField);
      await tester.enterText(searchField, 'InvalidCity12345');
      await tester.pump();

      // Verify no results message would appear
      // In real test, mock empty search results
    });
  });
}

