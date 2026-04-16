import 'package:flutter/material.dart';

import '../core/session_manager.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/utils/app_formatters.dart';
import '../models/event.dart';
import '../models/registration.dart';
import '../services/api_service.dart';
import '../widgets/common/app_page.dart';
import '../widgets/common/app_surface_card.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/error_view.dart';
import '../widgets/common/loading_view.dart';
import '../widgets/common/page_banner.dart';
import '../widgets/common/primary_button.dart';
import '../widgets/common/status_chip.dart';
import 'event_attendees_screen.dart';

class RegistrationsScreen extends StatefulWidget {
  const RegistrationsScreen({super.key});

  @override
  State<RegistrationsScreen> createState() => _RegistrationsScreenState();
}

class _RegistrationsScreenState extends State<RegistrationsScreen> {
  late Future<
      ({
        List<RegistrationModel> registrations,
        List<EventModel> events,
        List<EventModel> managedEvents
      })> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<
      ({
        List<RegistrationModel> registrations,
        List<EventModel> events,
        List<EventModel> managedEvents
      })> _load() async {
    final user = SessionManager.instance.currentUser.value!;
    final events = await ApiService.instance.fetchEvents();

    if (user.isOrganizer) {
      final managedEvents =
          events.where((event) => event.organizerId == user.id).toList();
      final registrations = <RegistrationModel>[];
      for (final event in managedEvents) {
        final eventRegistrations =
            await ApiService.instance.fetchEventRegistrations(event.id);
        registrations.addAll(eventRegistrations);
      }
      return (
        registrations: registrations,
        events: events,
        managedEvents: managedEvents,
      );
    }

    final registrations = await ApiService.instance.fetchUserRegistrations(
      user.id,
    );
    return (
      registrations: registrations,
      events: events,
      managedEvents: <EventModel>[],
    );
  }

  Future<void> _cancel(int registrationId) async {
    await ApiService.instance.cancelRegistration(registrationId);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Inscription annulee.')),
    );
    setState(() => _future = _load());
  }

  @override
  Widget build(BuildContext context) {
    final organizer = SessionManager.instance.isOrganizer;

    return FutureBuilder<
        ({
          List<RegistrationModel> registrations,
          List<EventModel> events,
          List<EventModel> managedEvents
        })>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView(message: 'Chargement des inscriptions...');
        }
        if (snapshot.hasError) {
          return ErrorView(
            message: snapshot.error.toString(),
            onRetry: () => setState(() => _future = _load()),
          );
        }

        final registrations = snapshot.data!.registrations;
        final events = snapshot.data!.events;
        final managedEvents = snapshot.data!.managedEvents;
        final eventsById = {for (final event in events) event.id: event};
        final activeRegistrations =
            registrations.where((item) => item.status == 'registered').length;
        final pastEvents = registrations.where((registration) {
          final event = eventsById[registration.eventId];
          return event != null && event.endDate.isBefore(DateTime.now());
        }).length;

        return AppPage(
          child: ListView(
            children: [
              PageBanner(
                eyebrow: organizer ? 'ESPACE ORGANISATEUR' : 'ESPACE ETUDIANT',
                title: organizer
                    ? 'Pilotage des inscriptions'
                    : 'Mes inscriptions actives',
                subtitle: organizer
                    ? 'Suivez les evenements que vous organisez, consultez le volume de participants et ouvrez rapidement l ecran de validation des presences.'
                    : 'Retrouvez vos evenements confirmes, leurs informations essentielles et les actions encore disponibles depuis votre espace personnel.',
                footer: organizer
                    ? [
                        _BannerBadge(
                          label: '${managedEvents.length} evenement(s)',
                        ),
                        _BannerBadge(
                          label: '${registrations.length} participant(s)',
                        ),
                        _BannerBadge(
                          label: '$activeRegistrations inscription(s) active(s)',
                        ),
                      ]
                    : [
                        _BannerBadge(
                          label: '${registrations.length} inscription(s)',
                        ),
                        _BannerBadge(
                          label: '$activeRegistrations active(s)',
                        ),
                        if (pastEvents > 0)
                          _BannerBadge(
                            label: '$pastEvents evenement(s) passe(s)',
                          ),
                      ],
              ),
              const SizedBox(height: AppSpacing.lg),
              if (organizer)
                _OrganizerRegistrationsView(
                  events: managedEvents,
                  registrations: registrations,
                )
              else if (registrations.isEmpty)
                const EmptyState(
                  icon: Icons.assignment_outlined,
                  title: 'Aucune inscription enregistree',
                  description:
                      'Inscrivez-vous a un evenement depuis le catalogue pour le retrouver ici.',
                )
              else
                ...registrations.map((registration) {
                  final event = eventsById[registration.eventId];
                  final canCancel = registration.status == 'registered' &&
                      (event == null || event.startDate.isAfter(DateTime.now()));
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _RegistrationCard(
                      registration: registration,
                      event: event,
                      organizer: false,
                      onCancel: canCancel ? () => _cancel(registration.id) : null,
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

class _OrganizerRegistrationsView extends StatelessWidget {
  final List<EventModel> events;
  final List<RegistrationModel> registrations;

  const _OrganizerRegistrationsView({
    required this.events,
    required this.registrations,
  });

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const EmptyState(
        icon: Icons.event_busy_outlined,
        title: 'Aucun evenement a piloter',
        description:
            'Creez un evenement depuis l espace organisateur pour commencer a recevoir des inscriptions.',
      );
    }

    final registrationsByEvent = <int, List<RegistrationModel>>{};
    for (final registration in registrations) {
      registrationsByEvent
          .putIfAbsent(registration.eventId, () => <RegistrationModel>[])
          .add(registration);
    }

    return Column(
      children: [
        for (final event in events) ...[
          _OrganizerEventCard(
            event: event,
            registrations: registrationsByEvent[event.id] ?? const [],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _OrganizerEventCard extends StatelessWidget {
  final EventModel event;
  final List<RegistrationModel> registrations;

  const _OrganizerEventCard({
    required this.event,
    required this.registrations,
  });

  @override
  Widget build(BuildContext context) {
    final registeredCount =
        registrations.where((item) => item.status == 'registered').length;
    final cancelledCount =
        registrations.where((item) => item.status == 'cancelled').length;
    final fillRate = event.capacity == 0
        ? 0.0
        : (registeredCount / event.capacity).clamp(0.0, 1.0);

    return AppSurfaceCard(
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
                      'EVENEMENT ORGANISE',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      event.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w800,
                            height: 1.18,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${event.location} • ${AppFormatters.eventRange(event.startDate, event.endDate)}',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusChip(label: event.status, prominent: true),
                  const SizedBox(height: AppSpacing.xs),
                  StatusChip(label: event.category),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            event.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _TimelinePill(
                icon: Icons.people_alt_outlined,
                label: '$registeredCount inscrit(s)',
              ),
              _TimelinePill(
                icon: Icons.person_off_outlined,
                label: '$cancelledCount annulation(s)',
              ),
              _TimelinePill(
                icon: Icons.groups_2_outlined,
                label: 'Capacite ${event.capacity}',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'TAUX DE REMPLISSAGE',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                    ),
                    const Spacer(),
                    Text(
                      '$registeredCount / ${event.capacity}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    minHeight: 8,
                    value: fillRate,
                    backgroundColor: Colors.white,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  registeredCount == 0
                      ? 'Aucun participant n est encore inscrit sur cet evenement.'
                      : 'Ouvrez la liste detaillee pour suivre les participants et lancer la validation des presences.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                ),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: 'Voir les inscrits et valider',
                  icon: Icons.qr_code_scanner_rounded,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => EventAttendeesScreen(
                          eventId: event.id,
                          eventTitle: event.title,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerBadge extends StatelessWidget {
  final String label;

  const _BannerBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}

class _TimelinePill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TimelinePill({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.xs),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _RegistrationCard extends StatelessWidget {
  final RegistrationModel registration;
  final EventModel? event;
  final bool organizer;
  final VoidCallback? onCancel;

  const _RegistrationCard({
    required this.registration,
    required this.event,
    required this.organizer,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final title = event?.title ?? 'Evenement #${registration.eventId}';
    final now = DateTime.now();
    final hasStarted = event != null && !event!.startDate.isAfter(now);
    final isPast = event != null && event!.endDate.isBefore(now);
    final canCancel = !organizer && onCancel != null;
    final actionState = canCancel
        ? _RegistrationActionState.available
        : isPast
            ? _RegistrationActionState.closedPast
            : hasStarted
                ? _RegistrationActionState.closedStarted
                : _RegistrationActionState.none;
    final description = event?.description.trim();

    return AppSurfaceCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 900;
          const buttonWidth = 280.0;

          final actionButton = canCancel
              ? OutlinedButton.icon(
                  onPressed: onCancel,
                  icon: const Icon(Icons.cancel_outlined),
                  label: const Text('Annuler mon inscription'),
                )
              : null;

          return Column(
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
                          'EVENEMENT INSCRIT',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          title,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w800,
                                    height: 1.18,
                                  ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          event != null
                              ? '${event!.location} • ${AppFormatters.eventRange(event!.startDate, event!.endDate)}'
                              : 'Les informations detaillees de cet evenement ne sont pas disponibles.',
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      StatusChip(label: registration.status, prominent: true),
                      if (event != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        StatusChip(label: event!.status),
                      ],
                    ],
                  ),
                ],
              ),
              if (description != null && description.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.55,
                      ),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _TimelinePill(
                    icon: isPast
                        ? Icons.history_toggle_off_rounded
                        : Icons.upcoming_rounded,
                    label: isPast ? 'Evenement passe' : 'Evenement a venir',
                  ),
                  if (registration.registeredAt != null)
                    _TimelinePill(
                      icon: Icons.check_circle_outline_rounded,
                      label:
                          'Inscrit le ${AppFormatters.dateTime(registration.registeredAt!)}',
                    ),
                  if (event != null)
                    _TimelinePill(
                      icon: Icons.group_outlined,
                      label: 'Capacite ${event!.capacity} places',
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: actionState == _RegistrationActionState.available
                      ? AppColors.surfaceSoftBlue
                      : AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(
                    color: actionState == _RegistrationActionState.available
                        ? AppColors.border
                        : AppColors.borderSoft,
                  ),
                ),
                child: OverflowBar(
                  alignment: MainAxisAlignment.start,
                  spacing: AppSpacing.md,
                  overflowSpacing: AppSpacing.md,
                  overflowAlignment: OverflowBarAlignment.start,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: compact ? 0 : 340,
                        maxWidth: compact ? double.infinity : 560,
                      ),
                      child: _ActionCopy(
                        registrationStatus: registration.status,
                        actionState: actionState,
                      ),
                    ),
                    if (actionButton != null)
                      const SizedBox(width: 0)
                    else
                      _ActionStateBadge(state: actionState),
                    if (actionButton != null)
                      SizedBox(
                        width: compact ? double.infinity : buttonWidth,
                        child: actionButton,
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ActionCopy extends StatelessWidget {
  final String registrationStatus;
  final _RegistrationActionState actionState;

  const _ActionCopy({
    required this.registrationStatus,
    required this.actionState,
  });

  @override
  Widget build(BuildContext context) {
    final title = switch (actionState) {
      _RegistrationActionState.available => 'ACTION DISPONIBLE',
      _RegistrationActionState.closedStarted => 'ACTION CLOTUREE',
      _RegistrationActionState.closedPast => 'ACTION TERMINEE',
      _RegistrationActionState.none => 'AUCUNE ACTION DISPONIBLE',
    };
    final description = switch (actionState) {
      _RegistrationActionState.available =>
        'Cette inscription peut etre annulee tant que la session n a pas encore commence.',
      _RegistrationActionState.closedStarted =>
        'La session est deja en cours. L annulation n est plus disponible depuis votre espace personnel.',
      _RegistrationActionState.closedPast =>
        'L evenement est termine. Cette inscription reste visible a titre de suivi et d historique.',
      _RegistrationActionState.none => registrationStatus == 'registered'
          ? 'Aucune action supplementaire n est actuellement disponible pour cette inscription.'
          : 'Aucune action supplementaire n est disponible pour cette inscription.',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          description,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
        ),
      ],
    );
  }
}

enum _RegistrationActionState {
  available,
  closedStarted,
  closedPast,
  none,
}

class _ActionStateBadge extends StatelessWidget {
  final _RegistrationActionState state;

  const _ActionStateBadge({required this.state});

  @override
  Widget build(BuildContext context) {
    final (icon, label, background, foreground, border) = switch (state) {
      _RegistrationActionState.closedStarted => (
          Icons.schedule_rounded,
          'Session en cours',
          const Color(0xFFEEF4FC),
          AppColors.info,
          const Color(0xFFD8E2F3),
        ),
      _RegistrationActionState.closedPast => (
          Icons.history_rounded,
          'Archivee',
          AppColors.surface,
          AppColors.textSecondary,
          AppColors.border,
        ),
      _RegistrationActionState.none => (
          Icons.lock_outline_rounded,
          'Action indisponible',
          AppColors.surface,
          AppColors.textSecondary,
          AppColors.borderSoft,
        ),
      _ => (
          Icons.lock_outline_rounded,
          'Indisponible',
          AppColors.surface,
          AppColors.textSecondary,
          AppColors.borderSoft,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: foreground),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}
