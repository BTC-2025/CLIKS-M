import 'package:flutter/material.dart';

/// Calculated expiry classification relative to current local calendar date.
enum DocumentExpiryStatus { active, expiringSoon, expired, noExpiry }

/// Expiry status filter options in the vault filter toolbar.
enum ExpiryFilterOption { all, active, expiringSoon, expired, noExpiry }

/// Date-added filter presets in the vault filter toolbar.
enum DateAddedFilter {
  all,
  recentlyAdded,
  last7Days,
  last30Days,
  last90Days,
  custom,
}

/// Available sorting choices across Grid View and List View.
enum DocumentSortOption {
  recentlyAdded,
  oldestAdded,
  nameAsc,
  nameDesc,
  expiryNearest,
  expiryLatest,
  largestFirst,
  smallestFirst,
  categoryAsc,
  documentDateNewest,
}

/// Active filter and sort selections for the vault collection.
class VaultFilterState {
  final String? selectedCategoryId;
  final String searchQuery;
  final ExpiryFilterOption expiryFilter;
  final DateAddedFilter dateFilter;
  final DateTimeRange? customDateRange;
  final DocumentSortOption sortOption;

  const VaultFilterState({
    this.selectedCategoryId,
    this.searchQuery = '',
    this.expiryFilter = ExpiryFilterOption.all,
    this.dateFilter = DateAddedFilter.all,
    this.customDateRange,
    this.sortOption = DocumentSortOption.recentlyAdded,
  });

  bool get hasActiveFilters =>
      selectedCategoryId != null ||
      searchQuery.trim().isNotEmpty ||
      expiryFilter != ExpiryFilterOption.all ||
      dateFilter != DateAddedFilter.all ||
      customDateRange != null ||
      sortOption != DocumentSortOption.recentlyAdded;

  VaultFilterState copyWith({
    String? selectedCategoryId,
    bool clearCategory = false,
    String? searchQuery,
    ExpiryFilterOption? expiryFilter,
    DateAddedFilter? dateFilter,
    DateTimeRange? customDateRange,
    bool clearCustomDateRange = false,
    DocumentSortOption? sortOption,
  }) {
    return VaultFilterState(
      selectedCategoryId: clearCategory
          ? null
          : (selectedCategoryId ?? this.selectedCategoryId),
      searchQuery: searchQuery ?? this.searchQuery,
      expiryFilter: expiryFilter ?? this.expiryFilter,
      dateFilter: dateFilter ?? this.dateFilter,
      customDateRange: clearCustomDateRange
          ? null
          : (customDateRange ?? this.customDateRange),
      sortOption: sortOption ?? this.sortOption,
    );
  }
}

/// Dynamic dashboard metrics calculated strictly from the in-memory vault list.
class VaultSummaryMetrics {
  final int totalDocuments;
  final int activeCategories;
  final int expiringSoonCount;
  final int expiredCount;
  final int recentlyAddedCount;

  const VaultSummaryMetrics({
    required this.totalDocuments,
    required this.activeCategories,
    required this.expiringSoonCount,
    required this.expiredCount,
    required this.recentlyAddedCount,
  });
}

/// Breakdown counts and sorted attention items for the Expiry & Document Reminders view.
class ExpirySummaryMetrics {
  final int expiredCount;
  final int expiringWithin7DaysCount;
  final int expiringWithin30DaysCount;
  final int expiringLaterCount;
  final int withoutExpiryCount;

  const ExpirySummaryMetrics({
    required this.expiredCount,
    required this.expiringWithin7DaysCount,
    required this.expiringWithin30DaysCount,
    required this.expiringLaterCount,
    required this.withoutExpiryCount,
  });
}
