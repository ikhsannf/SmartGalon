import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/theme/app_colors.dart';
import '../providers/galon_provider.dart';
import '../providers/alarm_provider.dart';
import '../widgets/water_gauge.dart';
import '../widgets/status_badge.dart';
import '../widgets/connection_indicator.dart';
import '../widgets/alarm_banner.dart';
import 'control_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final galonAsync = ref.watch(galonStreamProvider);
    final controlAsync = ref.watch(controlStreamProvider);
    final isOnlineAsync = ref.watch(deviceOnlineProvider);
    final alarmState = ref.watch(alarmProvider);

    final isOnline = isOnlineAsync.value ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Smart Galon',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: ConnectionIndicator(isOnline: isOnline),
          ),
        ],
      ),
      body: Stack(
        children: [
          galonAsync.when(
            data: (data) {
              final statusName = data.status.name.toUpperCase();
              final formattedTime = DateFormat('HH:mm:ss').format(data.lastUpdated);

              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                  child: Column(
                    children: [
                      const Spacer(),
                      // Large interactive circular water gauge
                      Center(
                        child: WaterGauge(
                          percentage: data.persentase,
                          beratKg: data.beratKg,
                          status: statusName,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Kapasitas maksimum: ${data.beratPenuhKg.toStringAsFixed(1)} kg',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const Spacer(),
                      // Visual status indicator panel
                      StatusBadge(status: statusName),
                      const SizedBox(height: 12),
                      // Sensor last updated timestamp
                      Text(
                        'Pembaruan terakhir: $formattedTime WIB',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 12,
                            ),
                      ),
                      const Spacer(),
                      // Remote action controls
                      Row(
                        children: [
                          Expanded(
                            child: controlAsync.when(
                              data: (control) {
                                final isMuted = control.mute;
                                return OutlinedButton.icon(
                                  onPressed: () {
                                    ref.read(firebaseServiceProvider).setMute(!isMuted);
                                  },
                                  icon: Icon(
                                    isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                                    color: isMuted ? AppColors.warning : AppColors.ink,
                                  ),
                                  label: Text(
                                    isMuted ? 'Buzzer Muted' : 'Mute Buzzer',
                                    style: TextStyle(
                                      color: isMuted ? AppColors.warning : AppColors.ink,
                                    ),
                                  ),
                                );
                              },
                              loading: () => const OutlinedButton(
                                onPressed: null,
                                child: SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              ),
                              error: (_, __) => const OutlinedButton(
                                onPressed: null,
                                child: Text(
                                  'Mute Error',
                                  style: TextStyle(color: AppColors.critical),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const ControlScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.settings_suggest_rounded),
                              label: const Text('Kontrol Panel'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              );
            },
            loading: () => const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 100,
                    height: 100,
                    child: CircularProgressIndicator(
                      strokeWidth: 6,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.normal),
                    ),
                  ),
                  SizedBox(height: 24),
                  Text(
                    'Menghubungkan ke Firebase...',
                    style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            error: (err, stack) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, color: AppColors.critical, size: 64),
                    const SizedBox(height: 16),
                    Text(
                      'Gagal mengambil data',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.critical),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      err.toString(),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Overlay Alarm Banner (Slides up from bottom when critical alarm fires)
          if (alarmState.isAlarmPlaying)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: ModalRoute.of(context)!.animation!,
                    curve: Curves.easeOutQuad,
                  ),
                ),
                child: AlarmBanner(
                  onStopAlarm: () {
                    // Turn off sound locally
                    ref.read(alarmProvider.notifier).silenceAlarm();
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
