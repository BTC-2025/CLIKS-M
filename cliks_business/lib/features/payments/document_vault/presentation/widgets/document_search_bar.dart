import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../models/document_file_reference.dart';
import 'vault_theme.dart';

/// Search bar + Grid/List view switcher for the document collection.
class DocumentSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final VaultViewMode viewMode;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final ValueChanged<VaultViewMode> onViewModeChanged;

  const DocumentSearchBar({
    super.key,
    required this.controller,
    required this.viewMode,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.onViewModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;
        final field = TextField(
          controller: controller,
          onChanged: onSearchChanged,
          decoration: InputDecoration(
            hintText: 'Search documents, institutions, categories or tags...',
            hintStyle: TextStyle(
              fontSize: 12.5,
              color: VaultTheme.textSecondary(context),
            ),
            prefixIcon: Icon(
              LucideIcons.search,
              size: 16,
              color: VaultTheme.textSecondary(context),
            ),
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
                    tooltip: 'Clear Search',
                    onPressed: onClearSearch,
                    icon: const Icon(LucideIcons.x, size: 16),
                  )
                : null,
            isDense: true,
            filled: true,
            fillColor: VaultTheme.subtleBg(context),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 11,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: BorderSide(color: VaultTheme.borderColor(context)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: BorderSide(color: VaultTheme.borderColor(context)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: const BorderSide(
                color: AppColors.primaryGreen,
                width: 1.5,
              ),
            ),
          ),
        );

        final gridBtn = _modeBtn(
          context: context,
          icon: LucideIcons.layoutGrid,
          label: 'Grid View',
          selected: viewMode == VaultViewMode.grid,
          onTap: () => onViewModeChanged(VaultViewMode.grid),
        );
        final listBtn = _modeBtn(
          context: context,
          icon: LucideIcons.list,
          label: 'List View',
          selected: viewMode == VaultViewMode.list,
          onTap: () => onViewModeChanged(VaultViewMode.list),
        );

        final switcher = Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: VaultTheme.subtleBg(context),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: VaultTheme.borderColor(context)),
          ),
          child: Row(
            mainAxisSize: compact ? MainAxisSize.max : MainAxisSize.min,
            children: [
              if (compact) Expanded(child: gridBtn) else gridBtn,
              if (compact) Expanded(child: listBtn) else listBtn,
            ],
          ),
        );

        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [field, const SizedBox(height: 10), switcher],
          );
        }

        return Row(
          children: [
            Expanded(child: field),
            const SizedBox(width: 10),
            switcher,
          ],
        );
      },
    );
  }

  Widget _modeBtn({
    required BuildContext context,
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected
                  ? Colors.white
                  : VaultTheme.textSecondary(context),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? Colors.white
                      : VaultTheme.textPrimary(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
