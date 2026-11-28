class AppConfig {
  // Use 10.0.2.2 for Android emulator (maps to host machine localhost)
  // Use your machine's LAN IP (e.g. 192.168.1.197) for physical device
  static const String apiBaseUrl = 'http://192.168.1.197:3001/api';

  static String getImageUrl(String path) {
    if (path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    return 'http://192.168.1.197:3001$path';
  }
}
