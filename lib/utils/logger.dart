class Logger {
  static void log(String message) {
    print('[MQTT IoT] $message');
  }
  
  static void error(String message) {
    print('[MQTT IoT - ERROR] $message');
  }
  
  static void debug(String message) {
    print('[MQTT IoT - DEBUG] $message');
  }
}