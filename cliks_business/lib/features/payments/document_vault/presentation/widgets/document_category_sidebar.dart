import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../models/document_category.dart';
import 'vault_theme.dart';

/// Displays **Document Categories** on a desktop left rail or mobile/tablet bar.
class DocumentCategorySidebar extends StatelessWidget {
  final List<DocumentCategory> categories;
  final Map<String, int> categoryCounts;
  final Set<String> attentionCategoryIds;
  final int totalDocumentsCount;
  final String? selectedCategoryId;
  final bool isDesktopRail;
  final ValueChanged<String?> onSelectCategory;
  final Future<void> Function() onAddCategory;
  final Future<void> Function(DocumentCategory category) onRenameCategory;
  final Future<void> Function(DocumentCategory category) onDeleteCategory;

  const DocumentCategorySidebar({
    super.key,
    required this.categories,
    required this.categoryCounts,
    required this.attentionCategoryIds,
    required this.totalDocumentsCount,
    required this.selectedCategoryId,
    required this.isDesktopRail,
    required this.onSelectCategory,
    required this.onAddCategory,
    required this.onRenameCategory,
    required this.onDeleteCategory,
  });

  @override
  Widget build(BuildContext context) {
    if (!isDesktopRail) {
      return _buildCompactBar(context);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: VaultTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                LucideIcons.folders,
                size: 16,
                color: AppColors.primaryGreen,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Document Categories',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: VaultTheme.textPrimary(context),
                  ),
                ),
              ),
              IconButton(
                onPressed: onAddCategory,
                tooltip: 'Add Category',
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  LucideIcons.plusCircle,
                  size: 18,
                  color: AppColors.primaryGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _CategoryRailTile(
            icon: LucideIcons.layers,
            accent: AppColors.primaryGreen,
            name: 'All Documents',
            count: totalDocumentsCount,
            hasAttention: attentionCategoryIds.isNotEmpty,
            selected: selectedCategoryId == null,
            onTap: () => onSelectCategory(null),
          ),
          const SizedBox(height: 4),
          Divider(height: 16, color: VaultTheme.borderColor(context)),
          ...categories.map((cat) {
            final count = categoryCounts[cat.id] ?? 0;
            final hasAttention = attentionCategoryIds.contains(cat.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: _CategoryRailTile(
                icon: cat.icon,
                accent: cat.accentColor,
                name: cat.name,
                count: count,
                hasAttention: hasAttention,
                selected: selectedCategoryId == cat.id,
                onTap: () => onSelectCategory(cat.id),
                trailing: !cat.isDefault
                    ? PopupMenuButton<String>(
                        tooltip: 'Custom Category Options',
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          LucideIcons.moreVertical,
                          size: 14,
                          color: VaultTheme.textSecondary(context),
                        ),
                        onSelected: (action) {
                          if (action == 'rename') {
                            onRenameCategory(cat);
                          } else if (action == 'delete') {
                            onDeleteCategory(cat);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'rename',
                            child: Text('Rename Category'),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text(
                              'Delete Category',
                              style: TextStyle(color: Color(0xFFDC2626)),
                            ),
                          ),
                        ],
                      )
                    : null,
              ),
            );
          }),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onAddCategory,
              icon: const Icon(LucideIcons.plus, size: 15),
              label: const Text(
                'Add Category',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primaryGreen,
                side: BorderSide(
                  color: AppColors.primaryGreen.withValues(alpha: 0.35),
                ),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactBar(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: VaultTheme.cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                LucideIcons.folders,
                size: 16,
                color: AppColors.primaryGreen,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Document Categories',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: VaultTheme.textPrimary(context),
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onAddCategory,
                icon: const Icon(LucideIcons.plus, size: 14),
                label: const Text(
                  'Add Category',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _CompactCategoryChip(
                  icon: LucideIcons.layers,
                  label: 'All Documents',
                  count: totalDocumentsCount,
                  selected: selectedCategoryId == null,
                  hasAttention: attentionCategoryIds.isNotEmpty,
                  accent: AppColors.primaryGreen,
                  onTap: () => onSelectCategory(null),
                ),
                const SizedBox(width: 8),
                ...categories.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _CompactCategoryChip(
                      icon: cat.icon,
                      label: cat.name,
                      count: categoryCounts[cat.id] ?? 0,
                      selected: selectedCategoryId == cat.id,
                      hasAttention: attentionCategoryIds.contains(cat.id),
                      accent: cat.accentColor,
                      onTap: () => onSelectCategory(cat.id),
                      onLongPress: !cat.isDefault
                          ? () => onDeleteCategory(cat)
                          : null,
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryRailTile extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final String name;
  final int count;
  final bool hasAttention;
  final bool selected;
  final VoidCallback onTap;
  final Widget? trailing;

  const _CategoryRailTile({
    required this.icon,
    required this.accent,
    required this.name,
    required this.count,
    required this.hasAttention,
    required this.selected,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected
        ? AppColors.primaryGreen.withValues(alpha: 0.1)
        : Colors.transparent;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14.5, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? AppColors.primaryGreen
                        : VaultTheme.textPrimary(context),
                  ),
                ),
              ),
              if (hasAttention)
                Container(
                  width: 7,
                  height: 7,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: const BoxDecoration(
                    color: Color(0xFFD97706),
                    shape: BoxShape.circle,
                  ),
                ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primaryGreen
                      : VaultTheme.subtleBg(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected
                        ? AppColors.primaryGreen
                        : VaultTheme.borderColor(context),
                  ),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? Colors.white
                        : VaultTheme.textSecondary(context),
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 2),
                SizedBox(width: 24, height: 24, child: trailing!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactCategoryChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final bool selected;
  final bool hasAttention;
  final Color accent;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _CompactCategoryChip({
    required this.icon,
    required this.label,
    required this.count,
    required this.selected,
    required this.hasAttention,
    required this.accent,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryGreen
              : VaultTheme.subtleBg(context),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected
                ? AppColors.primaryGreen
                : VaultTheme.borderColor(context),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: selected ? Colors.white : accent),
            const SizedBox(width: 6),
            Text(
              '$label ($count)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected
                    ? Colors.white
                    : VaultTheme.textPrimary(context),
              ),
            ),
            if (hasAttention)
              Container(
                width: 6,
                height: 6,
                margin: const EdgeInsets.only(left: 5),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.amberAccent
                      : const Color(0xFFD97706),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
