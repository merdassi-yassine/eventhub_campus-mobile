import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';
import '../models/event.dart';
import '../services/api_service.dart';
import '../widgets/common/app_page.dart';
import '../widgets/common/app_surface_card.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/error_view.dart';
import '../widgets/common/loading_view.dart';
import '../widgets/common/page_banner.dart';
import '../widgets/common/section_header.dart';
import '../widgets/events/event_card.dart';
import 'event_detail_screen.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  late Future<List<EventModel>> _future;
  String _query = '';
  String _selectedCategory = 'Tous';

  @override
  void initState() {
    super.initState();
    _future = ApiService.instance.fetchEvents();
  }

  Future<void> _reload() async {
    setState(() {
      _future = ApiService.instance.fetchEvents();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<EventModel>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView(
              message: 'Preparation du catalogue des evenements...');
        }
        if (snapshot.hasError) {
          return ErrorView(
            message: snapshot.error.toString(),
            onRetry: _reload,
          );
        }

        final events = snapshot.data ?? [];
        final categories =
            <String>{'Tous', ...events.map((event) => event.category)}.toList();
        final filtered = events.where((event) {
          final matchesCategory = _selectedCategory == 'Tous' ||
              event.category == _selectedCategory;
          final query = _query.toLowerCase();
          final matchesQuery = query.isEmpty ||
              event.title.toLowerCase().contains(query) ||
              event.location.toLowerCase().contains(query) ||
              event.description.toLowerCase().contains(query);
          return matchesCategory && matchesQuery;
        }).toList();

        return AppPage(
          child: RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                PageBanner(
                  eyebrow: 'CALENDRIER INSTITUTIONNEL',
                  title: 'Evenements de l ISG Bizerte',
                  subtitle:
                      'Consultez les conferences, forums, workshops et activites annonces dans le cadre de la vie academique et institutionnelle.',
                  footer: [
                    _BannerPill(label: '${events.length} au total'),
                    _BannerPill(label: '${filtered.length} visibles'),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                AppSurfaceCard(
                  child: Column(
                    children: [
                      TextField(
                        onChanged: (value) => setState(() => _query = value),
                        decoration: const InputDecoration(
                          hintText: 'Rechercher par titre, lieu ou mot-cle',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final category in categories) ...[
                                FilterChip(
                                  selected: _selectedCategory == category,
                                  label: Text(category),
                                  onSelected: (_) => setState(
                                      () => _selectedCategory = category),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  eyebrow: 'PARCOURS ETUDIANT',
                  title: '${filtered.length} evenement(s) affiche(s)',
                  subtitle:
                      'Parcourez les activites publiees et ouvrez une fiche pour consulter le detail ou engager une inscription.',
                  trailing: TextButton.icon(
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Actualiser'),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (filtered.isEmpty)
                  const EmptyState(
                    icon: Icons.event_busy_rounded,
                    title: 'Aucun evenement ne correspond',
                    description:
                        'Essayez un autre filtre ou revenez plus tard pour les nouvelles activites campus.',
                  )
                else
                  ...filtered.map(
                    (event) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: EventCard(
                        event: event,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  EventDetailScreen(eventId: event.id),
                            ),
                          );
                        },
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

class _BannerPill extends StatelessWidget {
  final String label;

  const _BannerPill({required this.label});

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
