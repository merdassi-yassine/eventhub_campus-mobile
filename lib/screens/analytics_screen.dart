import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../models/analytics.dart';
import '../models/event.dart';
import '../services/api_service.dart';
import '../widgets/common/app_page.dart';
import '../widgets/common/error_view.dart';
import '../widgets/common/loading_view.dart';
import '../widgets/common/page_banner.dart';
import '../widgets/stats/dashboard_action_card.dart';
import '../widgets/stats/stats_card.dart';
import 'event_create_screen.dart';
import 'registrations_screen.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  late Future<({AnalyticsModel analytics, List<EventModel> events})> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<({AnalyticsModel analytics, List<EventModel> events})> _load() async {
    final analytics = await ApiService.instance.fetchAnalytics();
    final events = await ApiService.instance.fetchEvents();
    return (analytics: analytics, events: events);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<({AnalyticsModel analytics, List<EventModel> events})>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView(
            message: 'Chargement du dashboard organisateur...',
          );
        }
        if (snapshot.hasError) {
          return ErrorView(
            message: snapshot.error.toString(),
            onRetry: () => setState(() => _future = _load()),
          );
        }

        final analytics = snapshot.data!.analytics;
        final events = snapshot.data!.events;
        final eventTitles = {for (final event in events) event.id: event.title};
        final totalEvents = events.length;
        final totalRegistrations = analytics.registrationsPerEvent
            .fold<int>(0, (sum, item) => sum + item.count);
        final totalAttendance = analytics.attendancePerEvent
            .fold<int>(0, (sum, item) => sum + item.count);

        return AppPage(
          child: ListView(
            children: [
              const PageBanner(
                eyebrow: 'PILOTAGE INSTITUTIONNEL',
                title: 'Tableau de bord organisateur',
                subtitle:
                    'Visualisez l activite declaree sur la plateforme, les inscriptions enregistrees et les presences confirmees dans une lecture utile a la coordination.',
              ),
              const SizedBox(height: AppSpacing.lg),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 980
                      ? 3
                      : constraints.maxWidth > 640
                          ? 2
                          : 1;
                  final cards = [
                    StatsCard(
                      title: 'Evenements',
                      value: '$totalEvents',
                      helper: 'Evenements disponibles dans la plateforme',
                      icon: Icons.event_available_rounded,
                      color: AppColors.primary,
                    ),
                    StatsCard(
                      title: 'Inscriptions',
                      value: '$totalRegistrations',
                      helper:
                          'Participants confirmes tous evenements confondus',
                      icon: Icons.how_to_reg_rounded,
                      color: AppColors.secondary,
                    ),
                    StatsCard(
                      title: 'Presences',
                      value: '$totalAttendance',
                      helper: 'Validations de presence effectuees',
                      icon: Icons.verified_user_rounded,
                      color: AppColors.accent,
                    ),
                  ];

                  return Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: [
                      for (final card in cards)
                        SizedBox(
                          width: columns == 1
                              ? double.infinity
                              : (constraints.maxWidth -
                                      ((columns - 1) * AppSpacing.md)) /
                                  columns,
                          child: card,
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 760;
                  final actionCards = [
                    DashboardActionCard(
                      icon: Icons.add_circle_outline_rounded,
                      title: 'Publier rapidement',
                      description:
                          'Ajoutez un nouvel evenement avec une structure claire et une presentation professionnelle.',
                      color: AppColors.primary,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const EventCreateScreen(),
                          ),
                        );
                      },
                    ),
                    DashboardActionCard(
                      icon: Icons.rule_folder_outlined,
                      title: 'Suivre les validations',
                      description:
                          'Controlez inscriptions et presences sans quitter votre espace d administration.',
                      color: AppColors.secondary,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const RegistrationsScreen(),
                          ),
                        );
                      },
                    ),
                  ];

                  if (compact) {
                    return Column(
                      children: [
                        for (var i = 0; i < actionCards.length; i++) ...[
                          actionCards[i],
                          if (i < actionCards.length - 1)
                            const SizedBox(height: AppSpacing.md),
                        ],
                      ],
                    );
                  }

                  return Row(
                    children: [
                      for (var i = 0; i < actionCards.length; i++) ...[
                        Expanded(child: actionCards[i]),
                        if (i < actionCards.length - 1)
                          const SizedBox(width: AppSpacing.md),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              _AnalyticsSection(
                title: 'Top inscriptions',
                metrics: analytics.registrationsPerEvent,
                titles: eventTitles,
                icon: Icons.leaderboard_rounded,
              ),
              const SizedBox(height: AppSpacing.md),
              _AnalyticsSection(
                title: 'Top presences',
                metrics: analytics.attendancePerEvent,
                titles: eventTitles,
                icon: Icons.fact_check_rounded,
              ),
              const SizedBox(height: AppSpacing.md),
              _AnalyticsSection(
                title: 'Evenements populaires',
                metrics: analytics.popularEvents,
                titles: eventTitles,
                icon: Icons.trending_up_rounded,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AnalyticsSection extends StatelessWidget {
  final String title;
  final List<EventMetric> metrics;
  final Map<int, String> titles;
  final IconData icon;

  const _AnalyticsSection({
    required this.title,
    required this.metrics,
    required this.titles,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Text(title, style: Theme.of(context).textTheme.titleLarge),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          if (metrics.isEmpty)
            Text(
              'Aucune donnee disponible.',
              style: Theme.of(context).textTheme.bodyMedium,
            )
          else
            ...metrics.take(5).map(
                  (metric) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            titles[metric.eventId] ??
                                'Evenement #${metric.eventId}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${metric.count}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.primaryDark,
                                      fontWeight: FontWeight.w800,
                                    ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}
