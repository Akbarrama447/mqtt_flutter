import 'package:flutter/material.dart';
import '../services/mqtt_service.dart';

class SettingsPage extends StatefulWidget {
  final MqttService mqttService;
  final Function(String, String, String, String) onSettingsUpdated;

  const SettingsPage({
    Key? key,
    required this.mqttService,
    required this.onSettingsUpdated,
  }) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _ipController = TextEditingController();
  final TextEditingController _portController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await widget.mqttService.loadSettings();
    _ipController.text = settings['ip']!;
    _portController.text = settings['port']!;
    _usernameController.text = settings['username']!;
    _passwordController.text = settings['password']!;
  }

  Future<void> _saveSettings() async {
    await widget.mqttService.saveSettings(
      ip: _ipController.text,
      port: _portController.text,
      username: _usernameController.text,
      password: _passwordController.text,
    );

    widget.onSettingsUpdated(
      _ipController.text,
      _portController.text,
      _usernameController.text,
      _passwordController.text,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengaturan berhasil disimpan'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Konfigurasi MQTT Broker',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Topik yang digunakan:',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          _buildTopicChip('UAS25-IOT/33424202/SUHU', Icons.thermostat, Colors.orange),
          _buildTopicChip('UAS25-IOT/33424202/KELEMBAPAN', Icons.water_drop, Colors.blue),
          _buildTopicChip('UAS25-IOT/33424202/LUMEN', Icons.light_mode, Colors.amber),
          _buildTopicChip('UAS25-IOT/Status', Icons.wifi, Colors.green),
          const SizedBox(height: 24),
          _buildTextField(
            label: 'IP Address / Hostname',
            hint: 'Contoh: broker.hivemq.com',
            controller: _ipController,
            icon: Icons.dns,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Port',
            hint: 'Default: 1883',
            controller: _portController,
            icon: Icons.router,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Username',
            hint: 'Username (opsional)',
            controller: _usernameController,
            icon: Icons.person,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Password',
            hint: 'Password (opsional)',
            controller: _passwordController,
            icon: Icons.lock,
            obscureText: true,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveSettings,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4CAF50),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Simpan Pengaturan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicChip(String topic, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              topic,
              style: TextStyle(
                fontSize: 12,
                color: color.withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    bool obscureText = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
      ],
    );
  }
}
