import 'package:flutter/material.dart';

import '../core/session_manager.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../models/notification.dart';
import '../services/api_service.dart';
import '../widgets/common/app_page.dart';
import '../widgets/common/app_surface_card.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/error_view.dart';
import '../widgets/common/loading_view.dart';
import '../widgets/common/page_banner.dart';
import '../widgets/common/section_header.dart';
import '../widgets/notifications/notification_tile.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<NotificationModel>> _future;
  bool _refreshing = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<NotificationModel>> _load() async {
    final user = SessionManager.instance.currentUser.value!;
    return ApiService.instance.fetchNotifications(user.id);
  }

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    try {
      final nextFuture = _load();
      setState(() => _future = nextFuture);
      await nextFuture;
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Centre de notifications actualise.')),
      );
    } finally {
      if (mounted) {
        setState(() => _refreshing = false);
      }
    }
  }

  Future<void> _openNotification(NotificationModel notification) async {
    if (!notification.isRead) {
      await ApiService.instance.markNotificationRead(notification.id);
      if (mounted) {
        setState(() => _future = _load());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<NotificationModel>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView(
              message: 'Chargement du centre de notifications...');
        }
        if (snapshot.hasError) {
          return ErrorView(
            title: 'Notifications indisponibles',
            message:
                'Impossible de recuperer vos notifications pour le moment.',
            onRetry: () => setState(() => _future = _load()),
          );
        }

        final notifications = snapshot.data ?? [];
        final unreadCount = notifications.where((item) => !item.isRead).length;
        final readCount = notifications.length - unreadCount;

        return AppPage(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                PageBanner(
                  eyebrow: 'MESSAGERIE INSTITUTIONNELLE',
                  title: 'Notifications et suivi',
                  subtitle: unreadCount == 0
                      ? 'Vos informations institutionnelles sont a jour et toutes vos notifications ont ete consultees.'
                      : '$unreadCount notification(s) non lue(s) necessitent votre attention dans l espace ISG Bizerte.',
                  footer: [
                    _SummaryBadge(
                      icon: Icons.mark_email_unread_outlined,
                      label: '$unreadCount non lue(s)',
                    ),
                    _SummaryBadge(
                      icon: Icons.inventory_2_outlined,
                      label: '${notifications.length} au total',
                    ),
                  ],
                  trailing: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.14),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: _refreshing ? null : _refresh,
                    icon: _refreshing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.refresh_rounded),
                    label:
                        Text(_refreshing ? 'Actualisation...' : 'Actualiser'),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppSurfaceCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: _InlineMetric(
                          title: 'Nouvelles',
                          value: '$unreadCount',
                          accent: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _InlineMetric(
                          title: 'Lues',
                          value: '$readCount',
                          accent: AppColors.secondary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _InlineMetric(
                          title: 'Total',
                          value: '${notifications.length}',
                          accent: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  eyebrow: 'FIL D ACTIVITE',
                  title: 'Activite recente',
                  subtitle:
                      'Les confirmations, annulations et validations de presence apparaissent ici avec un habillage adapte.',
                ),
                const SizedBox(height: AppSpacing.md),
                if (notifications.isEmpty)
                  const EmptyState(
                    icon: Icons.notifications_off_outlined,
                    title: 'Aucune notification pour le moment',
                    description:
                        'Les confirmations d inscription, annulations et validations de presence apparaitront ici des qu une action concernera votre compte.',
                  )
                else
                  ...notifications.map(
                    (notification) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: NotificationTile(
                        notification: notification,
                        onTap: () => _openNotification(notification),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SummaryBadge({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _InlineMetric extends StatelessWidget {
  final String title;
  final String value;
  final Color accent;

  const _InlineMetric({
    required this.title,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
