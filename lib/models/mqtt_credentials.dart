class MqttCredentials {
  final String server;
  final String username;
  final String password;

  MqttCredentials({
    required this.server,
    required this.username,
    required this.password,
  });

  Map<String, dynamic> toMap() {
    return {
      'server': server,
      'username': username,
      'password': password,
    };
  }

  factory MqttCredentials.fromMap(Map<String, dynamic> map) {
    return MqttCredentials(
      server: map['server'],
      username: map['username'],
      password: map['password'],
    );
  }
}