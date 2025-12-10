import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/models/weather_alert_model.dart';
import '../../../../core/providers/alerts_provider.dart';
import '../../../../core/providers/weather_provider.dart';
import 'alert_gauge.dart';

class AlertCard extends StatelessWidget {
  final WeatherAlertModel alert;

  const AlertCard({super.key, required this.alert});

  IconData _getConditionIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'temperature':
        return Icons.thermostat;
      case 'humidity':
        return Icons.water_drop;
      case 'wind':
        return Icons.air;
      case 'pressure':
        return Icons.compress;
      default:
        return Icons.warning;
    }
  }

  Color _getConditionColor(String condition) {
    switch (condition.toLowerCase()) {
      case 'temperature':
        return Colors.orange;
      case 'humidity':
        return Colors.blue;
      case 'wind':
        return Colors.grey;
      case 'pressure':
        return Colors.purple;
      default:
        return Colors.red;
    }
  }

  double _getMaxValue(String condition) {
    switch (condition.toLowerCase()) {
      case 'temperature':
        return 50.0; // Max 50°C
      case 'humidity':
        return 100.0; // Max 100%
      case 'wind':
        return 30.0; // Max 30 m/s
      case 'pressure':
        return 1050.0; // Max 1050 hPa
      default:
        return 100.0;
    }
  }

  String _getUnit(String condition) {
    switch (condition.toLowerCase()) {
      case 'temperature':
        return '°C';
      case 'humidity':
        return '%';
      case 'wind':
        return ' m/s';
      case 'pressure':
        return ' hPa';
      default:
        return '';
    }
  }

  Future<void> _checkAlert(BuildContext context) async {
    final weatherProvider = Provider.of<WeatherProvider>(context, listen: false);

    try {
      await weatherProvider.getWeatherByCity(alert.cityName);
      final weather = weatherProvider.currentWeather;

      if (weather != null) {
        bool triggered = false;
        String message = '';

        switch (alert.condition.toLowerCase()) {
          case 'temperature':
            if (weather.temperature > alert.threshold) {
              triggered = true;
              message = 'Temperature alert: ${weather.temperature.toStringAsFixed(1)}°C exceeds ${alert.threshold}°C';
            }
            break;
          case 'humidity':
            if (weather.humidity > alert.threshold) {
              triggered = true;
              message = 'Humidity alert: ${weather.humidity}% exceeds ${alert.threshold}%';
            }
            break;
          case 'wind':
            if (weather.windSpeed > alert.threshold) {
              triggered = true;
              message = 'Wind alert: ${weather.windSpeed.toStringAsFixed(1)} m/s exceeds ${alert.threshold} m/s';
            }
            break;
          case 'pressure':
            if (weather.pressure > alert.threshold) {
              triggered = true;
              message = 'Pressure alert: ${weather.pressure} hPa exceeds ${alert.threshold} hPa';
            }
            break;
        }

        if (triggered && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.orange,
              duration: const Duration(seconds: 4),
            ),
          );
        } else if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Alert conditions not met'),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error checking alert: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final conditionColor = _getConditionColor(alert.condition);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: conditionColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Gauge on the left
              AlertGauge(
                value: alert.threshold,
                condition: alert.condition,
                maxValue: _getMaxValue(alert.condition),
              ),
              const SizedBox(width: 16),
              // Content in the middle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            alert.cityName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: conditionColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${alert.condition.toUpperCase()}: Alert if > ${alert.threshold}${_getUnit(alert.condition)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: conditionColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          size: 12,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Created: ${DateFormat('MMM d, yyyy').format(alert.createdAt)}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Action buttons on the right
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.check_circle, color: Colors.green),
                      onPressed: () => _checkAlert(context),
                      tooltip: 'Check Alert',
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        Provider.of<AlertsProvider>(context, listen: false)
                            .removeAlert(alert.id);
                      },
                      tooltip: 'Delete Alert',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

