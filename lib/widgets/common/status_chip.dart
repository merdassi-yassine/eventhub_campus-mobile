import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class StatusChip extends StatelessWidget {
  final String label;
  final bool prominent;

  const StatusChip({
    super.key,
    required this.label,
    this.prominent = false,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = label.toLowerCase();
    Color background;
    Color foreground;
    Color border;

    switch (normalized) {
      case 'scheduled':
      case 'conference':
      case 'info':
        background = AppColors.info.withValues(alpha: 0.12);
        foreground = AppColors.info;
        border = AppColors.info.withValues(alpha: 0.18);
        break;
      case 'registered':
      case 'validated':
      case 'success':
        background = AppColors.success.withValues(alpha: 0.12);
        foreground = AppColors.success;
        border = AppColors.success.withValues(alpha: 0.18);
        break;
      case 'cancelled':
      case 'danger':
        background = AppColors.danger.withValues(alpha: 0.12);
        foreground = AppColors.danger;
        border = AppColors.danger.withValues(alpha: 0.18);
        break;
      case 'hackathon':
      case 'warning':
        background = AppColors.warning.withValues(alpha: 0.16);
        foreground = AppColors.warning;
        border = AppColors.warning.withValues(alpha: 0.18);
        break;
      default:
        background = AppColors.primary.withValues(alpha: 0.10);
        foreground = AppColors.primaryDark;
        border = AppColors.primary.withValues(alpha: 0.14);
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: prominent ? 14 : 12,
        vertical: prominent ? 8 : 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
      ),
    );
  }
}
