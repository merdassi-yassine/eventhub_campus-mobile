import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_spacing.dart';
import 'access_notice.dart';

class LoginHelpInfo extends StatelessWidget {
  final bool compact;
  final String text;

  const LoginHelpInfo({
    super.key,
    this.compact = false,
    this.text = 'Accès réservé aux utilisateurs autorisés.',
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return AccessNotice(text: text);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceSoftBlue,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.borderSoft),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: AppColors.borderSoft),
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              size: 15,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                    height: 1.38,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
