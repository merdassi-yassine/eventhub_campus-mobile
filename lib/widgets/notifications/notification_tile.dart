import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/app_formatters.dart';
import '../../models/notification.dart';

class NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback? onTap;

  const NotificationTile({
    super.key,
    required this.notification,
    this.onTap,
  });

  NotificationVisualStyle get _style {
    switch (notification.type) {
      case 'registration_created':
        return const NotificationVisualStyle(
          icon: Icons.how_to_reg_rounded,
          color: AppColors.success,
          softColor: Color(0xFFEAF8F0),
        );
      case 'registration_cancelled':
        return const NotificationVisualStyle(
          icon: Icons.event_busy_rounded,
          color: AppColors.danger,
          softColor: Color(0xFFFDEEEE),
        );
      case 'attendance_validated':
        return const NotificationVisualStyle(
          icon: Icons.verified_rounded,
          color: AppColors.primary,
          softColor: Color(0xFFF0F4FA),
        );
      case 'event_created':
        return const NotificationVisualStyle(
          icon: Icons.campaign_rounded,
          color: AppColors.info,
          softColor: Color(0xFFEBF3FF),
        );
      default:
        return const NotificationVisualStyle(
          icon: Icons.notifications_active_rounded,
          color: AppColors.primary,
          softColor: Color(0xFFF0F4FE),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = _style;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Ink(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: notification.isRead ? AppColors.surface : style.softColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: notification.isRead
                ? AppColors.border
                : style.color.withValues(alpha: 0.18),
          ),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 14,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: style.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(style.icon, color: style.color),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notification.displayTitle,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                _NotificationTypeBadge(
                                  label: notification.typeLabel,
                                  color: style.color,
                                  backgroundColor:
                                      style.color.withValues(alpha: 0.10),
                                ),
                                if (notification.createdAt != null)
                                  Text(
                                    AppFormatters.dateTime(
                                        notification.createdAt!),
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      if (!notification.isRead)
                        StatusDot(color: style.color)
                      else
                        Icon(
                          Icons.done_all_rounded,
                          size: 18,
                          color:
                              AppColors.textSecondary.withValues(alpha: 0.75),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    notification.cleanedMessage,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary.withValues(alpha: 0.86),
                          height: 1.45,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class StatusDot extends StatelessWidget {
  final Color color;

  const StatusDot({
    super.key,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.28),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }
}

class _NotificationTypeBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color backgroundColor;

  const _NotificationTypeBadge({
    required this.label,
    required this.color,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class NotificationVisualStyle {
  final IconData icon;
  final Color color;
  final Color softColor;

  const NotificationVisualStyle({
    required this.icon,
    required this.color,
    required this.softColor,
  });
}
