import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';

/// Displays `Payments > Financial Tools > [Selected Tool]` breadcrumb navigation.
class FinancialToolBreadcrumb extends StatelessWidget {
  final String toolTitle;
  final VoidCallback onTapFinancialTools;

  const FinancialToolBreadcrumb({
    super.key,
    required this.toolTitle,
    required this.onTapFinancialTools,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary = isDark
        ? const Color(0xFF94A3B8)
        : AppColors.secondaryText;
    final primary = isDark ? const Color(0xFFF1F5F9) : AppColors.darkText;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 4,
      children: [
        Text(
          'Payments',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: secondary,
          ),
        ),
        Icon(LucideIcons.chevronRight, size: 13, color: secondary),
        InkWell(
          onTap: onTapFinancialTools,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text(
              'Financial Tools',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryGreen,
              ),
            ),
          ),
        ),
        Icon(LucideIcons.chevronRight, size: 13, color: secondary),
        Text(
          toolTitle,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: primary,
          ),
        ),
      ],
    );
  }
}
