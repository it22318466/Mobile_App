import 'package:flutter/material.dart';
import 'dart:math' as math;

class AlertGauge extends StatelessWidget {
  final double value;
  final String condition;
  final double maxValue;

  const AlertGauge({
    super.key,
    required this.value,
    required this.condition,
    required this.maxValue,
  });

  Color _getConditionColor() {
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

  String _getUnit() {
    switch (condition.toLowerCase()) {
      case 'temperature':
        return '°C';
      case 'humidity':
        return '%';
      case 'wind':
        return 'm/s';
      case 'pressure':
        return 'hPa';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final conditionColor = _getConditionColor();
    final percentage = (value / maxValue).clamp(0.0, 1.0);
    final angle = percentage * 2 * math.pi - math.pi / 2; // Start from top

    return SizedBox(
      width: 100,
      height: 100,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background circle
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey[100],
            ),
          ),
          // Progress arc
          CustomPaint(
            size: const Size(100, 100),
            painter: GaugePainter(
              progress: percentage,
              color: conditionColor,
            ),
          ),
          // Center value
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value.toStringAsFixed(condition.toLowerCase() == 'temperature' || condition.toLowerCase() == 'wind' ? 1 : 0),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: conditionColor,
                ),
              ),
              Text(
                _getUnit(),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GaugePainter extends CustomPainter {
  final double progress;
  final Color color;

  GaugePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 10;

    // Draw the progress arc (semi-circle)
    final startAngle = -math.pi / 2; // Start from top
    final sweepAngle = math.pi * progress; // Sweep based on progress

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

