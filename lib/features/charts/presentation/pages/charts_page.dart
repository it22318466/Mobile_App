import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/providers/weather_provider.dart';
import '../../../../core/models/forecast_model.dart';

class ChartsPage extends StatefulWidget {
  const ChartsPage({super.key});

  @override
  State<ChartsPage> createState() => _ChartsPageState();
}

class _ChartsPageState extends State<ChartsPage> {
  @override
  void initState() {
    super.initState();
    // Ensure forecast data is loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final weatherProvider = Provider.of<WeatherProvider>(context, listen: false);
      if (weatherProvider.forecast.isEmpty && weatherProvider.currentWeather != null) {
        // If we have current weather but no forecast, reload forecast
        weatherProvider.getWeatherByCity(weatherProvider.currentWeather!.cityName);
      } else if (weatherProvider.currentWeather == null) {
        // If no weather data at all, load by location
        weatherProvider.getWeatherByLocation();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Charts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              final weatherProvider = Provider.of<WeatherProvider>(context, listen: false);
              if (weatherProvider.currentWeather != null) {
                weatherProvider.getWeatherByCity(weatherProvider.currentWeather!.cityName);
              } else {
                weatherProvider.getWeatherByLocation();
              }
            },
            tooltip: 'Refresh Data',
          ),
        ],
      ),
      body: Consumer<WeatherProvider>(
        builder: (context, weatherProvider, child) {
          if (weatherProvider.isLoading && weatherProvider.forecast.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (weatherProvider.forecast.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bar_chart, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No forecast data available',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Please load weather data first',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      weatherProvider.getWeatherByLocation();
                    },
                    icon: const Icon(Icons.location_on),
                    label: const Text('Load Weather Data'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildTemperatureChart(weatherProvider.forecast),
                const SizedBox(height: 24),
                _buildHumidityChart(weatherProvider.forecast),
                const SizedBox(height: 24),
                _buildWindSpeedChart(weatherProvider.forecast),
                const SizedBox(height: 24),
                _buildPressureChart(weatherProvider.forecast),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTemperatureChart(List<ForecastModel> forecast) {
    // Get unique 3-hour intervals for next 24 hours (8 entries)
    final now = DateTime.now();
    final next24Hours = forecast
        .where((f) => f.date.isAfter(now.subtract(const Duration(hours: 1))))
        .take(8)
        .toList();

    if (next24Hours.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Temperature (24 Hours)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text('No data available'),
              ),
            ],
          ),
        ),
      );
    }

    // Remove duplicates by time
    final Map<String, ForecastModel> uniqueForecasts = {};
    for (var item in next24Hours) {
      final timeKey = '${item.date.day}-${item.date.hour}';
      if (!uniqueForecasts.containsKey(timeKey)) {
        uniqueForecasts[timeKey] = item;
      }
    }
    final uniqueHours = uniqueForecasts.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    if (uniqueHours.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Temperature (24 Hours)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text('No data available'),
              ),
            ],
          ),
        ),
      );
    }

    final temperatures = uniqueHours.map((f) => f.temperature).toList();
    final minTemp = temperatures.reduce((a, b) => a < b ? a : b);
    final maxTemp = temperatures.reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Temperature (24 Hours)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text('${value.toInt()}°');
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= 0 && value.toInt() < uniqueHours.length) {
                            final date = uniqueHours[value.toInt()].date;
                            return Text(
                              '${date.hour}:00',
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: uniqueHours.asMap().entries.map((entry) {
                        return FlSpot(
                          entry.key.toDouble(),
                          entry.value.temperature,
                        );
                      }).toList(),
                      isCurved: true,
                      color: Colors.orange,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.orange.withOpacity(0.2),
                      ),
                    ),
                  ],
                  minY: minTemp - 5,
                  maxY: maxTemp + 5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHumidityChart(List<ForecastModel> forecast) {
    // Group by day and calculate average humidity per day
    final Map<String, List<ForecastModel>> dailyGroups = {};
    for (var item in forecast) {
      final dateKey = '${item.date.year}-${item.date.month}-${item.date.day}';
      if (!dailyGroups.containsKey(dateKey)) {
        dailyGroups[dateKey] = [];
      }
      dailyGroups[dateKey]!.add(item);
    }

    // Calculate average humidity for each day and take one representative forecast
    final List<ForecastModel> next5Days = [];
    final sortedKeys = dailyGroups.keys.toList()..sort();
    
    for (var dateKey in sortedKeys.take(5)) {
      final dayForecasts = dailyGroups[dateKey]!;
      // Find forecast closest to 12:00 (midday)
      ForecastModel? representative = dayForecasts.firstWhere(
        (f) => f.date.hour >= 12 && f.date.hour < 15,
        orElse: () => dayForecasts[dayForecasts.length ~/ 2],
      );
      next5Days.add(representative);
    }

    if (next5Days.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Humidity (5 Days)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text('No data available'),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Humidity (5 Days)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text('${value.toInt()}%');
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= 0 && value.toInt() < next5Days.length) {
                            final date = next5Days[value.toInt()].date;
                            return Text(
                              '${date.day}/${date.month}',
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  barGroups: next5Days.asMap().entries.map((entry) {
                    return BarChartGroupData(
                      x: entry.key,
                      barRods: [
                        BarChartRodData(
                          toY: entry.value.humidity.toDouble(),
                          color: Colors.blue,
                          width: 20,
                        ),
                      ],
                    );
                  }).toList(),
                  maxY: 100,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWindSpeedChart(List<ForecastModel> forecast) {
    // Group by day and get representative forecast per day
    final Map<String, List<ForecastModel>> dailyGroups = {};
    for (var item in forecast) {
      final dateKey = '${item.date.year}-${item.date.month}-${item.date.day}';
      if (!dailyGroups.containsKey(dateKey)) {
        dailyGroups[dateKey] = [];
      }
      dailyGroups[dateKey]!.add(item);
    }

    // Get one representative forecast per day (prefer midday)
    final List<ForecastModel> next5Days = [];
    final sortedKeys = dailyGroups.keys.toList()..sort();
    
    for (var dateKey in sortedKeys.take(5)) {
      final dayForecasts = dailyGroups[dateKey]!;
      // Find forecast closest to 12:00 (midday)
      ForecastModel? representative = dayForecasts.firstWhere(
        (f) => f.date.hour >= 12 && f.date.hour < 15,
        orElse: () => dayForecasts[dayForecasts.length ~/ 2],
      );
      next5Days.add(representative);
    }

    if (next5Days.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Wind Speed (5 Days)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text('No data available'),
              ),
            ],
          ),
        ),
      );
    }

    final windSpeeds = next5Days.map((f) => f.windSpeed).toList();
    final maxWind = windSpeeds.reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Wind Speed (5 Days)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text('${value.toStringAsFixed(1)}');
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= 0 && value.toInt() < next5Days.length) {
                            final date = next5Days[value.toInt()].date;
                            return Text(
                              '${date.day}/${date.month}',
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: next5Days.asMap().entries.map((entry) {
                        return FlSpot(
                          entry.key.toDouble(),
                          entry.value.windSpeed,
                        );
                      }).toList(),
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.green.withOpacity(0.2),
                      ),
                    ),
                  ],
                  minY: 0,
                  maxY: maxWind + 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPressureChart(List<ForecastModel> forecast) {
    // Group by day and get representative forecast per day
    final Map<String, List<ForecastModel>> dailyGroups = {};
    for (var item in forecast) {
      final dateKey = '${item.date.year}-${item.date.month}-${item.date.day}';
      if (!dailyGroups.containsKey(dateKey)) {
        dailyGroups[dateKey] = [];
      }
      dailyGroups[dateKey]!.add(item);
    }

    // Get one representative forecast per day (prefer midday)
    final List<ForecastModel> next5Days = [];
    final sortedKeys = dailyGroups.keys.toList()..sort();
    
    for (var dateKey in sortedKeys.take(5)) {
      final dayForecasts = dailyGroups[dateKey]!;
      // Find forecast closest to 12:00 (midday)
      ForecastModel? representative = dayForecasts.firstWhere(
        (f) => f.date.hour >= 12 && f.date.hour < 15,
        orElse: () => dayForecasts[dayForecasts.length ~/ 2],
      );
      next5Days.add(representative);
    }

    if (next5Days.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pressure (5 Days)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text('No data available'),
              ),
            ],
          ),
        ),
      );
    }

    final pressures = next5Days.map((f) => f.pressure).toList();
    final minPressure = pressures.reduce((a, b) => a < b ? a : b);
    final maxPressure = pressures.reduce((a, b) => a > b ? a : b);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pressure (5 Days)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: true),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 50,
                        getTitlesWidget: (value, meta) {
                          return Text('${value.toInt()}');
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= 0 && value.toInt() < next5Days.length) {
                            final date = next5Days[value.toInt()].date;
                            return Text(
                              '${date.day}/${date.month}',
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: next5Days.asMap().entries.map((entry) {
                        return FlSpot(
                          entry.key.toDouble(),
                          entry.value.pressure.toDouble(),
                        );
                      }).toList(),
                      isCurved: true,
                      color: Colors.purple,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.purple.withOpacity(0.2),
                      ),
                    ),
                  ],
                  minY: minPressure - 10,
                  maxY: maxPressure + 10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

