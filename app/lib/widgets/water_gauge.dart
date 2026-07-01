import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../core/theme/app_colors.dart';

class WaterGauge extends StatelessWidget {
  final double percentage;
  final double beratKg;
  final String status;

  const WaterGauge({
    super.key,
    required this.percentage,
    required this.beratKg,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = AppColors.getStatusColor(status);
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      label: 'Water level indicator',
      value: '${percentage.toStringAsFixed(1)} percent, ${beratKg.toStringAsFixed(1)} kilograms',
      child: CircularPercentIndicator(
        radius: 110.0,
        lineWidth: 18.0,
        animation: true,
        animateFromLastPercent: true,
        animationDuration: 700,
        curve: Curves.easeOutCubic,
        percent: (percentage / 100.0).clamp(0.0, 1.0),
        center: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${percentage.toStringAsFixed(0)}%',
              style: textTheme.displayLarge?.copyWith(
                color: AppColors.ink,
                fontSize: 48,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${beratKg.toStringAsFixed(1)} kg',
              style: textTheme.titleLarge?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        circularStrokeCap: CircularStrokeCap.round,
        backgroundColor: AppColors.surfaceRaised,
        progressColor: statusColor,
      ),
    );
  }
}
