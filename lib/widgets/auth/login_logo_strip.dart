import 'package:flutter/material.dart';

import '../../core/constants/institution_branding.dart';

class LoginLogoStrip extends StatelessWidget {
  const LoginLogoStrip({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.12),
            Colors.white.withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: SizedBox(
        height: 46,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: const [
            Expanded(
              flex: 5,
              child: _LogoItem(
                assetPath: InstitutionBranding.universityLogoAsset,
                semanticLabel: 'Logo Université de Carthage',
                brighten: true,
                visualHeight: 32,
              ),
            ),
            _LogoDivider(),
            Expanded(
              flex: 3,
              child: _LogoItem(
                assetPath: InstitutionBranding.isgLogoAsset,
                semanticLabel: 'Logo Institut Supérieur de Gestion de Bizerte',
                visualHeight: 30,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoDivider extends StatelessWidget {
  const _LogoDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 24,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: Colors.white.withValues(alpha: 0.14),
    );
  }
}

class _LogoItem extends StatelessWidget {
  final String assetPath;
  final String semanticLabel;
  final bool brighten;
  final double visualHeight;

  const _LogoItem({
    required this.assetPath,
    required this.semanticLabel,
    this.brighten = false,
    this.visualHeight = 32,
  });

  @override
  Widget build(BuildContext context) {
    Widget image = Image.asset(
      assetPath,
      fit: BoxFit.contain,
      height: visualHeight,
      filterQuality: FilterQuality.high,
      semanticLabel: semanticLabel,
      errorBuilder: (context, error, stackTrace) {
        return Icon(
          Icons.account_balance_outlined,
          color: Colors.white.withValues(alpha: 0.84),
          size: 22,
        );
      },
    );

    if (brighten) {
      image = ColorFiltered(
        colorFilter: const ColorFilter.mode(
          Color(0xFFF7FAFE),
          BlendMode.modulate,
        ),
        child: image,
      );
    }

    return Center(
      child: SizedBox(
        height: visualHeight + 2,
        child: image,
      ),
    );
  }
}
