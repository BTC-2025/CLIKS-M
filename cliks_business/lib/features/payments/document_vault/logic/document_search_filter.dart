import '../models/document_category.dart';
import '../models/document_filter.dart';
import '../models/financial_document.dart';
import 'document_expiry_calculator.dart';

/// Independently testable filtering, searching, sorting, and count calculations.
class DocumentSearchFilter {
  DocumentSearchFilter._();

  /// Applies category, expiry, date range, search query, and sorting non-destructively.
  static List<FinancialDocument> apply({
    required List<FinancialDocument> documents,
    required Map<String, DocumentCategory> categoriesById,
    required VaultFilterState filter,
    DateTime? now,
  }) {
    final today = DocumentExpiryCalculator.normalizeDate(now ?? DateTime.now());
    final query = filter.searchQuery.trim().toLowerCase();

    final filtered = documents.where((doc) {
      // 1. Category filter
      if (filter.selectedCategoryId != null &&
          doc.categoryId != filter.selectedCategoryId) {
        return false;
      }

      // 2. Expiry status filter
      if (filter.expiryFilter != ExpiryFilterOption.all) {
        final status = DocumentExpiryCalculator.evaluateStatus(
          doc.expiryDate,
          now: today,
        );
        if (!_matchesExpiryFilter(status, filter.expiryFilter)) {
          return false;
        }
      }

      // 3. Date added filter
      if (!_matchesDateFilter(doc.createdAt, filter, today)) {
        return false;
      }

      // 4. Local search query across title, file name, category, institution, tags, notes, and ref
      if (query.isNotEmpty && !_matchesQuery(doc, categoriesById, query)) {
        return false;
      }

      return true;
    }).toList();

    _sortInPlace(filtered, categoriesById, filter.sortOption, today);
    return filtered;
  }

  static bool _matchesExpiryFilter(
    DocumentExpiryStatus status,
    ExpiryFilterOption filter,
  ) {
    switch (filter) {
      case ExpiryFilterOption.all:
        return true;
      case ExpiryFilterOption.active:
        return status == DocumentExpiryStatus.active;
      case ExpiryFilterOption.expiringSoon:
        return status == DocumentExpiryStatus.expiringSoon;
      case ExpiryFilterOption.expired:
        return status == DocumentExpiryStatus.expired;
      case ExpiryFilterOption.noExpiry:
        return status == DocumentExpiryStatus.noExpiry;
    }
  }

  static bool _matchesDateFilter(
    DateTime createdAt,
    VaultFilterState filter,
    DateTime today,
  ) {
    final createdDay = DocumentExpiryCalculator.normalizeDate(createdAt);
    final diffDays = today.difference(createdDay).inDays;

    switch (filter.dateFilter) {
      case DateAddedFilter.all:
        return true;
      case DateAddedFilter.last7Days:
        return diffDays >= 0 && diffDays <= 7;
      case DateAddedFilter.recentlyAdded:
      case DateAddedFilter.last30Days:
        return diffDays >= 0 && diffDays <= 30;
      case DateAddedFilter.last90Days:
        return diffDays >= 0 && diffDays <= 90;
      case DateAddedFilter.custom:
        final range = filter.customDateRange;
        if (range == null) return true;
        final start = DocumentExpiryCalculator.normalizeDate(range.start);
        final end = DocumentExpiryCalculator.normalizeDate(range.end);
        return !createdDay.isBefore(start) && !createdDay.isAfter(end);
    }
  }

  static bool _matchesQuery(
    FinancialDocument doc,
    Map<String, DocumentCategory> categoriesById,
    String query,
  ) {
    final categoryName = categoriesById[doc.categoryId]?.name ?? '';
    final fields = <String>[
      doc.title,
      doc.originalFileName,
      categoryName,
      doc.institutionName ?? '',
      doc.referenceNumber ?? '',
      doc.notes ?? '',
      ...doc.tags,
    ];
    for (final field in fields) {
      if (field.toLowerCase().contains(query)) {
        return true;
      }
    }
    return false;
  }

  static void _sortInPlace(
    List<FinancialDocument> items,
    Map<String, DocumentCategory> categoriesById,
    DocumentSortOption sortOption,
    DateTime today,
  ) {
    items.sort((a, b) {
      switch (sortOption) {
        case DocumentSortOption.recentlyAdded:
          return b.createdAt.compareTo(a.createdAt);
        case DocumentSortOption.oldestAdded:
          return a.createdAt.compareTo(b.createdAt);
        case DocumentSortOption.nameAsc:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case DocumentSortOption.nameDesc:
          return b.title.toLowerCase().compareTo(a.title.toLowerCase());
        case DocumentSortOption.expiryNearest:
          return _compareExpiry(a.expiryDate, b.expiryDate, ascending: true);
        case DocumentSortOption.expiryLatest:
          return _compareExpiry(a.expiryDate, b.expiryDate, ascending: false);
        case DocumentSortOption.largestFirst:
          return b.fileSizeBytes.compareTo(a.fileSizeBytes);
        case DocumentSortOption.smallestFirst:
          return a.fileSizeBytes.compareTo(b.fileSizeBytes);
        case DocumentSortOption.categoryAsc:
          final ca = (categoriesById[a.categoryId]?.name ?? '').toLowerCase();
          final cb = (categoriesById[b.categoryId]?.name ?? '').toLowerCase();
          final cmp = ca.compareTo(cb);
          return cmp != 0
              ? cmp
              : a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case DocumentSortOption.documentDateNewest:
          return _compareOptionalDate(
            a.documentDate ?? a.createdAt,
            b.documentDate ?? b.createdAt,
            ascending: false,
          );
      }
    });
  }

  static int _compareExpiry(
    DateTime? a,
    DateTime? b, {
    required bool ascending,
  }) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return ascending ? a.compareTo(b) : b.compareTo(a);
  }

  static int _compareOptionalDate(
    DateTime? a,
    DateTime? b, {
    required bool ascending,
  }) {
    if (a == null && b == null) return 0;
    if (a == null) return 1;
    if (b == null) return -1;
    return ascending ? a.compareTo(b) : b.compareTo(a);
  }

  /// Dynamic count of documents per category ID.
  static Map<String, int> computeCategoryCounts(
    List<FinancialDocument> documents,
    List<DocumentCategory> categories,
  ) {
    final counts = <String, int>{for (final cat in categories) cat.id: 0};
    for (final doc in documents) {
      counts[doc.categoryId] = (counts[doc.categoryId] ?? 0) + 1;
    }
    return counts;
  }

  /// Identifies categories containing at least one expired or expiring-soon document.
  static Set<String> computeCategoriesRequiringAttention(
    List<FinancialDocument> documents, {
    DateTime? now,
  }) {
    final attention = <String>{};
    for (final doc in documents) {
      final status = DocumentExpiryCalculator.evaluateStatus(
        doc.expiryDate,
        now: now,
      );
      if (status == DocumentExpiryStatus.expired ||
          status == DocumentExpiryStatus.expiringSoon) {
        attention.add(doc.categoryId);
      }
    }
    return attention;
  }
}
