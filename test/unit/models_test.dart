import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/models/weather_model.dart';
import 'package:weather_app/core/models/forecast_model.dart';
import 'package:weather_app/core/models/weather_alert_model.dart';

void main() {
  group('Model Tests', () {
    group('WeatherModel Tests', () {
      test('TC-001: WeatherModel JSON Serialization', () {
        final json = {
          'name': 'London',
          'sys': {'country': 'GB'},
          'main': {
            'temp': 15.5,
            'feels_like': 14.0,
            'humidity': 65,
            'pressure': 1013,
          },
          'weather': [
            {
              'description': 'clear sky',
              'icon': '01d',
            }
          ],
          'wind': {'speed': 3.5},
          'visibility': 10000,
          'coord': {'lat': 51.5074, 'lon': -0.1278},
        };

        final model = WeatherModel.fromJson(json);
        expect(model.cityName, 'London');
        expect(model.country, 'GB');
        expect(model.temperature, 15.5);
        expect(model.feelsLike, 14.0);
        expect(model.humidity, 65);
        expect(model.pressure, 1013);
        expect(model.description, 'clear sky');
        expect(model.icon, '01d');
        expect(model.windSpeed, 3.5);
        expect(model.visibility, 10);
        expect(model.latitude, 51.5074);
        expect(model.longitude, -0.1278);

        // Test serialization back to JSON
        final serialized = model.toJson();
        expect(serialized['name'], 'London');
        expect(serialized['sys']['country'], 'GB');
        expect(serialized['main']['temp'], 15.5);
      });

      test('TC-001: WeatherModel handles missing fields', () {
        final json = {
          'name': 'Test City',
          'sys': {'country': 'US'},
          'main': {'temp': 20.0},
          'weather': [{'description': 'test', 'icon': '01d'}],
          'wind': {},
          'visibility': 5000,
        };

        final model = WeatherModel.fromJson(json);
        expect(model.cityName, 'Test City');
        expect(model.temperature, 20.0);
        // Missing fields should have default values
        expect(model.feelsLike, 0.0);
        expect(model.humidity, 0);
      });
    });

    group('ForecastModel Tests', () {
      test('TC-002: ForecastModel JSON Parsing', () {
        final json = {
          'dt': 1640995200, // Unix timestamp
          'main': {
            'temp': 18.5,
            'temp_min': 15.0,
            'temp_max': 22.0,
            'humidity': 70,
            'pressure': 1015,
          },
          'weather': [
            {
              'description': 'partly cloudy',
              'icon': '02d',
            }
          ],
          'wind': {'speed': 4.2},
        };

        final model = ForecastModel.fromJson(json);
        expect(model.temperature, 18.5);
        expect(model.minTemp, 15.0);
        expect(model.maxTemp, 22.0);
        expect(model.humidity, 70);
        expect(model.pressure, 1015);
        expect(model.description, 'partly cloudy');
        expect(model.icon, '02d');
        expect(model.windSpeed, 4.2);
        expect(model.date, isA<DateTime>());
      });

      test('TC-002: ForecastModel handles missing fields', () {
        final json = {
          'dt': 1640995200,
          'main': {'temp': 20.0},
          'weather': [{'description': 'test', 'icon': '01d'}],
          'wind': {},
        };

        final model = ForecastModel.fromJson(json);
        expect(model.temperature, 20.0);
        expect(model.minTemp, 0.0);
        expect(model.maxTemp, 0.0);
        expect(model.humidity, 0);
      });
    });

    group('WeatherAlertModel Tests', () {
      test('TC-003: WeatherAlertModel Serialization', () {
        final alert = WeatherAlertModel(
          id: 'alert-1',
          cityName: 'London',
          condition: 'temperature',
          threshold: 25.0,
          isActive: true,
          createdAt: DateTime(2024, 1, 1, 12, 0),
        );

        final json = alert.toJson();
        expect(json['id'], 'alert-1');
        expect(json['cityName'], 'London');
        expect(json['condition'], 'temperature');
        expect(json['threshold'], 25.0);
        expect(json['isActive'], true);
        expect(json['createdAt'], isA<String>());

        // Test deserialization
        final deserialized = WeatherAlertModel.fromJson(json);
        expect(deserialized.id, 'alert-1');
        expect(deserialized.cityName, 'London');
        expect(deserialized.condition, 'temperature');
        expect(deserialized.threshold, 25.0);
        expect(deserialized.isActive, true);
      });

      test('TC-003: WeatherAlertModel default values', () {
        final alert = WeatherAlertModel(
          id: 'alert-2',
          cityName: 'Paris',
          condition: 'humidity',
          threshold: 80.0,
          createdAt: DateTime.now(),
        );

        expect(alert.isActive, true); // Default value
      });
    });
  });
}

