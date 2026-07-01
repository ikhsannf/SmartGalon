import '../../core/constants.dart';

enum GalonStatus { normal, warning, critical }

class GalonData {
  final double beratKg;
  final double persentase;
  final double beratPenuhKg;
  final double beratKosongKg;
  final GalonStatus status;
  final DateTime lastUpdated;
  final DateTime? lastTareTime;

  GalonData({
    required this.beratKg,
    required this.persentase,
    required this.beratPenuhKg,
    required this.beratKosongKg,
    required this.status,
    required this.lastUpdated,
    this.lastTareTime,
  });

  // Factory constructor to parse map from Firebase Realtime Database
  factory GalonData.fromMap(Map<dynamic, dynamic> map) {
    final double rawBerat = _toDouble(map[AppConstants.keyBeratKg]) ?? 0.0;
    final double rawBeratPenuh = _toDouble(map[AppConstants.keyBeratPenuhKg]) ?? AppConstants.fallbackBeratPenuhKg;
    final double rawBeratKosong = _toDouble(map[AppConstants.keyBeratKosongKg]) ?? AppConstants.fallbackBeratKosongKg;

    // Persentase logic
    double rawPersentase = _toDouble(map[AppConstants.keyPersentase]) ?? 0.0;
    if (map[AppConstants.keyPersentase] == null && rawBeratPenuh > rawBeratKosong) {
      // Calculate dynamic fallback if % field missing in Firebase
      rawPersentase = ((rawBerat - rawBeratKosong) / (rawBeratPenuh - rawBeratKosong) * 100);
    }
    rawPersentase = rawPersentase.clamp(0.0, 100.0);

    // Status parsing
    final String statusStr = (map[AppConstants.keyStatus] as String? ?? 'NORMAL').toUpperCase();
    GalonStatus parsedStatus = GalonStatus.normal;
    if (statusStr == 'WARNING') {
      parsedStatus = GalonStatus.warning;
    } else if (statusStr == 'CRITICAL') {
      parsedStatus = GalonStatus.critical;
    }

    // Timestamp parsing
    final int? lastUpdatedMs = map[AppConstants.keyLastUpdated] as int?;
    final DateTime parsedUpdated = lastUpdatedMs != null
        ? DateTime.fromMillisecondsSinceEpoch(lastUpdatedMs)
        : DateTime.now();

    final int? lastTareMs = map[AppConstants.keyLastTareTime] as int?;
    final DateTime? parsedTare = lastTareMs != null && lastTareMs > 0
        ? DateTime.fromMillisecondsSinceEpoch(lastTareMs)
        : null;

    return GalonData(
      beratKg: rawBerat,
      persentase: rawPersentase,
      beratPenuhKg: rawBeratPenuh,
      beratKosongKg: rawBeratKosong,
      status: parsedStatus,
      lastUpdated: parsedUpdated,
      lastTareTime: parsedTare,
    );
  }

  // Safe helper to convert various types from JSON into double
  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  // Create initial empty/loading model
  factory GalonData.empty() {
    return GalonData(
      beratKg: 0.0,
      persentase: 0.0,
      beratPenuhKg: AppConstants.fallbackBeratPenuhKg,
      beratKosongKg: AppConstants.fallbackBeratKosongKg,
      status: GalonStatus.normal,
      lastUpdated: DateTime.now(),
    );
  }
}
