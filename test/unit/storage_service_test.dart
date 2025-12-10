import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/services/storage_service.dart';
import 'package:weather_app/core/models/weather_model.dart';
import 'package:weather_app/core/models/weather_alert_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('StorageService Tests', () {
    late StorageService storageService;

    setUp(() async {
      // Use in-memory SharedPreferences for testing
      SharedPreferences.setMockInitialValues({});
      storageService = StorageService();
    });

    test('TC-007: Save and retrieve favorite', () async {
      final weather = WeatherModel(
        cityName: 'London',
        country: 'GB',
        temperature: 15.5,
        feelsLike: 14.0,
        description: 'clear sky',
        icon: '01d',
        humidity: 65,
        windSpeed: 3.5,
        pressure: 1013,
        visibility: 10,
        dateTime: DateTime.now(),
      );

      // Save favorite
      await storageService.saveFavorite(weather);

      // Retrieve favorites
      final favorites = await storageService.getFavorites();
      expect(favorites.length, 1);
      expect(favorites[0].cityName, 'London');
    });

    test('TC-007: Prevent duplicate favorites', () async {
      final weather = WeatherModel(
        cityName: 'London',
        country: 'GB',
        temperature: 15.5,
        feelsLike: 14.0,
        description: 'clear sky',
        icon: '01d',
        humidity: 65,
        windSpeed: 3.5,
        pressure: 1013,
        visibility: 10,
        dateTime: DateTime.now(),
      );

      // Save same favorite twice
      await storageService.saveFavorite(weather);
      await storageService.saveFavorite(weather);

      // Should only have one
      final favorites = await storageService.getFavorites();
      expect(favorites.length, 1);
    });

    test('TC-008: Remove favorite', () async {
      final weather = WeatherModel(
        cityName: 'London',
        country: 'GB',
        temperature: 15.5,
        feelsLike: 14.0,
        description: 'clear sky',
        icon: '01d',
        humidity: 65,
        windSpeed: 3.5,
        pressure: 1013,
        visibility: 10,
        dateTime: DateTime.now(),
      );

      await storageService.saveFavorite(weather);
      await storageService.removeFavorite('London');

      final favorites = await storageService.getFavorites();
      expect(favorites, isEmpty);
    });

    test('TC-009: Add to history', () async {
      final weather = WeatherModel(
        cityName: 'Paris',
        country: 'FR',
        temperature: 20.0,
        feelsLike: 19.0,
        description: 'sunny',
        icon: '01d',
        humidity: 60,
        windSpeed: 2.5,
        pressure: 1015,
        visibility: 10,
        dateTime: DateTime.now(),
      );

      await storageService.addToHistory(weather);

      final history = await storageService.getHistory();
      expect(history.length, 1);
      expect(history[0].cityName, 'Paris');
    });

    test('TC-010: History limit (50 entries)', () async {
      // Add 51 entries
      for (int i = 0; i < 51; i++) {
        final weather = WeatherModel(
          cityName: 'City$i',
          country: 'US',
          temperature: 20.0,
          feelsLike: 19.0,
          description: 'test',
          icon: '01d',
          humidity: 60,
          windSpeed: 2.5,
          pressure: 1015,
          visibility: 10,
          dateTime: DateTime.now(),
        );
        await storageService.addToHistory(weather);
      }

      final history = await storageService.getHistory();
      expect(history.length, 50);
      // Most recent should be City50
      expect(history[0].cityName, 'City50');
      // Oldest should be City1
      expect(history[49].cityName, 'City1');
    });

    test('TC-017: Save and retrieve alert', () async {
      final alert = WeatherAlertModel(
        id: 'alert-1',
        cityName: 'London',
        condition: 'temperature',
        threshold: 25.0,
        createdAt: DateTime.now(),
      );

      await storageService.saveAlert(alert);

      final alerts = await storageService.getAlerts();
      expect(alerts.length, 1);
      expect(alerts[0].id, 'alert-1');
      expect(alerts[0].cityName, 'London');
    });

    test('TC-018: Remove alert', () async {
      final alert = WeatherAlertModel(
        id: 'alert-1',
        cityName: 'London',
        condition: 'temperature',
        threshold: 25.0,
        createdAt: DateTime.now(),
      );

      await storageService.saveAlert(alert);
      await storageService.removeAlert('alert-1');

      final alerts = await storageService.getAlerts();
      expect(alerts, isEmpty);
    });

    test('TC-101: Clear history', () async {
      final weather = WeatherModel(
        cityName: 'Test',
        country: 'US',
        temperature: 20.0,
        feelsLike: 19.0,
        description: 'test',
        icon: '01d',
        humidity: 60,
        windSpeed: 2.5,
        pressure: 1015,
        visibility: 10,
        dateTime: DateTime.now(),
      );

      await storageService.addToHistory(weather);
      await storageService.clearHistory();

      final history = await storageService.getHistory();
      expect(history, isEmpty);
    });
  });
}

