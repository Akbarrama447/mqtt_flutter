import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sensor_data.dart';
import 'dart:async';

class MqttService {
  // MQTT Topics BARU
  static const String topicSuhu = 'UAS25-IOT/33424202/SUHU';
  static const String topicHumidity = 'UAS25-IOT/33424202/KELEMBAPAN';
  static const String topicLumen = 'UAS25-IOT/33424202/LUMEN';
  
  // Topik KONTROL BARU (digunakan untuk START/STOP)
  static const String controlTopic = 'UAS25-IOT/Status'; 
  
  // Karena ESP32 tidak membalas status, kita TIDAK perlu topicStatus sensor lagi
  // static const String topicStatus = 'uasiot/status';

  // SharedPreferences keys
  static const String _keyServerIp = 'server_ip';
  static const String _keyServerPort = 'server_port';
  static const String _keyUsername = 'username';
  static const String _keyPassword = 'password';

  MqttServerClient? _client;
  String serverIp = '';
  String serverPort = '';
  String username = '';
  String password = '';

  // Stream controllers untuk data sensor
  final StreamController<double> _temperatureController = StreamController<double>.broadcast();
  final StreamController<double> _humidityController = StreamController<double>.broadcast();
  final StreamController<int> _lumenController = StreamController<int>.broadcast();
  final StreamController<bool> _statusController = StreamController<bool>.broadcast(); // Digunakan untuk status koneksi/monitoring

  Stream<double> get temperatureStream => _temperatureController.stream;
  Stream<double> get humidityStream => _humidityController.stream;
  Stream<int> get lumenStream => _lumenController.stream;
  Stream<bool> get statusStream => _statusController.stream;

  double? _lastTemperature;
  double? _lastHumidity;
  int? _lastLumen;

  // ... (loadSettings, saveSettings, updateServerConfig tetap)

  Future<Map<String, String>> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'ip': prefs.getString(_keyServerIp) ?? '',
      'port': prefs.getString(_keyServerPort) ?? '1883',
      'username': prefs.getString(_keyUsername) ?? '',
      'password': prefs.getString(_keyPassword) ?? '',
    };
  }

  Future<void> saveSettings({
    required String ip,
    required String port,
    required String username,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyServerIp, ip);
    await prefs.setString(_keyServerPort, port);
    await prefs.setString(_keyUsername, username);
    await prefs.setString(_keyPassword, password);
  }

  void updateServerConfig(String ip, String port, String user, String pass) {
    serverIp = ip;
    serverPort = port;
    username = user;
    password = pass;
  }

  // FUNGSI UNTUK MENGIRIM PESAN KONTROL
  void publishControlMessage(String message) {
    if (_client != null && _client!.connectionStatus!.state == MqttConnectionState.connected) {
      if (message.isNotEmpty) {
        final builder = MqttClientPayloadBuilder();
        builder.addString(message.toUpperCase()); 
        
        _client!.publishMessage(
          controlTopic, // Topik KONTROL BARU
          MqttQos.atLeastOnce, 
          builder.payload!,
        );
        print('MQTT client published message: $message to topic: $controlTopic');
      }
    } else {
      print('MQTT client not connected. Cannot publish message: $message');
    }
  }

  // Connect ke MQTT broker
  Future<bool> connect() async {
    if (serverIp.isEmpty || serverPort.isEmpty) {
      throw Exception('Server IP atau Port belum diatur');
    }

    try {
      _client = MqttServerClient(serverIp, 'flutter_client_${DateTime.now().millisecondsSinceEpoch}');
      _client!.port = int.parse(serverPort);
      _client!.logging(on: false);
      _client!.keepAlivePeriod = 60;
      _client!.onDisconnected = _onDisconnected;
      _client!.onConnected = _onConnected;
      _client!.onSubscribed = _onSubscribed;

      final connMessage = MqttConnectMessage()
          .withClientIdentifier('flutter_client_${DateTime.now().millisecondsSinceEpoch}')
          .startClean()
          .withWillQos(MqttQos.atLeastOnce);

      if (username.isNotEmpty && password.isNotEmpty) {
        connMessage.authenticateAs(username, password);
      }

      _client!.connectionMessage = connMessage;

      await _client!.connect();

      if (_client!.connectionStatus!.state == MqttConnectionState.connected) {
        print('MQTT Connected');
        _subscribeToTopics();
        _statusController.add(true); 
        return true;
      } else {
        print('MQTT Connection failed');
        _statusController.add(false);
        return false;
      }
    } catch (e) {
      print('MQTT Connection error: $e');
      _statusController.add(false);
      return false;
    }
  }

  // Subscribe ke semua topik
  void _subscribeToTopics() {
    // Subscribe ke topik sensor BARU
    _client!.subscribe(topicSuhu, MqttQos.atLeastOnce);
    _client!.subscribe(topicHumidity, MqttQos.atLeastOnce);
    _client!.subscribe(topicLumen, MqttQos.atLeastOnce);
    
    // TIDAK perlu subscribe ke topicStatus lama atau controlTopic karena
    // controlTopic hanya untuk mengirim perintah START/STOP
    
    _client!.updates!.listen((List<MqttReceivedMessage<MqttMessage>> messages) {
      final MqttPublishMessage message = messages[0].payload as MqttPublishMessage;
      final payload = MqttPublishPayload.bytesToStringAsString(message.payload.message);
      final topic = messages[0].topic;

      _handleMessage(topic, payload);
    });
  }

  // Handle pesan yang diterima
  void _handleMessage(String topic, String payload) {
    try {
      switch (topic) {
        case topicSuhu:
          final temp = double.parse(payload);
          _lastTemperature = temp;
          _temperatureController.add(temp);
          break;
        case topicHumidity:
          final hum = double.parse(payload);
          _lastHumidity = hum;
          _humidityController.add(hum);
          break;
        case topicLumen:
          final lum = int.parse(payload);
          _lastLumen = lum;
          _lumenController.add(lum);
          break;
        // HAPUS CASE topicStatus karena kita tidak lagi mendengarkan balasan status
      }
    } catch (e) {
      print('Error parsing message: $e');
    }
  }

  // Get current sensor data
  SensorData? getCurrentData() {
    if (_lastTemperature != null && _lastHumidity != null && _lastLumen != null) {
      return SensorData(
        temperature: _lastTemperature!,
        humidity: _lastHumidity!,
        lumen: _lastLumen!,
        timestamp: DateTime.now(),
      );
    }
    return null;
  }

  // Check apakah terhubung
  bool isConnected() {
    return _client?.connectionStatus?.state == MqttConnectionState.connected;
  }

  // Disconnect dari MQTT broker
  void disconnect() {
    _client?.disconnect();
  }

  // Callback methods
  void _onConnected() {
    print('MQTT Connected callback');
  }

  void _onDisconnected() {
    print('MQTT Disconnected callback');
    _statusController.add(false);
  }

  void _onSubscribed(String topic) {
    print('Subscribed to: $topic');
  }

  // Dispose streams
  void dispose() {
    _temperatureController.close();
    _humidityController.close();
    _lumenController.close();
    _statusController.close();
    disconnect();
  }
}