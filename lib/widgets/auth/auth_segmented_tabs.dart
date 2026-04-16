import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class AuthSegmentedTabs extends StatelessWidget {
  final TabController controller;

  const AuthSegmentedTabs({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5FA),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderSoft),
        boxShadow: const [
          BoxShadow(
            color: Color(0x041E2A3A),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(3),
      child: TabBar(
        controller: controller,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.surface, Color(0xFFFDFEFF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: AppColors.borderSoft),
          boxShadow: const [
            BoxShadow(
              color: Color(0x081E2A3A),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        labelPadding: const EdgeInsets.symmetric(horizontal: 12),
        labelColor: AppColors.primaryDark,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: 0.04,
            ),
        unselectedLabelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
        padding: EdgeInsets.zero,
        indicatorPadding: EdgeInsets.zero,
        tabs: const [
          Tab(height: 38, text: 'Connexion'),
          Tab(height: 38, text: 'Inscription'),
        ],
      ),
    );
  }
}
