import 'package:flutter/foundation.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';

class WeatherProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final LocationService _locationService = LocationService();
  final StorageService _storageService = StorageService();

  WeatherModel? _currentWeather;
  List<ForecastModel> _forecast = [];
  bool _isLoading = false;
  String? _error;
  List<WeatherModel> _searchResults = [];
  List<WeatherModel> _history = [];

  WeatherModel? get currentWeather => _currentWeather;
  List<ForecastModel> get forecast => _forecast;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<WeatherModel> get searchResults => _searchResults;
  List<WeatherModel> get history => _history;

  Future<void> getWeatherByCity(String cityName) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentWeather = await _apiService.getWeatherByCity(cityName);
      _forecast = await _apiService.getForecast(cityName);
      await _storageService.addToHistory(_currentWeather!);
      await loadHistory();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _currentWeather = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> getWeatherByLocation() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final position = await _locationService.getCurrentPosition();
      _currentWeather = await _apiService.getWeatherByLocation(
        position.latitude,
        position.longitude,
      );
      _forecast = await _apiService.getForecastByLocation(
        position.latitude,
        position.longitude,
      );
      await _storageService.addToHistory(_currentWeather!);
      await loadHistory();
      _error = null;
    } catch (e) {
      _error = e.toString();
      _currentWeather = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchCities(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _searchResults = await _apiService.searchCities(query);
    } catch (e) {
      _searchResults = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadHistory() async {
    _history = await _storageService.getHistory();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await _storageService.clearHistory();
    await loadHistory();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

