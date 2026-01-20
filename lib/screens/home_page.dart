import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:uas/models/sensor_data.dart';
import 'package:uas/widgets/sensor_card.dart';
import 'package:uas/widgets/graph_card.dart';

class HomePage extends StatelessWidget {
  final bool isRunning;
  final SensorData? currentData;
  final List<SensorData> graphData;

  const HomePage({
    Key? key,
    required this.isRunning,
    required this.currentData,
    required this.graphData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (!isRunning || currentData == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.play_circle_outline,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Tekan Start untuk memulai monitoring',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: SensorCard(
                  title: 'Suhu',
                  value: '${currentData!.temperature.toStringAsFixed(1)}°C',
                  icon: Icons.thermostat,
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SensorCard(
                  title: 'Humidity',
                  value: '${currentData!.humidity.toStringAsFixed(1)}%',
                  icon: Icons.water_drop,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SensorCard(
            title: 'Lumen',
            value: '${currentData!.lumen} lx',
            icon: Icons.light_mode,
            color: Colors.amber,
          ),
          const SizedBox(height: 24),
          GraphCard(
            title: 'Grafik Suhu',
            color: Colors.orange,
            data: _getTemperatureData(),
          ),
          const SizedBox(height: 16),
          GraphCard(
            title: 'Grafik Humidity',
            color: Colors.blue,
            data: _getHumidityData(),
          ),
          const SizedBox(height: 16),
          GraphCard(
            title: 'Grafik Lumen',
            color: Colors.amber,
            data: _getLumenData(),
          ),
        ],
      ),
    );
  }

  List<FlSpot> _getTemperatureData() {
    return graphData
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.temperature))
        .toList();
  }

  List<FlSpot> _getHumidityData() {
    return graphData
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.humidity))
        .toList();
  }

  List<FlSpot> _getLumenData() {
    return graphData
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.lumen.toDouble()))
        .toList();
  }
}