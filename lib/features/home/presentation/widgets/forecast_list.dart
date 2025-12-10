import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/models/forecast_model.dart';

class ForecastList extends StatelessWidget {
  final List<ForecastModel> forecast;

  const ForecastList({super.key, required this.forecast});

  @override
  Widget build(BuildContext context) {
    if (forecast.isEmpty) {
      return const Center(child: Text('No forecast data available'));
    }

    // Group forecast by date and show one per day
    final Map<String, ForecastModel> dailyForecast = {};
    for (var item in forecast) {
      final dateKey = DateFormat('yyyy-MM-dd').format(item.date);
      if (!dailyForecast.containsKey(dateKey) ||
          item.date.hour >= 12 && item.date.hour < 18) {
        dailyForecast[dateKey] = item;
      }
    }

    final sortedForecast = dailyForecast.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return SizedBox(
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: sortedForecast.length,
        itemBuilder: (context, index) {
          final item = sortedForecast[index];
          final isToday = DateFormat('yyyy-MM-dd').format(item.date) == 
                          DateFormat('yyyy-MM-dd').format(DateTime.now());
          
          return Container(
            width: 120,
            margin: const EdgeInsets.only(right: 12),
            child: Card(
              elevation: isToday ? 6 : 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: isToday 
                    ? BorderSide(color: Theme.of(context).primaryColor, width: 2)
                    : BorderSide.none,
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: isToday
                      ? LinearGradient(
                          colors: [
                            Theme.of(context).primaryColor.withOpacity(0.1),
                            Theme.of(context).primaryColor.withOpacity(0.05),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : null,
                  borderRadius: BorderRadius.circular(16),
                ),
                  child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isToday)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                          DateFormat('EEE').format(item.date),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      const SizedBox(height: 8),
                      CachedNetworkImage(
                        imageUrl: 'https://openweathermap.org/img/wn/${item.icon}.png',
                        width: 50,
                        height: 50,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${item.temperature.toStringAsFixed(0)}°C',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: isToday ? Theme.of(context).primaryColor : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.arrow_downward,
                            size: 12,
                            color: Colors.blue[400],
                          ),
                          Text(
                            '${item.minTemp.toStringAsFixed(0)}°',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.blue[400],
                            ),
                          ),
                          const Text(' / ', style: TextStyle(fontSize: 11)),
                          Icon(
                            Icons.arrow_upward,
                            size: 12,
                            color: Colors.red[400],
                          ),
                          Text(
                            '${item.maxTemp.toStringAsFixed(0)}°',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.red[400],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

