import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

class HeroFeatureRow extends StatelessWidget {
  const HeroFeatureRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.045),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 420) {
            return Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: const [
                _FeatureItem(icon: Icons.event_outlined, label: 'Événements'),
                _FeatureItem(
                  icon: Icons.how_to_reg_outlined,
                  label: 'Inscriptions',
                ),
                _FeatureItem(icon: Icons.verified_outlined, label: 'Présences'),
                _FeatureItem(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifications',
                ),
              ],
            );
          }

          return const Row(
            children: [
              Expanded(
                child: _AlignedFeatureItem(
                  icon: Icons.event_outlined,
                  label: 'Événements',
                ),
              ),
              _FeatureDivider(),
              Expanded(
                child: _AlignedFeatureItem(
                  icon: Icons.how_to_reg_outlined,
                  label: 'Inscriptions',
                ),
              ),
              _FeatureDivider(),
              Expanded(
                child: _AlignedFeatureItem(
                  icon: Icons.verified_outlined,
                  label: 'Présences',
                ),
              ),
              _FeatureDivider(),
              Expanded(
                child: _AlignedFeatureItem(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifications',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FeatureItem({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white.withValues(alpha: 0.82)),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.84),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.02,
                ),
          ),
        ],
      ),
    );
  }
}

class _AlignedFeatureItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _AlignedFeatureItem({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 12, color: Colors.white.withValues(alpha: 0.82)),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.82),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.02,
                ),
          ),
        ),
      ],
    );
  }
}

class _FeatureDivider extends StatelessWidget {
  const _FeatureDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 14,
      color: Colors.white.withValues(alpha: 0.08),
    );
  }
}
