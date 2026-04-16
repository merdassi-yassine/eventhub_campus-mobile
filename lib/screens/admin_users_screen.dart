import 'package:flutter/material.dart';

import '../core/session_manager.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../widgets/admin/user_management_card.dart';
import '../widgets/common/app_page.dart';
import '../widgets/common/app_surface_card.dart';
import '../widgets/common/app_text_field.dart';
import '../widgets/common/empty_state.dart';
import '../widgets/common/error_view.dart';
import '../widgets/common/loading_view.dart';
import '../widgets/common/page_banner.dart';
import '../widgets/common/section_header.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  late Future<List<UserModel>> _future;
  final _queryController = TextEditingController();
  String _selectedRole = 'all';
  bool? _activeOnly;
  bool _pendingOnly = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<List<UserModel>> _load() {
    return ApiService.instance.fetchAdminUsers(
      query: _queryController.text,
      role: _selectedRole,
      active: _activeOnly,
      pendingApproval: _pendingOnly ? true : null,
    );
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  Future<void> _approve(UserModel user) async {
    await ApiService.instance.approveOrganizer(user.id);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${user.fullName} est maintenant organisateur.')),
    );
    await _refresh();
  }

  Future<void> _toggleActive(UserModel user) async {
    await ApiService.instance
        .updateAdminUser(user.id, {'is_active': !user.isActive});
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content:
              Text(user.isActive ? 'Compte desactive.' : 'Compte reactive.')),
    );
    await _refresh();
  }

  Future<void> _showDetails(UserModel user) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _UserDetailSheet(
        user: user,
        onRefresh: _refresh,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!SessionManager.instance.isAdmin) {
      return const AppPage(
        child: EmptyState(
          icon: Icons.admin_panel_settings_outlined,
          title: 'Acces reserve a l administration',
          description:
              'Seuls les administrateurs peuvent gerer les comptes utilisateurs.',
        ),
      );
    }

    return FutureBuilder<List<UserModel>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView(
              message: 'Chargement de l administration des utilisateurs...');
        }
        if (snapshot.hasError) {
          return ErrorView(
            title: 'Gestion des utilisateurs indisponible',
            message: snapshot.error.toString(),
            onRetry: _refresh,
          );
        }

        final users = snapshot.data ?? [];
        final pendingCount = users.where((user) => user.pendingApproval).length;
        final activeCount = users.where((user) => user.isActive).length;

        return AppPage(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                PageBanner(
                  eyebrow: 'ADMINISTRATION',
                  title: 'Administration des comptes',
                  subtitle:
                      'Pilotez les comptes institutionnels, traitez les demandes organisateur et gardez le controle des acces reserves a la communaute ISG Bizerte.',
                  footer: [
                    _HeaderBadge(label: '${users.length} comptes'),
                    _HeaderBadge(label: '$pendingCount en attente'),
                    _HeaderBadge(label: '$activeCount actifs'),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                AppSurfaceCard(
                  child: Column(
                    children: [
                      AppTextField(
                        controller: _queryController,
                        label: 'Recherche utilisateur',
                        hint: 'Nom, email ou departement',
                        prefixIcon: const Icon(Icons.search_rounded),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final compact = constraints.maxWidth < 760;
                          final roleDropdown = DropdownButtonFormField<String>(
                            initialValue: _selectedRole,
                            decoration: const InputDecoration(
                              labelText: 'Role',
                              prefixIcon: Icon(Icons.shield_outlined),
                            ),
                            items: const [
                              DropdownMenuItem(
                                  value: 'all',
                                  child: Text('Tous les roles')),
                              DropdownMenuItem(
                                  value: 'student', child: Text('Student')),
                              DropdownMenuItem(
                                  value: 'organizer',
                                  child: Text('Organizer')),
                              DropdownMenuItem(
                                  value: 'admin', child: Text('Admin')),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedRole = value);
                              }
                            },
                          );

                          final statusDropdown = DropdownButtonFormField<String>(
                            initialValue: switch (_activeOnly) {
                              true => 'active',
                              false => 'inactive',
                              null => 'all',
                            },
                            decoration: const InputDecoration(
                              labelText: 'Statut',
                              prefixIcon: Icon(Icons.toggle_on_outlined),
                            ),
                            items: const [
                              DropdownMenuItem(
                                  value: 'all', child: Text('Tous')),
                              DropdownMenuItem(
                                  value: 'active', child: Text('Actifs')),
                              DropdownMenuItem(
                                  value: 'inactive', child: Text('Inactifs')),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _activeOnly = switch (value) {
                                  'active' => true,
                                  'inactive' => false,
                                  _ => null,
                                };
                              });
                            },
                          );

                          return compact
                              ? Column(
                                  children: [
                                    roleDropdown,
                                    const SizedBox(height: AppSpacing.md),
                                    statusDropdown,
                                  ],
                                )
                              : Row(
                                  children: [
                                    Expanded(child: roleDropdown),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(child: statusDropdown),
                                  ],
                                );
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final compact = constraints.maxWidth < 560;
                          final filterChip = FilterChip(
                            selected: _pendingOnly,
                            label: const Text('Demandes organisateur'),
                            onSelected: (value) =>
                                setState(() => _pendingOnly = value),
                          );
                          final refreshButton = FilledButton.icon(
                            onPressed: _refresh,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Actualiser'),
                          );

                          if (compact) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                filterChip,
                                const SizedBox(height: AppSpacing.md),
                                SizedBox(
                                  width: double.infinity,
                                  child: refreshButton,
                                ),
                              ],
                            );
                          }

                          return Row(
                            children: [
                              filterChip,
                              const Spacer(),
                              refreshButton,
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  eyebrow: 'CONTROLE DES ACCES',
                  title: '${users.length} utilisateur(s) visibles',
                  subtitle:
                      'Ouvrez un profil pour changer le role, activer ou desactiver le compte, ou supprimer un utilisateur.',
                ),
                const SizedBox(height: AppSpacing.md),
                if (users.isEmpty)
                  const EmptyState(
                    icon: Icons.group_off_rounded,
                    title: 'Aucun utilisateur ne correspond aux filtres',
                    description:
                        'Essayez une recherche differente ou reinitialisez les filtres pour retrouver vos comptes campus.',
                  )
                else
                  ...users.map(
                    (user) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: UserManagementCard(
                        user: user,
                        onOpenDetails: () => _showDetails(user),
                        onApprove:
                            user.pendingApproval ? () => _approve(user) : null,
                        onToggleActive: () => _toggleActive(user),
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

class _HeaderBadge extends StatelessWidget {
  final String label;

  const _HeaderBadge({required this.label});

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

class _UserDetailSheet extends StatefulWidget {
  final UserModel user;
  final Future<void> Function() onRefresh;

  const _UserDetailSheet({
    required this.user,
    required this.onRefresh,
  });

  @override
  State<_UserDetailSheet> createState() => _UserDetailSheetState();
}

class _UserDetailSheetState extends State<_UserDetailSheet> {
  bool _busy = false;

  Future<void> _runAction(
      Future<void> Function() action, String successMessage) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(successMessage)));
      Navigator.of(context).pop();
      await widget.onRefresh();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.md),
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(28),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(user.fullName,
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(user.email, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.lg),
              AppSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SheetLine(label: 'Role actuel', value: user.role),
                    _SheetLine(
                        label: 'Role demande', value: user.requestedRole),
                    _SheetLine(label: 'Departement', value: user.department),
                    _SheetLine(
                        label: 'Authentification', value: user.authProvider),
                    _SheetLine(
                        label: 'Actif', value: user.isActive ? 'Oui' : 'Non'),
                    _SheetLine(
                        label: 'Verification',
                        value: user.isVerified ? 'Validee' : 'En attente'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  FilledButton.icon(
                    onPressed: _busy
                        ? null
                        : () => _runAction(
                              () async {
                                await ApiService.instance
                                    .updateAdminUser(user.id, {
                                  'role': user.role == 'student'
                                      ? 'organizer'
                                      : 'student',
                                  'pending_approval': false,
                                });
                              },
                              'Role mis a jour.',
                            ),
                    icon: const Icon(Icons.swap_horiz_rounded),
                    label: Text(user.role == 'student'
                        ? 'Promouvoir organizer'
                        : 'Revenir student'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _busy
                        ? null
                        : () => _runAction(
                              () async {
                                await ApiService.instance
                                    .updateAdminUser(user.id, {
                                  'is_active': !user.isActive,
                                });
                              },
                              user.isActive
                                  ? 'Compte desactive.'
                                  : 'Compte reactive.',
                            ),
                    icon: Icon(user.isActive
                        ? Icons.person_off_outlined
                        : Icons.person_add_alt_rounded),
                    label: Text(user.isActive ? 'Desactiver' : 'Reactiver'),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger),
                    onPressed: _busy
                        ? null
                        : () => _runAction(
                              () async {
                                await ApiService.instance
                                    .deleteAdminUser(user.id);
                              },
                              'Utilisateur supprime.',
                            ),
                    icon: const Icon(Icons.delete_outline_rounded),
                    label: const Text('Supprimer'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetLine extends StatelessWidget {
  final String label;
  final String value;

  const _SheetLine({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}
