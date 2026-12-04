import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../navigation/financial_tools_registry.dart';
import '../navigation/financial_tools_route.dart';

/// Combined search input and category filter chip bar for the Financial Tools Hub.
class FinancialToolsCategoryFilter extends StatelessWidget {
  final TextEditingController searchController;
  final FinancialToolFilterCategory selectedCategory;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<FinancialToolFilterCategory> onCategoryChanged;

  const FinancialToolsCategoryFilter({
    super.key,
    required this.searchController,
    required this.selectedCategory,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : AppColors.cardBackground;
    final subtleBg = isDark ? const Color(0xFF273449) : const Color(0xFFF8FAFC);
    final border = isDark ? const Color(0xFF334155) : AppColors.border;
    final textPrimary = isDark ? const Color(0xFFF1F5F9) : AppColors.darkText;
    final textSecondary = isDark
        ? const Color(0xFF94A3B8)
        : AppColors.secondaryText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search financial tools...',
              hintStyle: TextStyle(fontSize: 13, color: textSecondary),
              prefixIcon: Icon(
                LucideIcons.search,
                size: 16,
                color: textSecondary,
              ),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear Search',
                      onPressed: onClearSearch,
                      icon: const Icon(LucideIcons.x, size: 16),
                    )
                  : null,
              isDense: true,
              filled: true,
              fillColor: subtleBg,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 11,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: BorderSide(color: border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: BorderSide(color: border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: AppColors.primaryGreen,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: FinancialToolFilterCategory.values.map((cat) {
              final isSelected = selectedCategory == cat;
              final count = cat.matchingCategory == null
                  ? FinancialToolsRegistry.totalCount
                  : FinancialToolsRegistry.countByCategory(
                      cat.matchingCategory!,
                    );
              return InkWell(
                onTap: () => onCategoryChanged(cat),
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryGreen : subtleBg,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: isSelected ? AppColors.primaryGreen : border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          '${cat.label} ($count)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
