import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../models/document_filter.dart';
import 'vault_theme.dart';

/// Displays the 5 dynamically computed summary KPI cards at the top of the vault.
class DocumentSummaryCards extends StatelessWidget {
  final VaultSummaryMetrics metrics;
  final VoidCallback onTapTotal;
  final VoidCallback onTapExpiringSoon;
  final VoidCallback onTapExpired;
  final VoidCallback onTapRecentlyAdded;

  const DocumentSummaryCards({
    super.key,
    required this.metrics,
    required this.onTapTotal,
    required this.onTapExpiringSoon,
    required this.onTapExpired,
    required this.onTapRecentlyAdded,
  });

  @override
  Widget build(BuildContext context) {
    final cards = [
      _MetricCardData(
        title: 'Total Documents',
        value: '${metrics.totalDocuments}',
        caption: 'Documents in your vault',
        icon: LucideIcons.folderArchive,
        accent: AppColors.primaryGreen,
        onTap: onTapTotal,
      ),
      _MetricCardData(
        title: 'Categories',
        value: '${metrics.activeCategories}',
        caption: 'Organized document categories',
        icon: LucideIcons.layoutGrid,
        accent: const Color(0xFF0D5BD7),
        onTap: onTapTotal,
      ),
      _MetricCardData(
        title: 'Expiring Soon',
        value: '${metrics.expiringSoonCount}',
        caption: 'Documents requiring attention',
        icon: LucideIcons.clock,
        accent: const Color(0xFFD97706),
        onTap: onTapExpiringSoon,
      ),
      _MetricCardData(
        title: 'Expired Documents',
        value: '${metrics.expiredCount}',
        caption: 'Documents past their expiry date',
        icon: LucideIcons.alertTriangle,
        accent: const Color(0xFFDC2626),
        onTap: onTapExpired,
      ),
      _MetricCardData(
        title: 'Recently Added',
        value: '${metrics.recentlyAddedCount}',
        caption: 'Recently added documents',
        icon: LucideIcons.calendarPlus,
        accent: const Color(0xFF7B61FF),
        onTap: onTapRecentlyAdded,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final int cols;
        if (w >= 1060) {
          cols = 5;
        } else if (w >= 620) {
          cols = 3;
        } else if (w >= 380) {
          cols = 2;
        } else {
          cols = 1;
        }

        const spacing = 12.0;
        final itemWidth = (w - spacing * (cols - 1)) / cols;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: cards
              .map(
                (card) => SizedBox(
                  width: itemWidth,
                  child: _SummaryCardTile(data: card),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _MetricCardData {
  final String title;
  final String value;
  final String caption;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  const _MetricCardData({
    required this.title,
    required this.value,
    required this.caption,
    required this.icon,
    required this.accent,
    required this.onTap,
  });
}

class _SummaryCardTile extends StatelessWidget {
  final _MetricCardData data;

  const _SummaryCardTile({required this.data});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: data.onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: VaultTheme.cardDecoration(context, radius: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: data.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(data.icon, size: 15, color: data.accent),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    data.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: VaultTheme.textSecondary(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              data.value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: VaultTheme.textPrimary(context),
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              data.caption,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: VaultTheme.textSecondary(context),
                height: 1.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
