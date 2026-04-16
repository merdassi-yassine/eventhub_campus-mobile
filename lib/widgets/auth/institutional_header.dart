import 'package:flutter/material.dart';

import '../../core/constants/institution_branding.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';

class InstitutionalHeader extends StatelessWidget {
  final Color foreground;
  final Color mutedForeground;

  const InstitutionalHeader({
    super.key,
    required this.foreground,
    required this.mutedForeground,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          InstitutionBranding.republic,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: mutedForeground,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
        ),
        const SizedBox(height: 2),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Text(
            InstitutionBranding.ministry,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: mutedForeground,
                  fontWeight: FontWeight.w700,
                  height: 1.32,
                ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 52,
          height: 2,
          decoration: BoxDecoration(
            color: AppColors.officialRed.withValues(alpha: 0.88),
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
        ),
      ],
    );
  }
}
