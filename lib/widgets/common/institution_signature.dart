import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class InstitutionSignature extends StatelessWidget {
  final Color foreground;
  final Color? mutedForeground;
  final bool compact;
  final bool showPlatformTagline;

  const InstitutionSignature({
    super.key,
    required this.foreground,
    this.mutedForeground,
    this.compact = false,
    this.showPlatformTagline = true,
  });

  @override
  Widget build(BuildContext context) {
    final secondary = mutedForeground ?? foreground.withValues(alpha: 0.74);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: compact ? 42 : 52,
          height: compact ? 42 : 52,
          decoration: BoxDecoration(
            color: foreground.withValues(alpha: compact ? 0.10 : 0.08),
            borderRadius: BorderRadius.circular(compact ? 14 : 18),
            border: Border.all(color: foreground.withValues(alpha: 0.18)),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.account_balance_rounded,
                color: foreground,
                size: compact ? 20 : 24,
              ),
              Positioned(
                top: compact ? 7 : 8,
                right: compact ? 7 : 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.officialRed,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Universite de Carthage',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: secondary,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                'Institut Superieur de Gestion de Bizerte',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w800,
                    ),
              ),
              if (showPlatformTagline) ...[
                const SizedBox(height: 3),
                Text(
                  'Plateforme interne de gestion des evenements',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: secondary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
