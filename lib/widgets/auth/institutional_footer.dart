import 'package:flutter/material.dart';

import '../../core/constants/institution_branding.dart';
import '../../core/theme/app_colors.dart';

class InstitutionalFooter extends StatelessWidget {
  final TextAlign textAlign;
  final Color? primaryColor;
  final Color? secondaryColor;

  const InstitutionalFooter({
    super.key,
    this.textAlign = TextAlign.left,
    this.primaryColor,
    this.secondaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: textAlign == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          InstitutionBranding.footerPrimary,
          textAlign: textAlign,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: primaryColor ?? AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.18,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          InstitutionBranding.footerSecondary,
          textAlign: textAlign,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: secondaryColor ?? AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
        ),
        if (InstitutionBranding.footerTertiary.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            InstitutionBranding.footerTertiary,
            textAlign: textAlign,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: secondaryColor ?? AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ],
    );
  }
}
