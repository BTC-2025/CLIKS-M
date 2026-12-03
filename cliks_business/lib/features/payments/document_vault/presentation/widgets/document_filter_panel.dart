import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../logic/document_expiry_calculator.dart';
import '../../models/document_category.dart';
import '../../models/document_filter.dart';
import 'vault_theme.dart';

/// Filter & sorting toolbar with category, expiry status, date range, and sorting options.
class DocumentFilterPanel extends StatelessWidget {
  final VaultFilterState filter;
  final List<DocumentCategory> categories;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<ExpiryFilterOption> onExpiryFilterChanged;
  final Future<void> Function(DateAddedFilter option) onDateFilterChanged;
  final ValueChanged<DocumentSortOption> onSortChanged;
  final VoidCallback onClearAll;

  const DocumentFilterPanel({
    super.key,
    required this.filter,
    required this.categories,
    required this.onCategoryChanged,
    required this.onExpiryFilterChanged,
    required this.onDateFilterChanged,
    required this.onSortChanged,
    required this.onClearAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _buildDropdown<String?>(
              context: context,
              label: 'Category',
              value: filter.selectedCategoryId,
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('All Categories'),
                ),
                ...categories.map(
                  (c) => DropdownMenuItem<String?>(
                    value: c.id,
                    child: Text(c.name, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
              onChanged: onCategoryChanged,
            ),
            _buildDropdown<ExpiryFilterOption>(
              context: context,
              label: 'Expiry Status',
              value: filter.expiryFilter,
              items: const [
                DropdownMenuItem(
                  value: ExpiryFilterOption.all,
                  child: Text('All Documents'),
                ),
                DropdownMenuItem(
                  value: ExpiryFilterOption.active,
                  child: Text('Active'),
                ),
                DropdownMenuItem(
                  value: ExpiryFilterOption.expiringSoon,
                  child: Text('Expiring Soon'),
                ),
                DropdownMenuItem(
                  value: ExpiryFilterOption.expired,
                  child: Text('Expired'),
                ),
                DropdownMenuItem(
                  value: ExpiryFilterOption.noExpiry,
                  child: Text('No Expiry Date'),
                ),
              ],
              onChanged: (v) {
                if (v != null) onExpiryFilterChanged(v);
              },
            ),
            _buildDropdown<DateAddedFilter>(
              context: context,
              label: 'Date Added',
              value: filter.dateFilter,
              items: const [
                DropdownMenuItem(
                  value: DateAddedFilter.all,
                  child: Text('All Dates'),
                ),
                DropdownMenuItem(
                  value: DateAddedFilter.recentlyAdded,
                  child: Text('Recently Added (30d)'),
                ),
                DropdownMenuItem(
                  value: DateAddedFilter.last7Days,
                  child: Text('Last 7 Days'),
                ),
                DropdownMenuItem(
                  value: DateAddedFilter.last30Days,
                  child: Text('Last 30 Days'),
                ),
                DropdownMenuItem(
                  value: DateAddedFilter.last90Days,
                  child: Text('Last 90 Days'),
                ),
                DropdownMenuItem(
                  value: DateAddedFilter.custom,
                  child: Text('Custom Date Range...'),
                ),
              ],
              onChanged: (v) {
                if (v != null) onDateFilterChanged(v);
              },
            ),
            _buildDropdown<DocumentSortOption>(
              context: context,
              label: 'Sort By',
              value: filter.sortOption,
              items: const [
                DropdownMenuItem(
                  value: DocumentSortOption.recentlyAdded,
                  child: Text('Recently Added'),
                ),
                DropdownMenuItem(
                  value: DocumentSortOption.oldestAdded,
                  child: Text('Oldest Added'),
                ),
                DropdownMenuItem(
                  value: DocumentSortOption.nameAsc,
                  child: Text('Document Name: A–Z'),
                ),
                DropdownMenuItem(
                  value: DocumentSortOption.nameDesc,
                  child: Text('Document Name: Z–A'),
                ),
                DropdownMenuItem(
                  value: DocumentSortOption.expiryNearest,
                  child: Text('Expiry Date: Nearest First'),
                ),
                DropdownMenuItem(
                  value: DocumentSortOption.expiryLatest,
                  child: Text('Expiry Date: Latest First'),
                ),
                DropdownMenuItem(
                  value: DocumentSortOption.largestFirst,
                  child: Text('Largest File First'),
                ),
                DropdownMenuItem(
                  value: DocumentSortOption.smallestFirst,
                  child: Text('Smallest File First'),
                ),
              ],
              onChanged: (v) {
                if (v != null) onSortChanged(v);
              },
            ),
            if (filter.hasActiveFilters)
              TextButton.icon(
                onPressed: onClearAll,
                icon: const Icon(LucideIcons.rotateCcw, size: 14),
                label: const Text(
                  'Clear All',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ),
          ],
        ),
        if (filter.hasActiveFilters) ...[
          const SizedBox(height: 10),
          Wrap(spacing: 6, runSpacing: 6, children: _buildActiveChips(context)),
        ],
      ],
    );
  }

  List<Widget> _buildActiveChips(BuildContext context) {
    final chips = <Widget>[];
    if (filter.selectedCategoryId != null) {
      final catName = categories
          .where((c) => c.id == filter.selectedCategoryId)
          .map((c) => c.name)
          .firstOrNull;
      if (catName != null) {
        chips.add(_chip(context, 'Category: $catName'));
      }
    }
    if (filter.expiryFilter != ExpiryFilterOption.all) {
      chips.add(_chip(context, 'Expiry: ${_expiryLabel(filter.expiryFilter)}'));
    }
    if (filter.dateFilter != DateAddedFilter.all) {
      if (filter.dateFilter == DateAddedFilter.custom &&
          filter.customDateRange != null) {
        final r = filter.customDateRange!;
        chips.add(
          _chip(
            context,
            'Dates: ${DocumentExpiryCalculator.formatShortDate(r.start)} – ${DocumentExpiryCalculator.formatShortDate(r.end)}',
          ),
        );
      } else {
        chips.add(_chip(context, 'Added: ${_dateLabel(filter.dateFilter)}'));
      }
    }
    if (filter.searchQuery.trim().isNotEmpty) {
      chips.add(_chip(context, 'Search: "${filter.searchQuery.trim()}"'));
    }
    return chips;
  }

  Widget _chip(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primaryGreen.withValues(alpha: 0.28),
        ),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryGreen,
        ),
      ),
    );
  }

  String _expiryLabel(ExpiryFilterOption option) {
    switch (option) {
      case ExpiryFilterOption.all:
        return 'All';
      case ExpiryFilterOption.active:
        return 'Active';
      case ExpiryFilterOption.expiringSoon:
        return 'Expiring Soon';
      case ExpiryFilterOption.expired:
        return 'Expired';
      case ExpiryFilterOption.noExpiry:
        return 'No Expiry Date';
    }
  }

  String _dateLabel(DateAddedFilter option) {
    switch (option) {
      case DateAddedFilter.all:
        return 'All';
      case DateAddedFilter.recentlyAdded:
        return 'Recently Added';
      case DateAddedFilter.last7Days:
        return 'Last 7 Days';
      case DateAddedFilter.last30Days:
        return 'Last 30 Days';
      case DateAddedFilter.last90Days:
        return 'Last 90 Days';
      case DateAddedFilter.custom:
        return 'Custom';
    }
  }

  Widget _buildDropdown<T>({
    required BuildContext context,
    required String label,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 155, maxWidth: 220),
      child: DropdownButtonFormField<T>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: VaultTheme.textSecondary(context),
          ),
          isDense: true,
          filled: true,
          fillColor: VaultTheme.subtleBg(context),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 9,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: VaultTheme.borderColor(context)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: VaultTheme.borderColor(context)),
          ),
        ),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: VaultTheme.textPrimary(context),
        ),
        items: items,
        onChanged: onChanged,
      ),
    );
  }
}
