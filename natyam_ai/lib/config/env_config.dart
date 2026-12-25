/// Environment configuration
/// Change the IP address here when your network changes
class EnvConfig {
  // ===========================================
  // CHANGE THIS IP TO YOUR COMPUTER'S IP
  // ===========================================
  static const String serverIp = '192.168.137.238';

  // Port configurations
  static const int nodeBackendPort = 3001;  // Auth, progress
  static const int pythonBackendPort = 3000; // Mudra detection

  // Constructed URLs
  static String get nodeBackendUrl => 'http://$serverIp:$nodeBackendPort';
  static String get pythonBackendUrl => 'http://$serverIp:$pythonBackendPort';

  // For Android emulator (use this if testing on emulator)
  // static const String serverIp = '10.0.2.2';
}
