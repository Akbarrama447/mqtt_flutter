import 'package:flutter/material.dart';
import 'dart:async';
import '../models/sensor_data.dart';
import '../services/mqtt_service.dart';
import 'home_page.dart';
import 'history_page.dart';
import 'settings_page.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({Key? key}) : super(key: key);

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  bool _isRunning = false;
  bool _isConnected = false;

  Timer? _updateTimer; 

  final MqttService _mqttService = MqttService();

  SensorData? _currentData;
  final List<SensorData> _historyData = [];
  final List<SensorData> _graphData = [];

  StreamSubscription? _tempSubscription;
  StreamSubscription? _humSubscription;
  StreamSubscription? _lumSubscription;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _listenToStreams();
    _startUpdateTimer(); 
  }

  @override
  void dispose() {
    _updateTimer?.cancel(); 
    _tempSubscription?.cancel();
    _humSubscription?.cancel();
    _lumSubscription?.cancel();
    _mqttService.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final settings = await _mqttService.loadSettings();
    _mqttService.updateServerConfig(
      settings['ip']!,
      settings['port']!,
      settings['username']!,
      settings['password']!,
    );
  }

  void _listenToStreams() {
    // Karena ESP32 tidak membalas status monitoring, kita hilangkan statusSubscription di sini.
    // Status koneksi/monitoring dikontrol secara LOKAL di _toggleMonitoring.
    
    // LISTEN HANYA UNTUK MEMASTIKAN DATA TERUPDATE DI MQTT SERVICE
    // Data sensor akan diambil oleh Timer.
    _tempSubscription = _mqttService.temperatureStream.listen((_) {});
    _humSubscription = _mqttService.humidityStream.listen((_) {});
    _lumSubscription = _mqttService.lumenStream.listen((_) {});
  }

  void _startUpdateTimer() {
    // Timer berjalan setiap 2.1 detik (lebih lambat dari pengiriman ESP32 2 detik)
    _updateTimer = Timer.periodic(const Duration(milliseconds: 2100), (timer) {
        // Hanya update jika monitoring sedang berjalan
        if (_isRunning) { 
            _updateCurrentData(); 
        }
    });
  }

  void _updateCurrentData() {
    final data = _mqttService.getCurrentData(); 
    if (data != null) {
      setState(() {
        _currentData = data;
        // Hanya satu data yang ditambahkan per siklus timer
        _historyData.insert(0, data); 
        _graphData.add(data);
        if (_graphData.length > 20) {
          _graphData.removeAt(0);
        }
      });
    }
  }

  Future<void> _toggleMonitoring() async {
    if (_isRunning) {
      // 1. Aksi STOP: Kirim pesan 'STOP' ke topik kontrol
      _mqttService.publishControlMessage('STOP');
      
      // 2. Kontrol status LOKAL
      _mqttService.disconnect();
      setState(() {
        _isRunning = false; // Tombol jadi Start, Timer berhenti
        _isConnected = false; // Status jadi Nonaktif
        _currentData = null;
      });
      
    } else {
      // 1. Aksi START: Coba koneksi
      final connected = await _mqttService.connect();
      
      if (connected) {
        // 2. Kirim perintah START
        _mqttService.publishControlMessage('START');
        // 3. Kontrol status LOKAL
        setState(() {
            _isRunning = true; // Tombol jadi Stop, Timer mulai
            _isConnected = true; // Status jadi Monitoring Aktif
        });
      } else {
        // 3. Tampilkan SnackBar jika gagal koneksi
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal terhubung ke MQTT broker'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _clearHistory() {
    setState(() {
      _historyData.clear();
      _graphData.clear();
    });
  }

  void _updateSettings(String ip, String port, String username, String password) {
    _mqttService.updateServerConfig(ip, port, username, password);
  }

  @override
  Widget build(BuildContext context) {
    // Mempersiapkan halaman untuk BottomNavigationBar
    final List<Widget> pages = [
      HomePage(
        isRunning: _isRunning,
        currentData: _currentData,
        graphData: _graphData,
      ),
      HistoryPage(
        historyData: _historyData,
        onClearHistory: _clearHistory,
        // isMonitoringRunning Dihapus/Tidak dioper karena HistoryPage tidak lagi menghilang
      ),
      SettingsPage(
        mqttService: _mqttService,
        onSettingsUpdated: _updateSettings,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF4CAF50),
        title: const Row(
          children: [
            Icon(Icons.sensors, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Monitor IoT',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        // ACTIONS sudah dipindahkan dari title untuk mencegah overflow
        actions: [
          // Container Status Koneksi
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _isConnected ? Colors.green : Colors.red,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _isConnected ? 'Aktif' : 'Nonaktif',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 8), 
          // Tombol Start/Stop
          ElevatedButton.icon(
            onPressed: _toggleMonitoring,
            style: ElevatedButton.styleFrom(
              backgroundColor: _isRunning ? Colors.red : Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(40),
              ),
            ),
            icon: Icon(_isRunning ? Icons.stop : Icons.play_arrow),
            label: Text(_isRunning ? 'Stop' : 'Start'),
          ),
          const SizedBox(width: 8), // Padding di ujung kanan
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        selectedItemColor: const Color(0xFF4CAF50),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Histori',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}