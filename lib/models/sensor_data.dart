class SensorData {
  final int? id;
  final DateTime timestamp;
  final double temperature;
  final double humidity;

  SensorData({
    this.id,
    required this.timestamp,
    required this.temperature,
    required this.humidity,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'temperature': temperature,
      'humidity': humidity,
    };
  }

  factory SensorData.fromMap(Map<String, dynamic> map) {
    return SensorData(
      id: map['id'],
      timestamp: DateTime.parse(map['timestamp']),
      temperature: map['temperature']?.toDouble() ?? 0.0,
      humidity: map['humidity']?.toDouble() ?? 0.0,
    );
  }
}