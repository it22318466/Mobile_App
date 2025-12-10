import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/weather_model.dart';
import '../models/weather_alert_model.dart';

class StorageService {
  static const String _favoritesKey = 'favorite_cities';
  static const String _alertsKey = 'weather_alerts';
  static const String _historyKey = 'weather_history';

  // Favorites
  Future<List<WeatherModel>> getFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final String? favoritesJson = prefs.getString(_favoritesKey);
    if (favoritesJson == null) return [];

    final List<dynamic> decoded = json.decode(favoritesJson);
    return decoded.map((item) => WeatherModel.fromJson(item)).toList();
  }

  Future<void> saveFavorite(WeatherModel weather) async {
    final favorites = await getFavorites();
    if (!favorites.any((fav) => fav.cityName == weather.cityName)) {
      favorites.add(weather);
      await _saveFavorites(favorites);
    }
  }

  Future<void> removeFavorite(String cityName) async {
    final favorites = await getFavorites();
    favorites.removeWhere((fav) => fav.cityName == cityName);
    await _saveFavorites(favorites);
  }

  Future<void> _saveFavorites(List<WeatherModel> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(
      favorites.map((fav) => fav.toJson()).toList(),
    );
    await prefs.setString(_favoritesKey, encoded);
  }

  // Alerts
  Future<List<WeatherAlertModel>> getAlerts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? alertsJson = prefs.getString(_alertsKey);
    if (alertsJson == null) return [];

    final List<dynamic> decoded = json.decode(alertsJson);
    return decoded.map((item) => WeatherAlertModel.fromJson(item)).toList();
  }

  Future<void> saveAlert(WeatherAlertModel alert) async {
    final alerts = await getAlerts();
    alerts.add(alert);
    await _saveAlerts(alerts);
  }

  Future<void> removeAlert(String alertId) async {
    final alerts = await getAlerts();
    alerts.removeWhere((alert) => alert.id == alertId);
    await _saveAlerts(alerts);
  }

  Future<void> _saveAlerts(List<WeatherAlertModel> alerts) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(
      alerts.map((alert) => alert.toJson()).toList(),
    );
    await prefs.setString(_alertsKey, encoded);
  }

  // History
  Future<List<WeatherModel>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? historyJson = prefs.getString(_historyKey);
    if (historyJson == null) return [];

    final List<dynamic> decoded = json.decode(historyJson);
    return decoded.map((item) => WeatherModel.fromJson(item)).toList();
  }

  Future<void> addToHistory(WeatherModel weather) async {
    final history = await getHistory();
    history.insert(0, weather);
    // Keep only last 50 entries
    if (history.length > 50) {
      history.removeRange(50, history.length);
    }
    await _saveHistory(history);
  }

  Future<void> _saveHistory(List<WeatherModel> history) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = json.encode(
      history.map((item) => item.toJson()).toList(),
    );
    await prefs.setString(_historyKey, encoded);
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }
}

