import 'package:flutter/material.dart';

import '../../core/constants/institution_branding.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_shadows.dart';
import '../../core/theme/app_spacing.dart';
import 'hero_feature_row.dart';
import 'institutional_footer.dart';
import 'login_logo_strip.dart';
import 'login_trust_points.dart';

class BrandingPanel extends StatelessWidget {
  final bool stacked;

  const BrandingPanel({
    super.key,
    required this.stacked,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final panelPadding = EdgeInsets.fromLTRB(
      stacked ? AppSpacing.lg : 18,
      stacked ? AppSpacing.lg : 16,
      stacked ? AppSpacing.lg : 18,
      stacked ? AppSpacing.lg : 12,
    );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: AppShadows.panel,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Stack(
          children: [
            Positioned(
              top: 20,
              left: 20,
              child: Container(
                width: 56,
                height: 3,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  gradient: const LinearGradient(
                    colors: [AppColors.officialRed, Color(0xD8FFFFFF)],
                  ),
                ),
              ),
            ),
            Positioned(
              top: -80,
              right: -40,
              child: Container(
                width: 240,
                height: 240,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [AppColors.heroHighlight, Colors.transparent],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -60,
              left: -40,
              child: Container(
                width: 180,
                height: 180,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [AppColors.heroHighlight, Colors.transparent],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.heroLine),
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                ),
              ),
            ),
            Padding(
              padding: panelPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InstitutionBlock(textTheme: textTheme),
                  const SizedBox(height: 8),
                  const LoginLogoStrip(),
                  const SizedBox(height: 8),
                  _IdentityBlock(textTheme: textTheme, stacked: stacked),
                  const SizedBox(height: 6),
                  if (stacked) ...[
                    const _SectionShell(
                      title: 'Services couverts',
                      child: HeroFeatureRow(),
                    ),
                    const SizedBox(height: 6),
                    const _SectionShell(
                      title: 'Accès et validation',
                      child: LoginTrustPoints(),
                    ),
                    const SizedBox(height: 6),
                    const _FooterBlock(),
                  ] else ...[
                    const _SectionShell(
                      title: 'Services couverts',
                      child: HeroFeatureRow(),
                    ),
                    const SizedBox(height: 6),
                    const _SectionShell(
                      title: 'Accès et validation',
                      child: LoginTrustPoints(),
                    ),
                    const SizedBox(height: 6),
                    const _FooterBlock(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InstitutionBlock extends StatelessWidget {
  final TextTheme textTheme;

  const _InstitutionBlock({required this.textTheme});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          InstitutionBranding.republic,
          style: textTheme.bodySmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.62),
            fontWeight: FontWeight.w700,
            letterSpacing: 0.24,
          ),
        ),
        const SizedBox(height: 4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            InstitutionBranding.ministry,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.78),
              fontWeight: FontWeight.w700,
              height: 1.14,
            ),
          ),
        ),
      ],
    );
  }
}

class _IdentityBlock extends StatelessWidget {
  final TextTheme textTheme;
  final bool stacked;

  const _IdentityBlock({
    required this.textTheme,
    required this.stacked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        stacked ? 12 : 12,
        stacked ? 12 : 11,
        stacked ? 12 : 12,
        stacked ? 12 : 11,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.08),
            Colors.white.withValues(alpha: 0.03),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            InstitutionBranding.university,
            style: textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.68),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.18,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            InstitutionBranding.institute,
            style: textTheme.titleLarge?.copyWith(
              color: Colors.white.withValues(alpha: 0.96),
              fontWeight: FontWeight.w800,
              height: 1.12,
              fontSize: stacked ? 18.0 : 16.6,
              letterSpacing: -0.04,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            InstitutionBranding.platformTitle,
            style: textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              height: 1.14,
              fontSize: stacked ? 16.6 : 15.0,
              letterSpacing: -0.05,
            ),
          ),
          const SizedBox(height: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Text(
              InstitutionBranding.platformSubtitle,
              style: textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.82),
                height: 1.26,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionShell extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionShell({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.045),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.075)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.64),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.16,
                  fontSize: 10.4,
                ),
          ),
          const SizedBox(height: 4),
          child,
        ],
      ),
    );
  }
}

class _FooterBlock extends StatelessWidget {
  const _FooterBlock();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 6),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
        ),
      ),
      child: const InstitutionalFooter(
        primaryColor: Color(0xCCFFFFFF),
        secondaryColor: Color(0x96FFFFFF),
      ),
    );
  }
}
