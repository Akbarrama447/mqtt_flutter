class SensorData {
  final double temperature;
  final double humidity;
  final int lumen;
  final DateTime timestamp;

  SensorData({
    required this.temperature,
    required this.humidity,
    required this.lumen,
    required this.timestamp,
  });

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      temperature: json['temperature'].toDouble(),
      humidity: json['humidity'].toDouble(),
      lumen: json['lumen'],
      timestamp: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'humidity': humidity,
      'lumen': lumen,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}