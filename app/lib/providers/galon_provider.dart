import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/firebase_service.dart';
import '../models/galon_data.dart';
import '../models/control_state.dart';
import '../core/constants.dart';

// Provider for FirebaseService itself
final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});

// Stream of GalonData from database
final galonStreamProvider = StreamProvider<GalonData>((ref) {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return firebaseService.galonStream;
});

// Stream of ControlState from database
final controlStreamProvider = StreamProvider<ControlState>((ref) {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return firebaseService.controlStream;
});

// Stream of lastSeen timestamp
final lastSeenStreamProvider = StreamProvider<DateTime?>((ref) {
  final firebaseService = ref.watch(firebaseServiceProvider);
  return firebaseService.lastSeenStream;
});

// Reactive provider checking if the ESP32 is currently online.
// Checks every 5 seconds if lastSeen is within AppConstants.offlineThreshold.
final deviceOnlineProvider = StreamProvider<bool>((ref) {
  final lastSeenAsync = ref.watch(lastSeenStreamProvider);
  
  return Stream.periodic(const Duration(seconds: 5)).map((_) {
    final lastSeen = lastSeenAsync.value;
    if (lastSeen == null) return false;
    
    final diff = DateTime.now().difference(lastSeen);
    return diff < AppConstants.offlineThreshold;
  });
});
