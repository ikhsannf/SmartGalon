import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../constants.dart';

class AlarmService {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;

  bool get isPlaying => _isPlaying;

  // Initialize and start looping the alarm sound
  Future<void> playAlarm() async {
    if (_isPlaying) return;
    try {
      // Set source to our bundled asset
      await _player.setAsset(AppConstants.alarmAudioPath);
      await _player.setLoopMode(LoopMode.one);
      await _player.setVolume(1.0); // Maximum volume for critical alerts
      await _player.play();
      _isPlaying = true;
    } catch (e) {
      // Gracefully catch if file is not found or fails to load
      // The user commented they will add the audio file later
      debugPrint('AlarmService: assets/audio/alarm.mp3 is missing or failed to load. Please place the alarm.mp3 file in assets/audio/. Error: $e');
    }
  }

  // Stop the alarm playback
  Future<void> stopAlarm() async {
    try {
      await _player.stop();
      _isPlaying = false;
    } catch (e) {
      debugPrint('AlarmService: Failed to stop alarm: $e');
    }
  }

  void dispose() {
    _player.dispose();
  }
}
