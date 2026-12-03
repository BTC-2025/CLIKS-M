import '../models/document_category.dart';
import '../models/document_filter.dart';
import '../models/financial_document.dart';

/// Pure calendar-date expiry and summary calculation utilities.
class DocumentExpiryCalculator {
  DocumentExpiryCalculator._();

  static const int expiringSoonWindowDays = 30;
  static const int recentlyAddedWindowDays = 30;

  /// Normalizes a [DateTime] to local midnight calendar date.
  static DateTime normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Signed calendar-day difference: `targetDate - today`.
  static int daysDifference(DateTime targetDate, {DateTime? now}) {
    final today = normalizeDate(now ?? DateTime.now());
    final target = normalizeDate(targetDate);
    return target.difference(today).inDays;
  }

  /// Determines expiry status using calendar dates:
  /// - No expiry date -> [DocumentExpiryStatus.noExpiry]
  /// - Expiry < Today -> [DocumentExpiryStatus.expired]
  /// - Today <= Expiry <= Today + 30 days -> [DocumentExpiryStatus.expiringSoon]
  /// - Expiry > Today + 30 days -> [DocumentExpiryStatus.active]
  static DocumentExpiryStatus evaluateStatus(
    DateTime? expiryDate, {
    DateTime? now,
  }) {
    if (expiryDate == null) return DocumentExpiryStatus.noExpiry;
    final diff = daysDifference(expiryDate, now: now);
    if (diff < 0) {
      return DocumentExpiryStatus.expired;
    }
    if (diff <= expiringSoonWindowDays) {
      return DocumentExpiryStatus.expiringSoon;
    }
    return DocumentExpiryStatus.active;
  }

  /// Maps [DocumentExpiryStatus] to its user-facing status badge label.
  static String statusLabel(DocumentExpiryStatus status) {
    switch (status) {
      case DocumentExpiryStatus.active:
        return 'Active';
      case DocumentExpiryStatus.expiringSoon:
        return 'Expiring Soon';
      case DocumentExpiryStatus.expired:
        return 'Expired';
      case DocumentExpiryStatus.noExpiry:
        return 'No Expiry Date';
    }
  }

  /// Formats human-readable remaining or overdue expiry countdown text.
  static String relativeExpiryText(DateTime? expiryDate, {DateTime? now}) {
    if (expiryDate == null) return 'No expiry date';
    final diff = daysDifference(expiryDate, now: now);
    if (diff == 0) return 'Expires today';
    if (diff == 1) return 'Expires in 1 day';
    if (diff > 1) return 'Expires in $diff days';
    if (diff == -1) return 'Expired 1 day ago';
    return 'Expired ${-diff} days ago';
  }

  /// Computes the 5 top dashboard summary card metrics directly from [documents].
  static VaultSummaryMetrics computeSummaryMetrics(
    List<FinancialDocument> documents,
    List<DocumentCategory> categories, {
    DateTime? now,
  }) {
    final today = normalizeDate(now ?? DateTime.now());
    final validCategoryIds = categories.map((c) => c.id).toSet();
    final populatedCategories = <String>{};
    int expiringSoon = 0;
    int expired = 0;
    int recentlyAdded = 0;

    for (final doc in documents) {
      if (validCategoryIds.contains(doc.categoryId)) {
        populatedCategories.add(doc.categoryId);
      }

      final status = evaluateStatus(doc.expiryDate, now: today);
      if (status == DocumentExpiryStatus.expiringSoon) {
        expiringSoon += 1;
      } else if (status == DocumentExpiryStatus.expired) {
        expired += 1;
      }

      final addedDaysAgo = today
          .difference(normalizeDate(doc.createdAt))
          .inDays;
      if (addedDaysAgo >= 0 && addedDaysAgo <= recentlyAddedWindowDays) {
        recentlyAdded += 1;
      }
    }

    return VaultSummaryMetrics(
      totalDocuments: documents.length,
      activeCategories: populatedCategories.length,
      expiringSoonCount: expiringSoon,
      expiredCount: expired,
      recentlyAddedCount: recentlyAdded,
    );
  }

  /// Computes detailed breakdown counts for the Expiry & Document Reminders view.
  static ExpirySummaryMetrics computeExpiryBreakdown(
    List<FinancialDocument> documents, {
    DateTime? now,
  }) {
    int expired = 0;
    int within7 = 0;
    int within30 = 0;
    int later = 0;
    int withoutExpiry = 0;

    for (final doc in documents) {
      if (doc.expiryDate == null) {
        withoutExpiry += 1;
        continue;
      }
      final diff = daysDifference(doc.expiryDate!, now: now);
      if (diff < 0) {
        expired += 1;
      } else if (diff <= 7) {
        within7 += 1;
        within30 += 1;
      } else if (diff <= expiringSoonWindowDays) {
        within30 += 1;
      } else {
        later += 1;
      }
    }

    return ExpirySummaryMetrics(
      expiredCount: expired,
      expiringWithin7DaysCount: within7,
      expiringWithin30DaysCount: within30,
      expiringLaterCount: later,
      withoutExpiryCount: withoutExpiry,
    );
  }

  /// Returns documents with expiry dates ordered nearest expiry date first.
  static List<FinancialDocument> buildExpiryAttentionList(
    List<FinancialDocument> documents, {
    bool includeActiveLater = true,
    DateTime? now,
  }) {
    final items = documents.where((doc) {
      if (doc.expiryDate == null) return false;
      if (includeActiveLater) return true;
      final status = evaluateStatus(doc.expiryDate, now: now);
      return status == DocumentExpiryStatus.expired ||
          status == DocumentExpiryStatus.expiringSoon;
    }).toList();

    items.sort((a, b) {
      final ad = normalizeDate(a.expiryDate!);
      final bd = normalizeDate(b.expiryDate!);
      final cmp = ad.compareTo(bd);
      if (cmp != 0) return cmp;
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    });
    return items;
  }

  /// Formats a date consistently as `DD-MM-YYYY` (matching test case inputs).
  static String formatShortDate(DateTime? date) {
    if (date == null) return '—';
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d-$m-${date.year}';
  }

  /// Formats a date cleanly for headers/cards as `DD MMM YYYY`.
  static String formatReadableDate(DateTime? date) {
    if (date == null) return 'No Date';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final d = date.day.toString().padLeft(2, '0');
    return '$d ${months[date.month - 1]} ${date.year}';
  }
}
