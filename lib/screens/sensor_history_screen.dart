import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_provider.dart';
import '../models/sensor_data.dart';

class SensorHistoryScreen extends StatefulWidget {
  const SensorHistoryScreen({super.key});

  @override
  _SensorHistoryScreenState createState() => _SensorHistoryScreenState();
}

class _SensorHistoryScreenState extends State<SensorHistoryScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sensor Data History'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              Provider.of<AppProvider>(context, listen: false).clearSensorData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Data histori telah dihapus')),
              );
            },
          ),
        ],
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, child) {
          final sensorData = provider.sensorHistory;
          
          if (sensorData.isEmpty) {
            return const Center(
              child: Text('Belum ada data sensor'),
            );
          }
          
          return ListView.builder(
            itemCount: sensorData.length,
            itemBuilder: (context, index) {
              final data = sensorData[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Row(
                    children: [
                      Text(
                        'Suhu: ${data.temperature.toStringAsFixed(1)}°C',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Kelembapan: ${data.humidity.toStringAsFixed(1)}%',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  subtitle: Text(
                    'Waktu: ${data.timestamp.toString().substring(0, 19)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: const Icon(Icons.data_usage),
                ),
              );
            },
          );
        },
      ),
    );
  }
}