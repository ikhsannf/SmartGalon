import 'package:flutter_test/flutter_test.dart';
import 'package:galon_monitor/models/galon_data.dart';
import 'package:galon_monitor/models/control_state.dart';

void main() {
  group('GalonData Model Tests', () {
    test('Should parse from valid map data correctly', () {
      final map = {
        'berat_kg': 8.5,
        'persentase': 65.0,
        'berat_penuh_kg': 19.0,
        'berat_kosong_kg': 1.0,
        'status': 'NORMAL',
        'last_updated': 1750000000000,
        'last_tare_time': 1749900000000
      };

      final data = GalonData.fromMap(map);

      expect(data.beratKg, 8.5);
      expect(data.persentase, 65.0);
      expect(data.beratPenuhKg, 19.0);
      expect(data.beratKosongKg, 1.0);
      expect(data.status, GalonStatus.normal);
      expect(data.lastUpdated.millisecondsSinceEpoch, 1750000000000);
      expect(data.lastTareTime?.millisecondsSinceEpoch, 1749900000000);
    });

    test('Should handle fallback values and edge cases gracefully', () {
      final map = <dynamic, dynamic>{};
      final data = GalonData.fromMap(map);

      expect(data.beratKg, 0.0);
      expect(data.persentase, 0.0);
      expect(data.status, GalonStatus.normal);
      expect(data.lastTareTime, isNull);
    });
  });

  group('ControlState Model Tests', () {
    test('Should parse from valid control map data', () {
      final map = {
        'mute': true,
        'tare_trigger': false,
        'threshold_kg': 1.8,
      };

      final control = ControlState.fromMap(map);

      expect(control.mute, isTrue);
      expect(control.tareTrigger, isFalse);
      expect(control.thresholdKg, 1.8);
    });
  });
}
