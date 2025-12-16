import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class LineChartSample10 extends StatefulWidget {
  LineChartSample10({super.key});

  final accelXColor = Colors.red;
  final accelYColor = Colors.green;
  final accelZColor = Colors.blue;

  @override
  State<LineChartSample10> createState() => _LineChartSample10State();
}

class _LineChartSample10State extends State<LineChartSample10> {
  final limitCount = 30;
  final accelXPoints = <FlSpot>[];
  final accelYPoints = <FlSpot>[];
  final accelZPoints = <FlSpot>[];

  double xValue = 0;
  double step = 1;

  late Stream<DatabaseEvent> _sensorStream;

  @override
  void initState() {
    super.initState();

    // Listen to RTDB node
    _sensorStream = FirebaseDatabase.instance.ref("MPU6050").onValue;

    _sensorStream.listen((DatabaseEvent event) {
      final data = event.snapshot.value;

      if (data != null && data is Map) {
        // Expecting something like {x: 0.12, y: -0.34, z: 9.81}
        final double x = (data['accelX'] as num).toDouble();
        final double y = (data['accelY'] as num).toDouble();
        final double z = (data['accelZ'] as num).toDouble();

        setState(() {
          // Keep only last N points
          while (accelXPoints.length > limitCount) {
            accelXPoints.removeAt(0);
            accelYPoints.removeAt(0);
            accelZPoints.removeAt(0);
          }

          accelXPoints.add(FlSpot(xValue, x));
          accelYPoints.add(FlSpot(xValue, y));
          accelZPoints.add(FlSpot(xValue, z));

          xValue += step;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return accelYPoints.isNotEmpty
        ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 12),
              AspectRatio(
                aspectRatio: 1.5,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: LineChart(
                    LineChartData(
                      minY: -10,
                      maxY: 10,
                      minX: accelXPoints.first.x,
                      maxX: accelXPoints.last.x,
                      lineTouchData: const LineTouchData(enabled: false),
                      clipData: const FlClipData.all(),
                      gridData: const FlGridData(
                        show: true,
                        drawVerticalLine: false,
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        accelXLine(accelXPoints),
                        accelYLine(accelYPoints),
                        accelZLine(accelZPoints),
                      ],
                      titlesData: const FlTitlesData(show: false),
                    ),
                  ),
                ),
              ),
              Text(
                'Chart Values:',
                style: const TextStyle(
                  color: Color(0xFFF0EBD8),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'X-Accelleration: ${accelXPoints.last.y.toStringAsFixed(1)}',
                style: TextStyle(
                  color: widget.accelXColor,
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
              Text(
                'Y-Acceleration: ${accelYPoints.last.y.toStringAsFixed(1)}',
                style: TextStyle(
                  color: widget.accelYColor,
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
              Text(
                'Z-Acceleration: ${accelZPoints.last.y.toStringAsFixed(1)}',
                style: TextStyle(
                  color: widget.accelZColor,
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
            ],
          )
        : Container();
  }

  LineChartBarData accelXLine(List<FlSpot> points) {
    return LineChartBarData(
      spots: points,
      dotData: const FlDotData(show: false),
      gradient: LinearGradient(
        colors: [widget.accelXColor.withValues(alpha: 0), widget.accelXColor],
        stops: const [0.1, 1.0],
      ),
      barWidth: 4,
      isCurved: false,
    );
  }

  LineChartBarData accelYLine(List<FlSpot> points) {
    return LineChartBarData(
      spots: points,
      dotData: const FlDotData(show: false),
      gradient: LinearGradient(
        colors: [widget.accelYColor.withValues(alpha: 0), widget.accelYColor],
        stops: const [0.1, 1.0],
      ),
      barWidth: 4,
      isCurved: false,
    );
  }

  LineChartBarData accelZLine(List<FlSpot> points) {
    return LineChartBarData(
      spots: points,
      dotData: const FlDotData(show: false),
      gradient: LinearGradient(
        colors: [widget.accelZColor.withValues(alpha: 0), widget.accelZColor],
        stops: const [0.1, 1.0],
      ),
      barWidth: 4,
      isCurved: false,
    );
  }

  @override
  void dispose() {
    super.dispose();
  }
}
