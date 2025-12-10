import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/alerts_provider.dart';
import '../widgets/alert_card.dart';
import '../widgets/add_alert_dialog.dart';

class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weather Alerts'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => const AddAlertDialog(),
                );
              },
              tooltip: 'Create Alert',
            ),
          ),
        ],
      ),
      body: Consumer<AlertsProvider>(
        builder: (context, alertsProvider, child) {
          if (alertsProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (alertsProvider.alerts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.notifications_off,
                      size: 64,
                      color: Colors.orange[300],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No weather alerts',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      'Create alerts to get notified about weather conditions',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => const AddAlertDialog(),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Create Alert'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => alertsProvider.loadAlerts(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: alertsProvider.alerts.length,
              itemBuilder: (context, index) {
                final alert = alertsProvider.alerts[index];
                return AlertCard(alert: alert);
              },
            ),
          );
        },
      ),
    );
  }
}

