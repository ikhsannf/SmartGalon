import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class AlarmBanner extends StatelessWidget {
  final VoidCallback onStopAlarm;

  const AlarmBanner({
    super.key,
    required this.onStopAlarm,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: AppColors.critical,
      margin: const EdgeInsets.all(16),
      elevation: 8,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.alarm_on_rounded,
                  color: AppColors.ink,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Peringatan Kritis!',
                        style: textTheme.titleLarge?.copyWith(
                          color: AppColors.ink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Air galon hampir habis. Segera ganti!',
                        style: textTheme.bodyLarge?.copyWith(
                          color: AppColors.ink.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onStopAlarm,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: AppColors.critical,
                minimumSize: const Size.fromHeight(48),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(8)),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.volume_off_rounded),
                  SizedBox(width: 8),
                  Text('Matikan Alarm Ponsel'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
