import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class AppTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final int maxLines;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;
  final VoidCallback? onTap;
  final bool readOnly;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final bool dense;

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.maxLines = 1,
    this.obscureText = false,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.onTap,
    this.readOnly = false,
    this.textInputAction,
    this.onChanged,
    this.dense = false,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()..addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFocused = _focusNode.hasFocus;
    final labelStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.textSecondary.withValues(alpha: 0.82),
          fontWeight: FontWeight.w700,
          letterSpacing: 0.04,
        );
    final focusedLabelStyle = labelStyle?.copyWith(
      color: AppColors.primary,
      fontWeight: FontWeight.w800,
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: isFocused
            ? const [
                BoxShadow(
                  color: Color(0x120D3B78),
                  blurRadius: 14,
                  offset: Offset(0, 5),
                ),
              ]
            : const [
                BoxShadow(
                  color: Color(0x041E2A3A),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
      ),
      child: TextFormField(
        controller: widget.controller,
        focusNode: _focusNode,
        maxLines: widget.maxLines,
        obscureText: widget.obscureText,
        keyboardType: widget.keyboardType,
        validator: widget.validator,
        readOnly: widget.readOnly,
        onTap: widget.onTap,
        onChanged: widget.onChanged,
        textInputAction: widget.textInputAction,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: widget.dense ? 14.4 : null,
              height: 1.16,
            ),
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          labelStyle: widget.dense ? labelStyle : null,
          floatingLabelStyle: widget.dense ? focusedLabelStyle : null,
          hintStyle: widget.dense
              ? Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                    fontSize: 13.8,
                  )
              : null,
          prefixIcon: _buildDecoratedIcon(widget.prefixIcon),
          suffixIcon: _buildDecoratedIcon(widget.suffixIcon),
          filled: true,
          fillColor: isFocused
              ? AppColors.surface
              : const Color(0xFFFBFCFE),
          isDense: widget.dense,
          contentPadding: widget.dense
              ? const EdgeInsets.symmetric(horizontal: 14, vertical: 12)
              : null,
          prefixIconConstraints: widget.dense
              ? const BoxConstraints(minWidth: 34, minHeight: 34)
              : null,
          suffixIconConstraints: widget.dense
              ? const BoxConstraints(minWidth: 34, minHeight: 34)
              : null,
          enabledBorder: widget.dense
              ? OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppColors.borderSoft, width: 1.0),
                )
              : null,
          focusedBorder: widget.dense
              ? OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppColors.primary, width: 1.2),
                )
              : null,
          errorBorder: widget.dense
              ? OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppColors.danger, width: 1.1),
                )
              : null,
          focusedErrorBorder: widget.dense
              ? OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: AppColors.danger, width: 1.2),
                )
              : null,
        ),
      ),
    );
  }

  Widget? _buildDecoratedIcon(Widget? icon) {
    if (icon == null || !widget.dense) {
      return icon;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: IconTheme.merge(
        data: const IconThemeData(
          size: 15,
          color: AppColors.textSecondary,
        ),
        child: icon,
      ),
    );
  }
}
