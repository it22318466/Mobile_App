import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_model.dart';
import '../models/forecast_model.dart';

class ApiService {
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String apiKey = 'e83793af0444d408e9885069f6e4f49b';

  Future<WeatherModel> getWeatherByCity(String cityName) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/weather?q=$cityName&appid=$apiKey&units=metric'),
      );

      if (response.statusCode == 200) {
        return WeatherModel.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load weather: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching weather: $e');
    }
  }

  Future<WeatherModel> getWeatherByLocation(double lat, double lon) async {
    try {
      final response = await http.get(
        Uri.parse(
            '$baseUrl/weather?lat=$lat&lon=$lon&appid=$apiKey&units=metric'),
      );

      if (response.statusCode == 200) {
        return WeatherModel.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load weather: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching weather: $e');
    }
  }

  Future<List<ForecastModel>> getForecast(String cityName) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/forecast?q=$cityName&appid=$apiKey&units=metric'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> list = data['list'] ?? [];
        return list.map((item) => ForecastModel.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load forecast: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching forecast: $e');
    }
  }

  Future<List<ForecastModel>> getForecastByLocation(
      double lat, double lon) async {
    try {
      final response = await http.get(
        Uri.parse(
            '$baseUrl/forecast?lat=$lat&lon=$lon&appid=$apiKey&units=metric'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> list = data['list'] ?? [];
        return list.map((item) => ForecastModel.fromJson(item)).toList();
      } else {
        throw Exception('Failed to load forecast: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching forecast: $e');
    }
  }

  Future<List<WeatherModel>> searchCities(String query) async {
    try {
      // Using OpenWeatherMap Geocoding API for city search
      final response = await http.get(
        Uri.parse(
            'https://api.openweathermap.org/geo/1.0/direct?q=$query&limit=5&appid=$apiKey'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        // Fetch weather for each city
        List<WeatherModel> cities = [];
        for (var city in data) {
          try {
            final weather = await getWeatherByLocation(
              city['lat'].toDouble(),
              city['lon'].toDouble(),
            );
            cities.add(weather);
          } catch (e) {
            continue;
          }
        }
        return cities;
      } else {
        throw Exception('Failed to search cities: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error searching cities: $e');
    }
  }
}
