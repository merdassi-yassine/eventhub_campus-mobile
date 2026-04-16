import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

class AppPage extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const AppPage({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.pageMaxWidth),
          child: Padding(
            padding: padding ??
                const EdgeInsets.fromLTRB(
                    AppSpacing.md, AppSpacing.lg, AppSpacing.md, AppSpacing.md),
            child: child,
          ),
        ),
      ),
    );
  }
}
