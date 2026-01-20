import 'package:flutter/material.dart';
import 'screens/main_screen.dart';

void main() {
  runApp(const SensorMonitorApp());
}

class SensorMonitorApp extends StatelessWidget {
  const SensorMonitorApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sensor Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: const Color(0xFFE8F5E8),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}