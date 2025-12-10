import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/providers/weather_provider.dart';
import '../../../../core/models/forecast_model.dart';
import '../widgets/forecast_chart.dart';

class ForecastPage extends StatelessWidget {
  const ForecastPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detailed Forecast'),
      ),
      body: Consumer<WeatherProvider>(
        builder: (context, weatherProvider, child) {
          if (weatherProvider.forecast.isEmpty) {
            return const Center(child: Text('No forecast data available'));
          }

          // Group forecast by date
          final Map<String, List<ForecastModel>> groupedForecast = {};
          for (var item in weatherProvider.forecast) {
            final dateKey = DateFormat('yyyy-MM-dd').format(item.date);
            if (!groupedForecast.containsKey(dateKey)) {
              groupedForecast[dateKey] = [];
            }
            groupedForecast[dateKey]!.add(item);
          }

          final sortedDates = groupedForecast.keys.toList()..sort();

          return Column(
            children: [
              // Temperature Chart
              const Padding(
                padding: EdgeInsets.all(16),
                child: ForecastChart(),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: sortedDates.length,
                  itemBuilder: (context, index) {
                    final date = sortedDates[index];
                    final forecasts = groupedForecast[date]!;
                    final dayForecast = forecasts.first;

                    final isToday = DateFormat('yyyy-MM-dd').format(dayForecast.date) == 
                                    DateFormat('yyyy-MM-dd').format(DateTime.now());
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      elevation: isToday ? 4 : 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: isToday
                            ? BorderSide(
                                color: Theme.of(context).primaryColor,
                                width: 2,
                              )
                            : BorderSide.none,
                      ),
                      child: ExpansionTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: CachedNetworkImage(
                            imageUrl: 'https://openweathermap.org/img/wn/${dayForecast.icon}.png',
                            width: 50,
                            height: 50,
                          ),
                        ),
                        title: Row(
                          children: [
                            if (isToday)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).primaryColor,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  'TODAY',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )
                            else
                              Text(
                                DateFormat('EEEE').format(dayForecast.date),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            const SizedBox(width: 8),
                            Text(
                              DateFormat('MMM d').format(dayForecast.date),
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            children: [
                              Icon(
                                Icons.arrow_downward,
                                size: 14,
                                color: Colors.blue[400],
                              ),
                              Text(
                                '${dayForecast.minTemp.toStringAsFixed(0)}°',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.blue[400],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text(' / ', style: TextStyle(fontSize: 12)),
                              Icon(
                                Icons.arrow_upward,
                                size: 14,
                                color: Colors.red[400],
                              ),
                              Text(
                                '${dayForecast.maxTemp.toStringAsFixed(0)}°',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.red[400],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Text(' • ', style: TextStyle(fontSize: 12)),
                              Expanded(
                                child: Text(
                                  dayForecast.description,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        children: forecasts.map((forecast) {
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              border: Border(
                                top: BorderSide(color: Colors.grey[200]!),
                              ),
                            ),
                            child: ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: CachedNetworkImage(
                                  imageUrl: 'https://openweathermap.org/img/wn/${forecast.icon}.png',
                                  width: 30,
                                  height: 30,
                                ),
                              ),
                              title: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).primaryColor.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      DateFormat('HH:mm').format(forecast.date),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Theme.of(context).primaryColor,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      forecast.description,
                                      style: const TextStyle(fontSize: 14),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.thermostat,
                                        size: 16,
                                        color: forecast.temperature > 20
                                            ? Colors.orange
                                            : Colors.blue,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${forecast.temperature.toStringAsFixed(0)}°C',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.air,
                                        size: 12,
                                        color: Colors.grey[600],
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${forecast.windSpeed.toStringAsFixed(1)} m/s',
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
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

