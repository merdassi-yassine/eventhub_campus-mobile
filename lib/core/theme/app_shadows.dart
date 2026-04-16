import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppShadows {
  AppShadows._();

  static const List<BoxShadow> panel = [
    BoxShadow(
      color: AppColors.shadowStrong,
      blurRadius: 30,
      offset: Offset(0, 16),
    ),
  ];

  static const List<BoxShadow> card = [
    BoxShadow(
      color: AppColors.shadowSoft,
      blurRadius: 22,
      offset: Offset(0, 10),
    ),
  ];

  static const List<BoxShadow> inner = [
    BoxShadow(
      color: AppColors.shadowFaint,
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> focus = [
    BoxShadow(
      color: Color(0x1A0D3B78),
      blurRadius: 18,
      offset: Offset(0, 8),
    ),
  ];
}
