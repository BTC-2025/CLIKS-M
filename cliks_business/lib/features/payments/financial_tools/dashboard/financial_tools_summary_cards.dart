import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../navigation/financial_tools_registry.dart';
import '../navigation/financial_tools_route.dart';

/// Displays the 4 directory overview cards derived dynamically from [FinancialToolsRegistry].
class FinancialToolsSummaryCards extends StatelessWidget {
  final ValueChanged<FinancialToolFilterCategory> onSelectCategory;

  const FinancialToolsSummaryCards({super.key, required this.onSelectCategory});

  @override
  Widget build(BuildContext context) {
    final total = FinancialToolsRegistry.totalCount;
    final calcCount = FinancialToolsRegistry.countByCategory(
      FinancialToolCategory.calculator,
    );
    final simCount = FinancialToolsRegistry.countByCategory(
      FinancialToolCategory.simulator,
    );
    final docCount = FinancialToolsRegistry.countByCategory(
      FinancialToolCategory.documentManagement,
    );

    final cards = [
      _OverviewMetric(
        title: 'Total Tools',
        headline: '$total ${total == 1 ? 'Tool' : 'Tools'}',
        caption: 'Available financial tools',
        icon: LucideIcons.layoutGrid,
        accent: AppColors.primaryGreen,
        targetFilter: FinancialToolFilterCategory.all,
      ),
      _OverviewMetric(
        title: 'Calculators',
        headline: '$calcCount ${calcCount == 1 ? 'Calculator' : 'Calculators'}',
        caption: 'Tools for financial calculations',
        icon: LucideIcons.percent,
        accent: const Color(0xFF0D5BD7),
        targetFilter: FinancialToolFilterCategory.calculator,
      ),
      _OverviewMetric(
        title: 'Simulators',
        headline: '$simCount ${simCount == 1 ? 'Simulator' : 'Simulators'}',
        caption: 'Explore financial scenarios',
        icon: LucideIcons.calculator,
        accent: const Color(0xFF7B61FF),
        targetFilter: FinancialToolFilterCategory.simulator,
      ),
      _OverviewMetric(
        title: 'Document Management',
        headline: '$docCount Document Vault',
        caption: 'Organize financial documents',
        icon: LucideIcons.folderLock,
        accent: const Color(0xFFD97706),
        targetFilter: FinancialToolFilterCategory.documentManagement,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final int cols;
        if (w >= 980) {
          cols = 4;
        } else if (w >= 540) {
          cols = 2;
        } else {
          cols = 1;
        }

        const spacing = 12.0;
        final cardWidth = (w - spacing * (cols - 1)) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards
              .map(
                (card) => SizedBox(
                  width: cardWidth,
                  child: _OverviewCardTile(
                    metric: card,
                    onTap: () => onSelectCategory(card.targetFilter),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _OverviewMetric {
  final String title;
  final String headline;
  final String caption;
  final IconData icon;
  final Color accent;
  final FinancialToolFilterCategory targetFilter;

  const _OverviewMetric({
    required this.title,
    required this.headline,
    required this.caption,
    required this.icon,
    required this.accent,
    required this.targetFilter,
  });
}

class _OverviewCardTile extends StatelessWidget {
  final _OverviewMetric metric;
  final VoidCallback onTap;

  const _OverviewCardTile({required this.metric, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : AppColors.cardBackground;
    final border = isDark ? const Color(0xFF334155) : AppColors.border;
    final textPrimary = isDark ? const Color(0xFFF1F5F9) : AppColors.darkText;
    final textSecondary = isDark
        ? const Color(0xFF94A3B8)
        : AppColors.secondaryText;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: metric.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(metric.icon, size: 15, color: metric.accent),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    metric.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              metric.headline,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              metric.caption,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.5, color: textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
