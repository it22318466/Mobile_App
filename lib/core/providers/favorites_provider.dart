import 'package:flutter/foundation.dart';
import '../models/weather_model.dart';
import '../services/storage_service.dart';

class FavoritesProvider with ChangeNotifier {
  final StorageService _storageService = StorageService();
  List<WeatherModel> _favorites = [];
  bool _isLoading = false;

  List<WeatherModel> get favorites => _favorites;
  bool get isLoading => _isLoading;

  Future<void> loadFavorites() async {
    _isLoading = true;
    notifyListeners();

    _favorites = await _storageService.getFavorites();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addFavorite(WeatherModel weather) async {
    await _storageService.saveFavorite(weather);
    await loadFavorites();
  }

  Future<void> removeFavorite(String cityName) async {
    await _storageService.removeFavorite(cityName);
    await loadFavorites();
  }

  bool isFavorite(String cityName) {
    return _favorites.any((fav) => fav.cityName == cityName);
  }
}

