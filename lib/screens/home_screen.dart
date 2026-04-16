import 'package:flutter/material.dart';

import '../core/session_manager.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../widgets/common/institution_signature.dart';
import '../widgets/common/role_badge.dart';
import 'admin_users_screen.dart';
import 'analytics_screen.dart';
import 'event_create_screen.dart';
import 'events_screen.dart';
import 'notifications_screen.dart';
import 'registrations_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final session = SessionManager.instance;
    final user = session.currentUser.value!;
    final organizer = session.isOrganizer;
    final admin = session.isAdmin;

    final pages = <Widget>[
      EventsScreen(key: ValueKey('events-$organizer-$admin')),
      RegistrationsScreen(key: ValueKey('registrations-$organizer-$admin')),
      NotificationsScreen(key: ValueKey('notifications-$organizer-$admin')),
      if (organizer) const EventCreateScreen(),
      if (organizer) const AnalyticsScreen(),
      if (admin) const AdminUsersScreen(),
    ];

    final destinations = <({IconData icon, String label})>[
      (icon: Icons.event_available_rounded, label: 'Evenements'),
      (icon: Icons.assignment_turned_in_rounded, label: 'Inscriptions'),
      (icon: Icons.notifications_active_rounded, label: 'Notifications'),
      if (organizer)
        (icon: Icons.add_circle_outline_rounded, label: 'Creation'),
      if (organizer)
        (icon: Icons.dashboard_customize_rounded, label: 'Dashboard'),
      if (admin) (icon: Icons.manage_accounts_rounded, label: 'Utilisateurs'),
    ];

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 96,
        titleSpacing: AppSpacing.md,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const InstitutionSignature(
                      foreground: AppColors.primaryDark,
                      compact: true,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      user.pendingApproval
                          ? '${user.fullName} • demande organisateur en attente'
                          : user.fullName,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          RoleBadge(role: user.role, emphasize: true),
          const SizedBox(width: AppSpacing.sm),
          Container(
            margin: const EdgeInsets.only(right: AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: TextButton.icon(
              onPressed: () async => SessionManager.instance.logout(),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Deconnexion'),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: _HomeBottomBar(
        destinations: destinations,
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
    );
  }
}

class _HomeBottomBar extends StatelessWidget {
  final List<({IconData icon, String label})> destinations;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const _HomeBottomBar({
    required this.destinations,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 78,
          child: Row(
            children: [
              for (var i = 0; i < destinations.length; i++)
                Expanded(
                  child: _BottomBarItem(
                    icon: destinations[i].icon,
                    label: destinations[i].label,
                    selected: i == selectedIndex,
                    isDense: destinations.length >= 5,
                    onTap: () => onDestinationSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool isDense;
  final VoidCallback onTap;

  const _BottomBarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.isDense,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final foreground =
        selected ? AppColors.primaryDark : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isDense ? 2 : 4,
          vertical: 8,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isDense ? 8 : 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary.withValues(alpha: 0.10)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Icon(
                icon,
                size: isDense ? 18 : 20,
                color: foreground,
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 14,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: isDense ? 10 : 11,
                        fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w700,
                        color: foreground,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
