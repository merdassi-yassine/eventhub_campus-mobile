import 'package:flutter/material.dart';

import '../../core/theme/app_radius.dart';

class LoginTrustPoints extends StatelessWidget {
  const LoginTrustPoints({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        _TrustPoint(
          icon: Icons.verified_user_outlined,
          label: 'Accès réservé aux comptes institutionnels',
        ),
        SizedBox(height: 4),
        _TrustDivider(),
        SizedBox(height: 4),
        _TrustPoint(
          icon: Icons.fact_check_outlined,
          label: 'Validation administrative selon le rôle',
        ),
      ],
    );
  }
}

class _TrustPoint extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TrustPoint({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Icon(
            icon,
            color: Colors.white.withValues(alpha: 0.9),
            size: 11,
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.88),
                  fontWeight: FontWeight.w700,
                  fontSize: 11.8,
                  height: 1.18,
                ),
          ),
        ),
      ],
    );
  }
}

class _TrustDivider extends StatelessWidget {
  const _TrustDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 1,
      color: Colors.white.withValues(alpha: 0.08),
    );
  }
}
