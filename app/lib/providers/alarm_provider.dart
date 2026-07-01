import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/alarm_service.dart';
import '../models/galon_data.dart';
import 'galon_provider.dart';

// Provider to manage the lifecycle of the AlarmService instance
final alarmServiceProvider = Provider<AlarmService>((ref) {
  final service = AlarmService();
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

// StateNotifier to manage the alarm state and side effects (audio playback)
class AlarmNotifier extends StateNotifier<AlarmState> {
  final AlarmService _alarmService;
  final Ref _ref;

  AlarmNotifier(this._alarmService, this._ref) : super(AlarmState.initial()) {
    // Listen to database galon stream to auto-trigger or auto-stop alarms
    _ref.listen<AsyncValue<GalonData>>(galonStreamProvider, (previous, next) {
      final galonData = next.value;
      if (galonData == null) return;

      final controlAsync = _ref.read(controlStreamProvider);
      final isMuted = controlAsync.value?.mute ?? false;

      if (galonData.status == GalonStatus.critical) {
        // If critical and NOT muted in database and NOT locally silenced, play
        if (!isMuted && !state.isLocallySilenced) {
          _triggerAlarm();
        }
      } else {
        // If normal or warning, auto-reset and stop alarm
        _stopAlarmAndResetSilence();
      }
    });

    // Listen to control stream (e.g. if someone else updates mute to true, stop alarm)
    _ref.listen<AsyncValue>(controlStreamProvider, (previous, next) {
      final isMuted = next.value?.mute ?? false;
      if (isMuted) {
        _alarmService.stopAlarm();
        state = state.copyWith(isAlarmPlaying: false);
      }
    });
  }

  void _triggerAlarm() {
    _alarmService.playAlarm();
    state = state.copyWith(isAlarmPlaying: true);
  }

  // Action: User manually taps "Stop Alarm" in the mobile app UI
  void silenceAlarm() {
    _alarmService.stopAlarm();
    state = state.copyWith(
      isAlarmPlaying: false,
      isLocallySilenced: true,
    );
  }

  void _stopAlarmAndResetSilence() {
    _alarmService.stopAlarm();
    state = state.copyWith(
      isAlarmPlaying: false,
      isLocallySilenced: false,
    );
  }
}

class AlarmState {
  final bool isAlarmPlaying;
  final bool isLocallySilenced;

  AlarmState({
    required this.isAlarmPlaying,
    required this.isLocallySilenced,
  });

  factory AlarmState.initial() {
    return AlarmState(
      isAlarmPlaying: false,
      isLocallySilenced: false,
    );
  }

  AlarmState copyWith({
    bool? isAlarmPlaying,
    bool? isLocallySilenced,
  }) {
    return AlarmState(
      isAlarmPlaying: isAlarmPlaying ?? this.isAlarmPlaying,
      isLocallySilenced: isLocallySilenced ?? this.isLocallySilenced,
    );
  }
}

final alarmProvider = StateNotifierProvider<AlarmNotifier, AlarmState>((ref) {
  final service = ref.watch(alarmServiceProvider);
  return AlarmNotifier(service, ref);
});
