class WeatherAlertModel {
  final String id;
  final String cityName;
  final String condition;
  final double threshold;
  final bool isActive;
  final DateTime createdAt;

  WeatherAlertModel({
    required this.id,
    required this.cityName,
    required this.condition,
    required this.threshold,
    this.isActive = true,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'cityName': cityName,
      'condition': condition,
      'threshold': threshold,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory WeatherAlertModel.fromJson(Map<String, dynamic> json) {
    return WeatherAlertModel(
      id: json['id'] ?? '',
      cityName: json['cityName'] ?? '',
      condition: json['condition'] ?? '',
      threshold: (json['threshold'] ?? 0).toDouble(),
      isActive: json['isActive'] ?? true,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

