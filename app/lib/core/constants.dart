class AppConstants {
  AppConstants._();

  // Firebase Database Paths
  static const String pathGalon = 'galon';
  static const String pathControl = 'control';
  static const String pathSystem = 'system';
  static const String pathDevices = 'devices';

  // Specific Keys in Paths
  static const String keyBeratKg = 'berat_kg';
  static const String keyPersentase = 'persentase';
  static const String keyBeratPenuhKg = 'berat_penuh_kg';
  static const String keyBeratKosongKg = 'berat_kosong_kg';
  static const String keyStatus = 'status';
  static const String keyLastUpdated = 'last_updated';
  static const String keyLastTareTime = 'last_tare_time';

  static const String keyMute = 'mute';
  static const String keyTareTrigger = 'tare_trigger';
  static const String keyThresholdKg = 'threshold_kg';

  static const String keyWifiStatus = 'wifi_status';
  static const String keyLastSeen = 'last_seen';

  // Default / Fallback configuration values
  static const double fallbackBeratPenuhKg = 19.7; // 19kg air + 0.7kg botol
  static const double fallbackBeratKosongKg = 0.7;  // 0.7kg botol plastik kosong
  static const double fallbackThresholdKg = 1.5;

  // Connection Threshold (duration after which ESP32 is considered offline)
  static const Duration offlineThreshold = Duration(seconds: 30);
  
  // Local Audio Asset
  static const String alarmAudioPath = 'assets/audio/alarm.mp3';
}
