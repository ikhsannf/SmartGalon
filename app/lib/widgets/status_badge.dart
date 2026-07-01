import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = AppColors.getStatusColor(status);
    final bgTint = AppColors.getStatusBgTint(status);
    final textTheme = Theme.of(context).textTheme;

    IconData icon;
    String text;

    switch (status.toUpperCase()) {
      case 'WARNING':
        icon = Icons.warning_amber_rounded;
        text = 'STATUS: WARNING (HAMPIR HABIS)';
        break;
      case 'CRITICAL':
        icon = Icons.error_outline_rounded;
        text = 'STATUS: CRITICAL (SEGERA GANTI)';
        break;
      case 'NORMAL':
      default:
        icon = Icons.check_circle_outline_rounded;
        text = 'STATUS: NORMAL (AMAN)';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: bgTint,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        border: Border.all(color: statusColor.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: statusColor,
            size: 20,
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style: textTheme.labelLarge?.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
