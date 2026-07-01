import 'package:firebase_database/firebase_database.dart';
import '../../models/galon_data.dart';
import '../../models/control_state.dart';
import '../constants.dart';

class FirebaseService {
  final FirebaseDatabase _db = FirebaseDatabase.instance;

  // Stream of GalonData from /galon path
  Stream<GalonData> get galonStream {
    return _db.ref(AppConstants.pathGalon).onValue.map((event) {
      final snapshotValue = event.snapshot.value;
      if (snapshotValue is Map<dynamic, dynamic>) {
        return GalonData.fromMap(snapshotValue);
      }
      return GalonData.empty();
    });
  }

  // Stream of ControlState from /control path
  Stream<ControlState> get controlStream {
    return _db.ref(AppConstants.pathControl).onValue.map((event) {
      final snapshotValue = event.snapshot.value;
      if (snapshotValue is Map<dynamic, dynamic>) {
        return ControlState.fromMap(snapshotValue);
      }
      return ControlState.empty();
    });
  }

  // Stream of last_seen heartbeat from /system/last_seen
  Stream<DateTime?> get lastSeenStream {
    return _db.ref('${AppConstants.pathSystem}/${AppConstants.keyLastSeen}').onValue.map((event) {
      final timestamp = event.snapshot.value;
      if (timestamp is int) {
        return DateTime.fromMillisecondsSinceEpoch(timestamp);
      }
      return null;
    });
  }

  // Write commands
  Future<void> setMute(bool value) async {
    await _db.ref(AppConstants.pathControl).update({
      AppConstants.keyMute: value,
    });
  }

  Future<void> triggerTare() async {
    await _db.ref(AppConstants.pathControl).update({
      AppConstants.keyTareTrigger: true,
    });
  }

  Future<void> setThreshold(double kg) async {
    await _db.ref(AppConstants.pathControl).update({
      AppConstants.keyThresholdKg: kg,
    });
  }

  // Set standard Full & Empty weights dynamically
  Future<void> setGallonWeights({required double beratPenuh, required double beratKosong}) async {
    await _db.ref(AppConstants.pathGalon).update({
      AppConstants.keyBeratPenuhKg: beratPenuh,
      AppConstants.keyBeratKosongKg: beratKosong,
    });
  }

  // Register device FCM token
  Future<void> registerDeviceToken(String deviceId, String token, String platform) async {
    await _db.ref('${AppConstants.pathDevices}/$deviceId').set({
      'fcm_token': token,
      'platform': platform,
      'last_active': ServerValue.timestamp,
    });
  }
}
