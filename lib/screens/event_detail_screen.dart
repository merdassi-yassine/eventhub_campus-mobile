import 'package:flutter/material.dart';

import '../core/session_manager.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/utils/app_formatters.dart';
import '../models/event.dart';
import '../models/registration.dart';
import '../services/api_service.dart';
import '../widgets/common/app_page.dart';
import '../widgets/common/app_stat.dart';
import '../widgets/common/app_surface_card.dart';
import '../widgets/common/error_view.dart';
import '../widgets/common/loading_view.dart';
import '../widgets/common/primary_button.dart';
import '../widgets/common/status_chip.dart';

class EventDetailScreen extends StatefulWidget {
  final int eventId;

  const EventDetailScreen({super.key, required this.eventId});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late Future<
      ({
        EventModel event,
        List<RegistrationModel> userRegistrations,
        List<RegistrationModel> eventRegistrations
      })> _future;
  bool _submitting = false;
  bool _isRegistered = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<
      ({
        EventModel event,
        List<RegistrationModel> userRegistrations,
        List<RegistrationModel> eventRegistrations
      })> _load() async {
    final user = SessionManager.instance.currentUser.value!;
    final eventFuture = ApiService.instance.fetchEvent(widget.eventId);
    final userRegistrationsFuture =
        ApiService.instance.fetchUserRegistrations(user.id);
    final eventRegistrationsFuture =
        ApiService.instance.fetchEventRegistrations(widget.eventId);

    final event = await eventFuture;
    final userRegistrations = await userRegistrationsFuture;
    final eventRegistrations = await eventRegistrationsFuture;
    _isRegistered = userRegistrations.any(
      (item) => item.eventId == widget.eventId && item.status == 'registered',
    );
    return (
      event: event,
      userRegistrations: userRegistrations,
      eventRegistrations: eventRegistrations,
    );
  }

  int _occupiedSeats(List<RegistrationModel> registrations) {
    return registrations
        .where(
          (item) => item.status == 'registered' || item.status == 'validated',
        )
        .length;
  }

  Future<void> _register(
    EventModel event, {
    required bool isFull,
    required bool hasStarted,
    required bool isPast,
  }) async {
    if (isPast) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cet evenement est termine. Les inscriptions sont fermees.',
          ),
        ),
      );
      return;
    }
    if (hasStarted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'La session a deja commence. Les inscriptions ne sont plus disponibles.',
          ),
        ),
      );
      return;
    }
    if (isFull) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'La capacite maximale est atteinte pour cet evenement.',
          ),
        ),
      );
      return;
    }

    final user = SessionManager.instance.currentUser.value!;
    setState(() => _submitting = true);
    try {
      await ApiService.instance.registerToEvent(user.id, event.id);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inscription enregistree avec succes.')),
      );
      setState(() {
        _isRegistered = true;
        _future = _load();
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fiche evenement')),
      body: FutureBuilder<
          ({
            EventModel event,
            List<RegistrationModel> userRegistrations,
            List<RegistrationModel> eventRegistrations
          })>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView(
                message: 'Chargement du detail evenement...');
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: snapshot.error.toString(),
              onRetry: () => setState(() => _future = _load()),
            );
          }

          final event = snapshot.data!.event;
          final eventRegistrations = snapshot.data!.eventRegistrations;
          final now = DateTime.now();
          final hasStarted = !event.startDate.isAfter(now);
          final isPast = event.endDate.isBefore(now);
          final occupiedSeats = _occupiedSeats(eventRegistrations);
          final remainingSeats = (event.capacity - occupiedSeats).clamp(
            0,
            event.capacity,
          );
          final seatProgress =
              event.capacity == 0 ? 0.0 : occupiedSeats / event.capacity;
          final isFull = occupiedSeats >= event.capacity;
          final availability = _resolveAvailability(
            isRegistered: _isRegistered,
            hasStarted: hasStarted,
            isPast: isPast,
            isFull: isFull,
          );
          final statusText = switch (availability) {
            _EventRegistrationAvailability.registered =>
              'Inscription confirmee',
            _EventRegistrationAvailability.full => 'Capacite atteinte',
            _EventRegistrationAvailability.closedStarted =>
              'Inscriptions fermees',
            _EventRegistrationAvailability.closedPast => 'Evenement termine',
            _EventRegistrationAvailability.open => 'Inscription ouverte',
          };
          final helperText = switch (availability) {
            _EventRegistrationAvailability.registered =>
              'Votre participation est deja enregistree. Vous recevrez les mises a jour liees a cet evenement.',
            _EventRegistrationAvailability.full =>
              'Toutes les places disponibles sont actuellement mobilisees pour cette session.',
            _EventRegistrationAvailability.closedStarted =>
              'La session a deja commence. Les nouvelles inscriptions ne sont plus autorisees.',
            _EventRegistrationAvailability.closedPast =>
              'Cet evenement est acheve. La fiche reste disponible pour consultation.',
            _EventRegistrationAvailability.open =>
              'Reserve votre place pour recevoir les notifications et preparer votre participation.',
          };
          final ctaLabel = switch (availability) {
            _EventRegistrationAvailability.registered =>
              'Inscription confirmee',
            _EventRegistrationAvailability.full => 'Evenement complet',
            _EventRegistrationAvailability.closedStarted =>
              'Inscriptions fermees',
            _EventRegistrationAvailability.closedPast => 'Evenement termine',
            _EventRegistrationAvailability.open => 'S inscrire maintenant',
          };
          final ctaIcon = switch (availability) {
            _EventRegistrationAvailability.registered => Icons.verified_rounded,
            _EventRegistrationAvailability.full => Icons.groups_2_outlined,
            _EventRegistrationAvailability.closedStarted =>
              Icons.schedule_rounded,
            _EventRegistrationAvailability.closedPast => Icons.history_rounded,
            _EventRegistrationAvailability.open =>
              Icons.app_registration_rounded,
          };
          final occupancyTitle = isPast
              ? 'Participation finale'
              : hasStarted
                  ? 'Participation en cours'
                  : 'Occupation actuelle';
          final occupancyText = isPast
              ? '$occupiedSeats participation(s) ont ete enregistree(s) pour cet evenement.'
              : hasStarted
                  ? 'La session a deja commence. Les inscriptions sont desormais cloturees.'
                  : isFull
                      ? 'Capacite maximale atteinte pour cet evenement.'
                      : '$remainingSeats place(s) encore disponible(s) avant ouverture complete.';
          final occupancyColor = isPast
              ? AppColors.textSecondary
              : hasStarted
                  ? AppColors.info
                  : isFull
                      ? AppColors.warning
                      : AppColors.primary;

          return AppPage(
            child: ListView(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primaryDark, AppColors.primary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          StatusChip(label: event.category, prominent: true),
                          StatusChip(label: event.status, prominent: true),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        event.title,
                        style: Theme.of(context)
                            .textTheme
                            .headlineLarge
                            ?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Fiche institutionnelle de reference pour consulter les informations pratiques, preparer votre participation et suivre votre inscription.',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.white.withValues(alpha: 0.82),
                            ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        spacing: AppSpacing.md,
                        runSpacing: AppSpacing.md,
                        children: [
                          _BannerInfo(
                              icon: Icons.schedule_rounded,
                              label: AppFormatters.eventRange(
                                  event.startDate, event.endDate)),
                          _BannerInfo(
                              icon: Icons.location_on_outlined,
                              label: event.location),
                          _BannerInfo(
                              icon: Icons.groups_2_outlined,
                              label: '${event.capacity} places'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final stacked = constraints.maxWidth < 860;
                    final detailsColumn = Column(
                      children: [
                        _DetailSection(
                          title: 'Description',
                          child: Text(event.description),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        _DetailSection(
                          title: 'Informations pratiques',
                          child: Column(
                            children: [
                              AppStat(
                                icon: Icons.calendar_month_rounded,
                                label: 'Date de debut',
                                value: AppFormatters.dateTime(event.startDate),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppStat(
                                icon: Icons.flag_circle_rounded,
                                label: 'Fin estimee',
                                value: AppFormatters.dateTime(event.endDate),
                                color: AppColors.secondary,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppStat(
                                icon: Icons.person_outline_rounded,
                                label: 'Organisateur',
                                value: 'Compte #${event.organizerId}',
                                color: AppColors.accent,
                              ),
                            ],
                          ),
                        ),
                      ],
                    );

                    final participationSection = _DetailSection(
                      title: 'Participation',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  statusText,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ),
                              _AvailabilityBadge(
                                availability: availability,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceSoftBlue,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                              border: Border.all(
                                color: AppColors.borderSoft,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      occupancyTitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w800,
                                            letterSpacing: 0.4,
                                          ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '$occupiedSeats / ${event.capacity}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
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
                                    value: seatProgress.clamp(0.0, 1.0),
                                    backgroundColor: Colors.white.withValues(
                                      alpha: 0.72,
                                    ),
                                    color: occupancyColor,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  occupancyText,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                        height: 1.45,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            helperText,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: AppColors.textSecondary,
                                  height: 1.55,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          PrimaryButton(
                            label: ctaLabel,
                            icon: ctaIcon,
                            loading: _submitting,
                            onPressed: availability ==
                                    _EventRegistrationAvailability.open
                                ? () => _register(
                                      event,
                                      isFull: isFull,
                                      hasStarted: hasStarted,
                                      isPast: isPast,
                                    )
                                : null,
                          ),
                        ],
                      ),
                    );

                    if (stacked) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          detailsColumn,
                          const SizedBox(height: AppSpacing.md),
                          participationSection,
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: detailsColumn,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          flex: 2,
                          child: participationSection,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

_EventRegistrationAvailability _resolveAvailability({
  required bool isRegistered,
  required bool hasStarted,
  required bool isPast,
  required bool isFull,
}) {
  if (isRegistered) {
    return _EventRegistrationAvailability.registered;
  }
  if (isPast) {
    return _EventRegistrationAvailability.closedPast;
  }
  if (hasStarted) {
    return _EventRegistrationAvailability.closedStarted;
  }
  if (isFull) {
    return _EventRegistrationAvailability.full;
  }
  return _EventRegistrationAvailability.open;
}

enum _EventRegistrationAvailability {
  registered,
  full,
  closedStarted,
  closedPast,
  open,
}

class _DetailSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _DetailSection({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _AvailabilityBadge extends StatelessWidget {
  final _EventRegistrationAvailability availability;

  const _AvailabilityBadge({required this.availability});

  @override
  Widget build(BuildContext context) {
    final (label, background, foreground, border) = switch (availability) {
      _EventRegistrationAvailability.registered => (
          'Confirmee',
          AppColors.success.withValues(alpha: 0.12),
          AppColors.success,
          AppColors.success.withValues(alpha: 0.18),
        ),
      _EventRegistrationAvailability.full => (
          'Complet',
          AppColors.warning.withValues(alpha: 0.14),
          AppColors.warning,
          AppColors.warning.withValues(alpha: 0.18),
        ),
      _EventRegistrationAvailability.closedStarted => (
          'Cloture',
          AppColors.info.withValues(alpha: 0.12),
          AppColors.info,
          AppColors.info.withValues(alpha: 0.18),
        ),
      _EventRegistrationAvailability.closedPast => (
          'Termine',
          AppColors.surfaceMuted,
          AppColors.textSecondary,
          AppColors.border,
        ),
      _EventRegistrationAvailability.open => (
          'Disponible',
          AppColors.primary.withValues(alpha: 0.10),
          AppColors.primaryDark,
          AppColors.primary.withValues(alpha: 0.14),
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.4,
            ),
      ),
    );
  }
}

class _BannerInfo extends StatelessWidget {
  final IconData icon;
  final String label;

  const _BannerInfo({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Colors.white),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
