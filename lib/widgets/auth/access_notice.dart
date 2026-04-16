import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class AccessNotice extends StatelessWidget {
  final String text;

  const AccessNotice({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFBFD),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFE5EBF3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 3,
            height: 22,
            margin: const EdgeInsets.only(top: 1, right: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.info_outline_rounded,
              size: 11,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary.withValues(alpha: 0.88),
                    fontWeight: FontWeight.w600,
                    fontSize: 10.4,
                    height: 1.18,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
