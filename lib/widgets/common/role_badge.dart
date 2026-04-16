import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class RoleBadge extends StatelessWidget {
  final String role;
  final bool emphasize;

  const RoleBadge({
    super.key,
    required this.role,
    this.emphasize = false,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = role.toLowerCase();
    final color = switch (normalized) {
      'admin' => AppColors.primaryDark,
      'organizer' => AppColors.accent,
      _ => AppColors.primary,
    };
    final background =
        emphasize ? color.withValues(alpha: 0.12) : AppColors.surfaceMuted;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: emphasize ? 12 : 10,
        vertical: emphasize ? 9 : 7,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            role.toUpperCase(),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
          ),
        ],
      ),
    );
  }
}
