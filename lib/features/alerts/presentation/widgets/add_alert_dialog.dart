import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/alerts_provider.dart';
import '../../../../core/models/weather_alert_model.dart';

class AddAlertDialog extends StatefulWidget {
  const AddAlertDialog({super.key});

  @override
  State<AddAlertDialog> createState() => _AddAlertDialogState();
}

class _AddAlertDialogState extends State<AddAlertDialog> {
  final _formKey = GlobalKey<FormState>();
  final _cityController = TextEditingController();
  String _selectedCondition = 'Temperature';
  final _thresholdController = TextEditingController();

  final List<String> _conditions = [
    'Temperature',
    'Humidity',
    'Wind',
    'Pressure',
  ];

  String _getUnit() {
    switch (_selectedCondition) {
      case 'Temperature':
        return '°C';
      case 'Humidity':
        return '%';
      case 'Wind':
        return ' m/s';
      case 'Pressure':
        return ' hPa';
      default:
        return '';
    }
  }

  @override
  void dispose() {
    _cityController.dispose();
    _thresholdController.dispose();
    super.dispose();
  }

  void _saveAlert() {
    if (_formKey.currentState!.validate()) {
      // Remove unit suffix if present before parsing
      String thresholdText = _thresholdController.text.trim();
      if (_selectedCondition == 'Temperature' && thresholdText.endsWith('°C')) {
        thresholdText = thresholdText.replaceAll('°C', '').trim();
      } else if (_selectedCondition == 'Humidity' && thresholdText.endsWith('%')) {
        thresholdText = thresholdText.replaceAll('%', '').trim();
      } else if (_selectedCondition == 'Wind' && thresholdText.endsWith('m/s')) {
        thresholdText = thresholdText.replaceAll('m/s', '').trim();
      } else if (_selectedCondition == 'Pressure' && thresholdText.endsWith('hPa')) {
        thresholdText = thresholdText.replaceAll('hPa', '').trim();
      }
      
      final alert = WeatherAlertModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        cityName: _cityController.text.trim(),
        condition: _selectedCondition,
        threshold: double.parse(thresholdText),
        createdAt: DateTime.now(),
      );

      Provider.of<AlertsProvider>(context, listen: false).addAlert(alert);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create Weather Alert'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _cityController,
                decoration: const InputDecoration(
                  labelText: 'City Name',
                  hintText: 'Enter city name',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a city name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCondition,
                decoration: const InputDecoration(
                  labelText: 'Condition',
                ),
                items: _conditions.map((condition) {
                  return DropdownMenuItem(
                    value: condition,
                    child: Text(condition),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCondition = value!;
                    // Clear threshold when condition changes
                    _thresholdController.clear();
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _thresholdController,
                decoration: InputDecoration(
                  labelText: 'Threshold',
                  hintText: _selectedCondition == 'Temperature'
                      ? 'e.g., 30'
                      : _selectedCondition == 'Humidity'
                          ? 'e.g., 80'
                          : _selectedCondition == 'Wind'
                              ? 'e.g., 10'
                              : 'e.g., 1013',
                  suffixText: _getUnit(),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a threshold value';
                  }
                  // Remove unit for validation if present
                  String cleanValue = value.trim();
                  if (_selectedCondition == 'Temperature' && cleanValue.endsWith('°C')) {
                    cleanValue = cleanValue.replaceAll('°C', '').trim();
                  } else if (_selectedCondition == 'Humidity' && cleanValue.endsWith('%')) {
                    cleanValue = cleanValue.replaceAll('%', '').trim();
                  } else if (_selectedCondition == 'Wind' && cleanValue.endsWith('m/s')) {
                    cleanValue = cleanValue.replaceAll('m/s', '').trim();
                  } else if (_selectedCondition == 'Pressure' && cleanValue.endsWith('hPa')) {
                    cleanValue = cleanValue.replaceAll('hPa', '').trim();
                  }
                  if (double.tryParse(cleanValue) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saveAlert,
          child: const Text('Create'),
        ),
      ],
    );
  }
}

