import 'package:flutter/material.dart';
import '../services/mqtt_service.dart';
import '../services/database_service.dart';
import '../models/sensor_data.dart';
import 'dart:async';

class AppProvider with ChangeNotifier {
  final MqttService _mqttService = MqttService();
  final DatabaseService _databaseService = DatabaseService();
  
  List<SensorData> _sensorHistory = [];
  String _recommendation = 'Tidak ada rekomendasi saat ini';

  // Getters
  MqttService get mqttService => _mqttService;
  List<SensorData> get sensorHistory => _sensorHistory;
  String get recommendation => _recommendation;
  bool get isConnected => _mqttService.isConnected;
  double get temperature => _mqttService.temperature;
  double get humidity => _mqttService.humidity;
  bool get ledStatus => _mqttService.ledStatus;

  AppProvider() {
    // Set up callbacks for MQTT service
    _mqttService.onTemperatureUpdate = () {
      _addSensorDataToHistory();
      _updateRecommendation();
      notifyListeners();
    };
    
    _mqttService.onHumidityUpdate = () {
      _addSensorDataToHistory();
      _updateRecommendation();
      notifyListeners();
    };
    
    _mqttService.onConnectionStatusUpdate = () {
      notifyListeners();
    };
    
    _mqttService.onLedStatusUpdate = () {
      notifyListeners();
    };
    
    // Load sensor history
    _loadSensorHistory();
  }

  void _updateRecommendation() {
    final temp = _mqttService.temperature;
    final hum = _mqttService.humidity;
    
    if (temp > 30 && hum > 70) {
      _recommendation = 'Suhu dan kelembapan tinggi, aktifkan AC atau kipas';
    } else if (temp > 30) {
      _recommendation = 'Suhu terlalu tinggi, aktifkan pendingin';
    } else if (hum > 70) {
      _recommendation = 'Kelembapan terlalu tinggi, aktifkan dehumidifier';
    } else if (hum < 30) {
      _recommendation = 'Kelembapan terlalu rendah, aktifkan humidifier';
    } else {
      _recommendation = 'Kondisi suhu dan kelembapan normal';
    }
  }

  Future<void> _addSensorDataToHistory() async {
    final now = DateTime.now();
    final sensorData = SensorData(
      timestamp: now,
      temperature: _mqttService.temperature,
      humidity: _mqttService.humidity,
    );
    
    await _databaseService.insertSensorData(sensorData);
    _sensorHistory.insert(0, sensorData);
    notifyListeners();
  }

  Future<void> _loadSensorHistory() async {
    _sensorHistory = await _databaseService.getAllSensorData();
    notifyListeners();
  }

  Future<List<SensorData>> getSensorDataByDateRange(DateTime start, DateTime end) async {
    return await _databaseService.getSensorDataByDateRange(start, end);
  }

  Future<void> clearSensorData() async {
    await _databaseService.clearSensorData();
    _sensorHistory = [];
    notifyListeners();
  }
}