import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';

/// Helpful empty state displayed when dashboard search or category filter has zero matches.
class WorkspaceEmptyState extends StatelessWidget {
  final String searchQuery;
  final VoidCallback onClearFilters;

  const WorkspaceEmptyState({
    super.key,
    required this.searchQuery,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : AppColors.cardBackground;
    final border = isDark ? const Color(0xFF334155) : AppColors.border;
    final textPrimary = isDark ? const Color(0xFFF1F5F9) : AppColors.darkText;
    final textSecondary = isDark
        ? const Color(0xFF94A3B8)
        : AppColors.secondaryText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          Icon(LucideIcons.searchX, size: 36, color: textSecondary),
          const SizedBox(height: 12),
          Text(
            'No matching financial tools found',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            searchQuery.trim().isNotEmpty
                ? 'No tools match "${searchQuery.trim()}" under the active filter. Try another keyword or clear filters.'
                : 'No tools match the selected category filter.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: textSecondary),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onClearFilters,
            icon: const Icon(LucideIcons.rotateCcw, size: 15),
            label: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }
}
