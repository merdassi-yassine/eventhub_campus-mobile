import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../models/user.dart';
import '../common/role_badge.dart';

class UserManagementCard extends StatelessWidget {
  final UserModel user;
  final VoidCallback onOpenDetails;
  final VoidCallback? onApprove;
  final VoidCallback? onToggleActive;

  const UserManagementCard({
    super.key,
    required this.user,
    required this.onOpenDetails,
    this.onApprove,
    this.onToggleActive,
  });

  @override
  Widget build(BuildContext context) {
    final roleColor = switch (user.role) {
      'admin' => AppColors.primaryDark,
      'organizer' => AppColors.accent,
      _ => AppColors.info,
    };

    return InkWell(
      onTap: onOpenDetails,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Ink(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 16,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: roleColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Icons.person_rounded, color: roleColor),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.fullName,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                      ),
                    ],
                  ),
                ),
                RoleBadge(role: user.role, emphasize: true),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _MetaPill(
                  icon: user.isActive
                      ? Icons.verified_outlined
                      : Icons.pause_circle_outline_rounded,
                  label: user.isActive ? 'Actif' : 'Inactif',
                  color: user.isActive ? AppColors.success : AppColors.danger,
                ),
                _MetaPill(
                  icon: user.pendingApproval
                      ? Icons.schedule_rounded
                      : Icons.approval_rounded,
                  label: user.pendingApproval
                      ? 'Demande organisateur'
                      : 'Statut valide',
                  color:
                      user.pendingApproval ? AppColors.warning : AppColors.info,
                ),
                _MetaPill(
                  icon: user.authProvider == 'google'
                      ? Icons.g_mobiledata_rounded
                      : Icons.lock_outline_rounded,
                  label: user.authProvider == 'google' ? 'Google' : 'Local',
                  color: AppColors.primary,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '${user.department} • demande: ${user.requestedRole}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                if (user.pendingApproval && onApprove != null)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onApprove,
                      icon: const Icon(Icons.verified_user_rounded),
                      label: const Text('Approuver'),
                    ),
                  ),
                if (user.pendingApproval && onApprove != null)
                  const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onToggleActive,
                    icon: Icon(user.isActive
                        ? Icons.person_off_outlined
                        : Icons.person_add_alt_rounded),
                    label: Text(user.isActive ? 'Desactiver' : 'Reactiver'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _MetaPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}
