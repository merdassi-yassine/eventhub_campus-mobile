import 'package:flutter/material.dart';

import '../core/utils/app_formatters.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../models/registration.dart';
import '../services/api_service.dart';
import '../widgets/common/app_page.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/error_view.dart';
import '../widgets/common/loading_view.dart';
import '../widgets/common/page_banner.dart';
import '../widgets/common/status_chip.dart';

class EventAttendeesScreen extends StatefulWidget {
  final int eventId;
  final String? eventTitle;

  const EventAttendeesScreen({
    super.key,
    required this.eventId,
    this.eventTitle,
  });

  @override
  State<EventAttendeesScreen> createState() => _EventAttendeesScreenState();
}

class _EventAttendeesScreenState extends State<EventAttendeesScreen> {
  late Future<List<RegistrationModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<RegistrationModel>> _load() async {
    return ApiService.instance.fetchEventRegistrations(widget.eventId);
  }

  Future<void> _validate(RegistrationModel attendee) async {
    await ApiService.instance.validateAttendance(
      registrationId: attendee.id,
      userId: attendee.userId,
      eventId: attendee.eventId,
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content:
              Text('Presence validee pour utilisateur #${attendee.userId}.')),
    );
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    final pageTitle = widget.eventTitle ?? 'Validation de presence';
    return Scaffold(
      appBar: AppBar(
        title: Text(pageTitle),
      ),
      body: FutureBuilder<List<RegistrationModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView(message: 'Chargement des participants...');
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: snapshot.error.toString(),
              onRetry: () => setState(() => _future = _load()),
            );
          }

          final attendees = snapshot.data ?? [];
          final registeredCount =
              attendees.where((item) => item.status == 'registered').length;
          return AppPage(
            child: ListView(
              children: [
                PageBanner(
                  eyebrow: 'SUIVI DES PRESENCES',
                  title: pageTitle,
                  subtitle:
                      'Validez la presence des participants confirmes. Chaque action met a jour la traçabilite de l evenement et les notifications associees.',
                  footer: [
                    _BannerPill(
                      icon: Icons.people_alt_outlined,
                      label: '${attendees.length} participants',
                    ),
                    _BannerPill(
                      icon: Icons.verified_outlined,
                      label: '$registeredCount a confirmer',
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                if (attendees.isEmpty)
                  const EmptyState(
                    icon: Icons.people_outline_rounded,
                    title: 'Aucun participant',
                    description:
                        'Les inscriptions valides apparaitront ici des qu un etudiant rejoindra cet evenement.',
                  )
                else
                  ...attendees.map(
                    (attendee) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _AttendeeCard(
                        attendee: attendee,
                        onValidate: attendee.status == 'registered'
                            ? () => _validate(attendee)
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AttendeeCard extends StatelessWidget {
  final RegistrationModel attendee;
  final VoidCallback? onValidate;

  const _AttendeeCard({
    required this.attendee,
    required this.onValidate,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 760;

        final identity = Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '#${attendee.userId}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Participant #${attendee.userId}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      _MetaTag(
                        icon: Icons.badge_outlined,
                        label: 'Inscription #${attendee.id}',
                      ),
                      if (attendee.registeredAt != null)
                        _MetaTag(
                          icon: Icons.schedule_outlined,
                          label: AppFormatters.dateTime(attendee.registeredAt!),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );

        final actions = Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: compact ? WrapAlignment.start : WrapAlignment.end,
          children: [
            StatusChip(label: attendee.status, prominent: true),
            FilledButton.icon(
              onPressed: onValidate,
              icon: const Icon(Icons.verified_rounded),
              label: Text(onValidate == null ? 'Validee' : 'Valider'),
            ),
          ],
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              identity,
              const SizedBox(height: AppSpacing.md),
              actions,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: identity),
            const SizedBox(width: AppSpacing.lg),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 250, maxWidth: 340),
              child: Align(
                alignment: Alignment.centerRight,
                child: actions,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MetaTag extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaTag({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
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

class _BannerPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _BannerPill({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: AppSpacing.xs),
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
