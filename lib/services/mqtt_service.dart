import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../utils/logger.dart';
import 'package:flutter/foundation.dart';

class MqttService extends ChangeNotifier {
  MqttServerClient? _client;
  String _server = '172.16.92.112';  // Server MQTT lokal sesuai dengan konfigurasi ESP32

  // Check if running on web
  static bool get isWeb => kIsWeb;
  String _username = 'akbar';  // Username MQTT sesuai dengan konfigurasi ESP32
  String _password = '123';    // Password MQTT sesuai dengan konfigurasi ESP32
  String _clientId = 'flutter_mqtt_client_${DateTime.now().millisecondsSinceEpoch}';

  // Topics sesuai dengan konfigurasi ESP32
  static const String ledTopic = 'polines/33424202/led';
  static const String temperatureTopic = 'polines/33424202/sensor/temp';
  static const String humidityTopic = 'polines/33424202/sensor/hum';
  static const String statusTopic = 'polines/33424202/status';

  // Current sensor values
  double _temperature = 0.0;
  double _humidity = 0.0;
  bool _ledStatus = false;
  bool _isConnected = false;

  // Getters
  bool get isConnected => _isConnected;
  double get temperature => _temperature;
  double get humidity => _humidity;
  bool get ledStatus => _ledStatus;

  // Callbacks for UI updates
  VoidCallback? onTemperatureUpdate;
  VoidCallback? onHumidityUpdate;
  VoidCallback? onLedStatusUpdate;
  VoidCallback? onConnectionStatusUpdate;

  Future<bool> connect() async {
    try {
      // For web environment, use WebSocket connection
      if (isWeb) {
        _client = MqttServerClient('wss://$_server', _clientId);
        _client!.secure = true; // Use secure WebSocket for web
      } else {
        _client = MqttServerClient(_server, _clientId);
        _client!.secure = false;
        _client!.port = 1883;
      }

      _client!.logging(on: false);
      _client!.keepAlivePeriod = 20;
      _client!.onDisconnected = onDisconnected;
      _client!.onSubscribed = onSubscribed;

      final MqttConnectMessage connMess = MqttConnectMessage()
          .withClientIdentifier(_clientId)
          .startClean()
          .withWillQos(MqttQos.atMostOnce);

      _client!.connectionMessage = connMess;

      String connectionInfo = isWeb
          ? 'Attempting to connect to wss://$_server (WebSocket)'
          : 'Attempting to connect to $_server:1883 (TCP)';
      Logger.log('$connectionInfo with username $_username');

      await _client!.connect(_username, _password);

      if (_client!.connectionStatus!.state == MqttConnectionState.connected) {
        _isConnected = true;
        Logger.log('Connected to $_server');
        onConnectionStatusUpdate?.call();

        // Subscribe to sensor topics
        _client!.subscribe(temperatureTopic, MqttQos.atMostOnce);
        _client!.subscribe(humidityTopic, MqttQos.atMostOnce);

        // Listen to messages
        _client!.updates!.listen(onMessage);

        return true;
      } else {
        Logger.error('Failed to connect to $_server');
        return false;
      }
    } catch (e) {
      Logger.error('Exception during MQTT connection: $e');
      _isConnected = false;
      onConnectionStatusUpdate?.call();
      return false;
    }
  }

  void onSubscribed(String topic) {
    Logger.log('Subscribed to topic: $topic');
  }

  void onDisconnected() {
    Logger.log('MQTT client disconnected');
    _isConnected = false;
    onConnectionStatusUpdate?.call();
    // Attempt to reconnect after 5 seconds
    Timer(Duration(seconds: 5), () {
      connect();
    });
  }

  void onMessage(List<MqttReceivedMessage<MqttMessage>> messageList) {
    final MqttReceivedMessage<MqttMessage> message = messageList[0];
    final String topic = message.topic;
    final MqttPublishMessage? recMessage = message.payload as MqttPublishMessage?;

    if (recMessage != null) {
      final String messageStr = MqttPublishPayload.bytesToStringAsString(recMessage.payload.message);

      if (topic == temperatureTopic) {
        try {
          _temperature = double.parse(messageStr);
          onTemperatureUpdate?.call();
          notifyListeners();
          Logger.debug('Received temperature: $_temperature');
        } catch (e) {
          Logger.error('Error parsing temperature: $e');
        }
      } else if (topic == humidityTopic) {
        try {
          _humidity = double.parse(messageStr);
          onHumidityUpdate?.call();
          notifyListeners();
          Logger.debug('Received humidity: $_humidity');
        } catch (e) {
          Logger.error('Error parsing humidity: $e');
        }
      }
    }
  }

  void publishLedCommand(bool status) {
    if (_client != null && _isConnected) {
      final MqttClientPayloadBuilder builder = MqttClientPayloadBuilder();
      builder.addString(status ? '1' : '0');

      _client!.publishMessage(ledTopic, MqttQos.exactlyOnce, builder.payload!);
      _ledStatus = status;
      onLedStatusUpdate?.call();
      notifyListeners();

      Logger.log('Published LED command: ${status ? 'ON' : 'OFF'}');
    } else {
      Logger.error('Cannot publish - not connected to MQTT broker');
    }
  }

  void disconnect() {
    if (_client != null) {
      _client!.disconnect();
      _isConnected = false;
      onConnectionStatusUpdate?.call();
    }
  }
}