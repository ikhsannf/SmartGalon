import '../../core/constants.dart';

class ControlState {
  final bool mute;
  final bool tareTrigger;
  final double thresholdKg;

  ControlState({
    required this.mute,
    required this.tareTrigger,
    required this.thresholdKg,
  });

  factory ControlState.fromMap(Map<dynamic, dynamic> map) {
    return ControlState(
      mute: map[AppConstants.keyMute] as bool? ?? false,
      tareTrigger: map[AppConstants.keyTareTrigger] as bool? ?? false,
      thresholdKg: _toDouble(map[AppConstants.keyThresholdKg]) ?? AppConstants.fallbackThresholdKg,
    );
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  factory ControlState.empty() {
    return ControlState(
      mute: false,
      tareTrigger: false,
      thresholdKg: AppConstants.fallbackThresholdKg,
    );
  }

  ControlState copyWith({
    bool? mute,
    bool? tareTrigger,
    double? thresholdKg,
  }) {
    return ControlState(
      mute: mute ?? this.mute,
      tareTrigger: tareTrigger ?? this.tareTrigger,
      thresholdKg: thresholdKg ?? this.thresholdKg,
    );
  }
}
