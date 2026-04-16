import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class DividerWithLabel extends StatelessWidget {
  final String label;

  const DividerWithLabel({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: AppColors.borderSoft,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textMuted.withValues(alpha: 0.82),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.16,
                ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: AppColors.borderSoft,
          ),
        ),
      ],
    );
  }
}
