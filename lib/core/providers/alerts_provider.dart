import 'package:flutter/foundation.dart';
import '../models/weather_alert_model.dart';
import '../services/storage_service.dart';

class AlertsProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();
  List<WeatherAlertModel> _alerts = [];
  bool _isLoading = false;

  List<WeatherAlertModel> get alerts => _alerts;
  bool get isLoading => _isLoading;

  Future<void> loadAlerts() async {
    _isLoading = true;
    notifyListeners();

    _alerts = await _storageService.getAlerts();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addAlert(WeatherAlertModel alert) async {
    await _storageService.saveAlert(alert);
    await loadAlerts();
  }

  Future<void> removeAlert(String alertId) async {
    await _storageService.removeAlert(alertId);
    await loadAlerts();
  }

  List<WeatherAlertModel> getActiveAlerts() {
    return _alerts.where((alert) => alert.isActive).toList();
  }
}

