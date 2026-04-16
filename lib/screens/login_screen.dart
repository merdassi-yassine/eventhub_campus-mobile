import 'package:flutter/material.dart';

import '../core/session_manager.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_radius.dart';
import '../core/theme/app_spacing.dart';
import '../models/auth_session.dart';
import '../services/api_service.dart';
import '../services/google_auth_service.dart';
import '../widgets/auth/access_notice.dart';
import '../widgets/auth/auth_card_header.dart';
import '../widgets/auth/auth_segmented_tabs.dart';
import '../widgets/auth/branding_panel.dart';
import '../widgets/auth/demo_access_section.dart';
import '../widgets/auth/divider_with_label.dart';
import '../widgets/auth/primary_auth_button.dart';
import '../widgets/common/app_surface_card.dart';
import '../widgets/common/app_text_field.dart';
import '../widgets/common/google_auth_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  static const _fallbackDomains = [
    'student.univ.edu',
    'etu.univ.edu',
    'univ.edu',
    'isgb.ucar.tn'
  ];
  static const _roleOptions = <({String value, String label})>[
    (value: 'student', label: 'Étudiant'),
    (value: 'organizer', label: 'Organisateur'),
  ];

  final _loginFormKey = GlobalKey<FormState>();
  final _signupFormKey = GlobalKey<FormState>();
  final _loginEmailController =
      TextEditingController(text: 'amina@student.univ.edu');
  final _loginPasswordController = TextEditingController(text: 'student123');
  final _signupFullNameController = TextEditingController();
  final _signupEmailController = TextEditingController();
  final _signupPasswordController = TextEditingController();
  final _signupDepartmentController = TextEditingController(text: 'General');

  late final TabController _authTabController;
  bool _submitting = false;
  String? _error;
  List<String> _allowedDomains = _fallbackDomains;
  String _requestedRole = 'student';

  @override
  void initState() {
    super.initState();
    _authTabController = TabController(length: 2, vsync: this)
      ..addListener(_handleTabChanged);
    _loadSignupHint();
  }

  void _handleTabChanged() {
    if (!_authTabController.indexIsChanging && mounted) {
      setState(() => _error = null);
    }
  }

  @override
  void dispose() {
    _authTabController
      ..removeListener(_handleTabChanged)
      ..dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _signupFullNameController.dispose();
    _signupEmailController.dispose();
    _signupPasswordController.dispose();
    _signupDepartmentController.dispose();
    super.dispose();
  }

  Future<void> _loadSignupHint() async {
    try {
      final hint = await ApiService.instance.fetchSignupHint();
      final domains =
          (hint['allowed_domains'] as List<dynamic>? ?? _fallbackDomains)
              .cast<String>();
      if (mounted) {
        setState(() => _allowedDomains = domains);
      }
    } catch (_) {}
  }

  Future<void> _submitLogin() async {
    if (_loginFormKey.currentState?.validate() != true) {
      return;
    }

    await _performAuth(() {
      return ApiService.instance.login(
        _loginEmailController.text.trim(),
        _loginPasswordController.text.trim(),
      );
    });
  }

  Future<void> _submitSignup() async {
    if (_signupFormKey.currentState?.validate() != true) {
      return;
    }

    await _performAuth(() {
      return ApiService.instance.signup(
        fullName: _signupFullNameController.text.trim(),
        email: _signupEmailController.text.trim(),
        password: _signupPasswordController.text.trim(),
        department: _signupDepartmentController.text.trim(),
        requestedRole: _requestedRole,
      );
    });
  }

  Future<void> _signInWithGoogle() async {
    try {
      setState(() {
        _submitting = true;
        _error = null;
      });

      final idToken = await GoogleAuthService.instance.signInAndGetIdToken();

      final session = await ApiService.instance.loginWithGoogle(
        idToken: idToken,
        department: 'General',
        requestedRole: 'student',
      );
      await SessionManager.instance.login(session);
    } catch (error) {
      if (!mounted) {
        return;
      }
      await GoogleAuthService.instance.signOutSilently();
      setState(() => _error = _humanizeError(error));
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _performAuth(Future<AuthSessionModel> Function() action) async {
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final session = await action();
      await SessionManager.instance.login(session);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _error = _humanizeError(error));
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  void _applyDemo(String email, String password) {
    _loginEmailController.text = email;
    _loginPasswordController.text = password;
    setState(() => _error = null);
  }

  String? _validateInstitutionalEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email requis';
    }
    if (!value.contains('@')) {
      return 'Email invalide';
    }
    final domain = value.trim().toLowerCase().split('@').last;
    if (!_allowedDomains.contains(domain)) {
      return 'Email institutionnel requis (${_allowedDomains.join(', ')})';
    }
    return null;
  }

  String _humanizeError(Object error) {
    final raw = error.toString().replaceFirst('Exception: ', '').trim();
    final normalized = raw.toLowerCase();

    if (normalized.contains('null check operator used on a null value')) {
      return 'Une erreur est survenue. Verifiez vos informations puis reessayez.';
    }
    if (normalized.contains('invalid credentials')) {
      return 'Verifiez vos informations de connexion.';
    }
    if (normalized.contains('institutional email required')) {
      return 'Utilisez une adresse institutionnelle autorisee pour continuer.';
    }
    if (normalized.contains('email already registered')) {
      return 'Cette adresse email est deja utilisee. Connectez-vous ou essayez une autre adresse.';
    }
    if (normalized.contains('google sign-in')) {
      return 'Connexion Google indisponible pour le moment. Verifiez la configuration et reessayez.';
    }
    if (normalized
        .contains('configuration firebase web invalide ou incomplete')) {
      return 'Impossible d initialiser Firebase Web. Verifiez votre configuration Firebase.';
    }
    if (normalized.contains('connexion google annulee')) {
      return 'Connexion Google annulee.';
    }
    if (normalized.contains('autorisez la fenetre google')) {
      return 'Autorisez la fenetre Google dans votre navigateur puis reessayez.';
    }
    if (normalized.contains('jeton google')) {
      return 'La connexion Google a echoue. Reessayez dans un instant.';
    }
    if (normalized.contains('deactivated')) {
      return 'Ce compte est actuellement desactive. Contactez un administrateur.';
    }
    if (normalized.isEmpty) {
      return 'Une erreur est survenue. Verifiez vos informations.';
    }
    return raw.length > 140
        ? 'Une erreur est survenue. Verifiez vos informations.'
        : raw;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF6F9FD), Color(0xFFEFF4FA), Color(0xFFE7EEF8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: [0.0, 0.48, 1.0],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -120,
              right: -40,
              child: IgnorePointer(
                child: Container(
                  width: 360,
                  height: 360,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.12),
                        AppColors.primary.withValues(alpha: 0.04),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -140,
              left: -40,
              child: IgnorePointer(
                child: Container(
                  width: 320,
                  height: 320,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.officialRed.withValues(alpha: 0.08),
                        AppColors.officialRed.withValues(alpha: 0.03),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (context, viewport) {
                  final stacked = viewport.maxWidth < 980;
                  final content = SizedBox(
                    height: stacked ? null : viewport.maxHeight,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1240),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: stacked ? AppSpacing.lg : 24,
                          vertical: stacked ? AppSpacing.lg : 4,
                        ),
                        child: Flex(
                          direction: stacked ? Axis.vertical : Axis.horizontal,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Flexible(
                              flex: stacked ? 0 : 12,
                              child: BrandingPanel(stacked: stacked),
                            ),
                            SizedBox(
                              width: stacked ? 0 : 18,
                              height: stacked ? AppSpacing.lg : 0,
                            ),
                            Flexible(
                              flex: stacked ? 0 : 11,
                              child: Center(
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 560),
                                  child: AppSurfaceCard(
                                    padding: EdgeInsets.fromLTRB(
                                      stacked ? AppSpacing.lg : 18,
                                      stacked ? AppSpacing.lg : 16,
                                      stacked ? AppSpacing.lg : 18,
                                      stacked ? AppSpacing.lg : 12,
                                    ),
                                    backgroundColor: const Color(0xFFFFFEFF),
                                    borderColor: const Color(0xFFE4EAF2),
                                    boxShadow: const [
                                      BoxShadow(
                                        color: Color(0x0A1E2A3A),
                                        blurRadius: 22,
                                        offset: Offset(0, 10),
                                      ),
                                    ],
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const AuthCardHeader(
                                          eyebrow: 'Accès institutionnel',
                                          title: 'Accéder à la plateforme',
                                          subtitle:
                                              'Connectez-vous avec votre adresse institutionnelle pour retrouver vos événements, inscriptions et validations.',
                                        ),
                                        const SizedBox(height: 10),
                                        _AuthSectionShell(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              AuthSegmentedTabs(
                                                controller: _authTabController,
                                              ),
                                              const SizedBox(height: 8),
                                              AnimatedSize(
                                                duration: const Duration(
                                                  milliseconds: 180,
                                                ),
                                                curve: Curves.easeOutCubic,
                                                child:
                                                    _authTabController.index == 0
                                                        ? _buildLoginTab()
                                                        : _buildSignupTab(),
                                              ),
                                              if (_error != null) ...[
                                                const SizedBox(height: 6),
                                                _FormErrorBanner(
                                                  message: _error!,
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        _AuthSectionShell(
                                          compact: true,
                                          child: Column(
                                            children: [
                                              const DividerWithLabel(
                                                label: 'ou',
                                              ),
                                              const SizedBox(height: 4),
                                              GoogleAuthButton(
                                                label: _submitting
                                                    ? 'Connexion Google institutionnelle...'
                                                    : 'Continuer avec Google institutionnel',
                                                loading: _submitting,
                                                onPressed: _submitting
                                                    ? null
                                                    : _signInWithGoogle,
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        _AuthBottomShell(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                            const AccessNotice(
                                              text:
                                                  'Accès réservé aux utilisateurs autorisés. Les demandes organisateur sont validées par l’administration.',
                                            ),
                                            const SizedBox(height: 6),
                                            _buildDemoAccess(),
                                          ],
                                        ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );

                  if (stacked) {
                    return Center(
                      child: SingleChildScrollView(
                        child: content,
                      ),
                    );
                  }

                  return Center(
                    child: Align(
                      alignment: Alignment.center,
                      child: content,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginTab() {
    return Form(
      key: _loginFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppTextField(
            controller: _loginEmailController,
            label: 'Email institutionnel',
            hint: 'prenom.nom@univ.edu',
            prefixIcon: const Icon(Icons.alternate_email_rounded),
            dense: true,
            validator: _validateInstitutionalEmail,
          ),
          const SizedBox(height: 4),
          AppTextField(
            controller: _loginPasswordController,
            label: 'Mot de passe',
            obscureText: true,
            prefixIcon: const Icon(Icons.lock_outline_rounded),
            dense: true,
            textInputAction: TextInputAction.done,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Mot de passe requis';
              }
              return null;
            },
          ),
          const SizedBox(height: 4),
          PrimaryAuthButton(
            label: _submitting ? 'Connexion en cours...' : 'Se connecter',
            onPressed: _submitting ? null : _submitLogin,
            loading: _submitting,
            icon: Icons.login_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildSignupTab() {
    return Form(
      key: _signupFormKey,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 520;

          if (wide) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _signupFullNameController,
                        label: 'Nom complet',
                        hint: 'Prénom Nom',
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                        dense: true,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nom requis';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppTextField(
                        controller: _signupDepartmentController,
                        label: 'Département',
                        hint: 'Gestion',
                        prefixIcon: const Icon(Icons.account_tree_outlined),
                        dense: true,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Département requis';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _signupEmailController,
                        label: 'Email institutionnel',
                        hint: 'prenom.nom@univ.edu',
                        prefixIcon: const Icon(Icons.alternate_email_rounded),
                        dense: true,
                        textInputAction: TextInputAction.next,
                        validator: _validateInstitutionalEmail,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _buildRoleField()),
                  ],
                ),
                const SizedBox(height: 4),
                AppTextField(
                  controller: _signupPasswordController,
                  label: 'Mot de passe',
                  obscureText: true,
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  dense: true,
                  textInputAction: TextInputAction.done,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Mot de passe requis';
                    }
                    if (value.trim().length < 6) {
                      return '6 caracteres minimum';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 4),
                PrimaryAuthButton(
                  label: _submitting
                      ? 'Création du compte...'
                      : 'Créer mon compte',
                  onPressed: _submitting ? null : _submitSignup,
                  loading: _submitting,
                  icon: Icons.person_add_alt_1_rounded,
                ),
              ],
            );
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: _signupFullNameController,
                label: 'Nom complet',
                hint: 'Prénom Nom',
                prefixIcon: const Icon(Icons.person_outline_rounded),
                dense: true,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nom requis';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 4),
              AppTextField(
                controller: _signupDepartmentController,
                label: 'Département',
                hint: 'Gestion',
                prefixIcon: const Icon(Icons.account_tree_outlined),
                dense: true,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Département requis';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 4),
              AppTextField(
                controller: _signupEmailController,
                label: 'Email institutionnel',
                hint: 'prenom.nom@univ.edu',
                prefixIcon: const Icon(Icons.alternate_email_rounded),
                dense: true,
                textInputAction: TextInputAction.next,
                validator: _validateInstitutionalEmail,
              ),
              const SizedBox(height: 4),
              _buildRoleField(),
              const SizedBox(height: 4),
              AppTextField(
                controller: _signupPasswordController,
                label: 'Mot de passe',
                obscureText: true,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                dense: true,
                textInputAction: TextInputAction.done,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Mot de passe requis';
                  }
                  if (value.trim().length < 6) {
                    return '6 caracteres minimum';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 4),
              PrimaryAuthButton(
                label:
                    _submitting ? 'Création du compte...' : 'Créer mon compte',
                onPressed: _submitting ? null : _submitSignup,
                loading: _submitting,
                icon: Icons.person_add_alt_1_rounded,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRoleField() {
    return DropdownButtonFormField<String>(
      initialValue: _requestedRole,
      isDense: true,
      decoration: const InputDecoration(
        labelText: 'Rôle demandé',
        prefixIcon: Icon(Icons.badge_outlined),
      ),
      items: _roleOptions
          .map(
            (role) => DropdownMenuItem<String>(
              value: role.value,
              child: Text(role.label),
            ),
          )
          .toList(),
      onChanged: _submitting
          ? null
          : (value) {
              if (value == null) {
                return;
              }
              setState(() => _requestedRole = value);
            },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Role requis';
        }
        return null;
      },
    );
  }

  Widget _buildDemoAccess() {
    return DemoAccessSection(
      actions: [
        _DemoAccountButton(
          label: 'Étudiant',
          icon: Icons.school_rounded,
          onPressed: () => _applyDemo('amina@student.univ.edu', 'student123'),
        ),
        _DemoAccountButton(
          label: 'Organisateur',
          icon: Icons.event_available_rounded,
          onPressed: () =>
              _applyDemo('karim.organizer@univ.edu', 'organizer123'),
        ),
        _DemoAccountButton(
          label: 'Admin',
          icon: Icons.admin_panel_settings_rounded,
          onPressed: () => _applyDemo('admin@univ.edu', 'admin123'),
        ),
      ],
    );
  }
}

class _AuthSectionShell extends StatelessWidget {
  final Widget child;
  final bool compact;

  const _AuthSectionShell({
    required this.child,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        compact ? 8 : 8,
        compact ? 6 : 8,
        compact ? 8 : 8,
        compact ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: compact ? const Color(0xFFF8FAFD) : const Color(0xFFF6F8FB),
        borderRadius: BorderRadius.circular(compact ? 14 : 18),
        border: Border.all(color: const Color(0xFFDCE4EE)),
      ),
      child: child,
    );
  }
}

class _AuthBottomShell extends StatelessWidget {
  final Widget child;

  const _AuthBottomShell({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFBFCFE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3E9F2)),
      ),
      child: child,
    );
  }
}

class _FormErrorBanner extends StatelessWidget {
  final String message;

  const _FormErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.error_outline_rounded,
              color: AppColors.danger,
              size: 18,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoAccountButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData icon;

  const _DemoAccountButton({
    required this.label,
    required this.onPressed,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 30),
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 4,
        ),
        side: BorderSide(
          color: _roleColor(label).withValues(alpha: 0.22),
        ),
        backgroundColor: _roleColor(label).withValues(alpha: 0.07),
        foregroundColor: _roleColor(label),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        textStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.04,
            ),
      ),
      icon: Icon(icon, size: 13),
      label: Text(label),
    );
  }

  Color _roleColor(String value) {
    switch (value.toLowerCase()) {
      case 'admin':
        return AppColors.warning;
      case 'organisateur':
        return AppColors.info;
      default:
        return AppColors.success;
    }
  }
}
