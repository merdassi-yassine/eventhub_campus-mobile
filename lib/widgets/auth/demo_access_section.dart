import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';

class DemoAccessSection extends StatelessWidget {
  final List<Widget> actions;

  const DemoAccessSection({
    super.key,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 500;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.surfaceMuted.withValues(alpha: 0.96),
                AppColors.surfaceSoftBlue.withValues(alpha: 0.72),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFDDE5EF)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flex(
                direction: compact ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: compact
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: compact ? 0 : 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(
                              AppRadius.pill,
                            ),
                            border: Border.all(color: AppColors.borderSoft),
                          ),
                          child: Text(
                            'Accès démo',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.12,
                                    ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Accès de démonstration',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.2,
                                    height: 1.16,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: compact ? 0 : 8,
                    height: compact ? 6 : 0,
                  ),
                  Expanded(
                    flex: compact ? 0 : 6,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      alignment:
                          compact ? WrapAlignment.start : WrapAlignment.end,
                      children: actions,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Connexion rapide par rôle pour la démonstration.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textMuted,
                      fontWeight: FontWeight.w600,
                      fontSize: 10.4,
                      height: 1.16,
                    ),
              ),
            ],
          ),
        );
      },
    );
  }
}
