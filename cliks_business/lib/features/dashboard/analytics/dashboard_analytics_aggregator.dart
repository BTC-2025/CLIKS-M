import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../data/income_provider.dart';
import '../../billing/providers/accounting_provider.dart';
import '../theme/dashboard_theme.dart';

// -----------------------------------------------------------------------------
// Formatting & Parsing Helpers (Pure, Integer/Paise-Safe Where Appropriate)
// -----------------------------------------------------------------------------

/// Formats INR currency cleanly using Indian comma grouping (e.g. ₹1,50,000, -₹42,500).
String formatInrCurrency(
  double amount, {
  bool showDecimals = false,
  bool showPositiveSign = false,
}) {
  if (amount.isNaN || amount.isInfinite) return '₹0';
  final isNegative = amount < -0.005;
  final absVal = amount.abs();

  String prefix = '';
  if (isNegative) {
    prefix = '-';
  } else if (showPositiveSign && absVal > 0.005) {
    prefix = '+';
  }

  final rounded = showDecimals ? absVal : absVal.roundToDouble();
  final fixedStr = showDecimals
      ? rounded.toStringAsFixed(2)
      : rounded.toInt().toString();
  final parts = fixedStr.split('.');
  final intPart = parts[0];
  final decPart = parts.length > 1 ? '.${parts[1]}' : '';

  if (intPart.length <= 3) {
    return '$prefix₹$intPart$decPart';
  }

  final lastThree = intPart.substring(intPart.length - 3);
  final remaining = intPart.substring(0, intPart.length - 3);
  final formattedRemaining = remaining.replaceAllMapped(
    RegExp(r'(\d+?)(?=(\d{2})+$)'),
    (match) => '${match[1]},',
  );

  return '$prefix₹$formattedRemaining,$lastThree$decPart';
}

/// Formats compact INR axis tick labels (e.g. ₹42.5K, ₹1.5L, ₹2.0Cr).
String formatCompactInr(double amount) {
  if (amount.isNaN || amount.isInfinite) return '₹0';
  final isNegative = amount < -0.005;
  final absVal = amount.abs();
  final sign = isNegative ? '-' : '';

  if (absVal >= 10000000) {
    final cr = absVal / 10000000;
    return '$sign₹${cr.toStringAsFixed(cr >= 10 ? 0 : 1)}Cr';
  }
  if (absVal >= 100000) {
    final l = absVal / 100000;
    return '$sign₹${l.toStringAsFixed(l >= 10 ? 0 : 1)}L';
  }
  if (absVal >= 1000) {
    final k = absVal / 1000;
    return '$sign₹${k.toStringAsFixed(k >= 100 ? 0 : 1)}K';
  }
  return '$sign₹${absVal.round()}';
}

/// Parses INR strings such as '₹1,50,000' safely.
double? parseInrString(dynamic raw) {
  if (raw == null) return null;
  if (raw is num) return raw.toDouble();
  final cleaned = raw.toString().replaceAll(RegExp(r'[₹,\s]'), '').trim();
  if (cleaned.isEmpty) return null;
  return double.tryParse(cleaned);
}

/// Parses date strings ('dd-MM-yyyy', 'dd/MM/yyyy', 'yyyy-MM-dd') into local DateTime.
DateTime? parseDashboardDate(String? raw) {
  if (raw == null) return null;
  final text = raw.trim();
  if (text.isEmpty) return null;

  final iso = DateTime.tryParse(text);
  if (iso != null) {
    final local = iso.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  final sep = text.contains('-') ? '-' : (text.contains('/') ? '/' : null);
  if (sep == null) return null;
  final parts = text.split(sep);
  if (parts.length != 3) return null;

  final p0 = int.tryParse(parts[0]);
  final p1 = int.tryParse(parts[1]);
  final p2 = int.tryParse(parts[2]);
  if (p0 == null || p1 == null || p2 == null) return null;

  if (parts[0].length == 4) {
    return DateTime(p0, p1, p2);
  }
  return DateTime(p2, p1, p0);
}

const List<String> _monthShortNames = [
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

const List<String> _monthFullNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String formatMonthYearShort(DateTime date) {
  final m = _monthShortNames[date.month - 1];
  final yy = (date.year % 100).toString().padLeft(2, '0');
  return "$m '$yy";
}

String formatMonthYearFull(DateTime date) {
  return '${_monthFullNames[date.month - 1]} ${date.year}';
}

String formatDayMonthYear(DateTime date) {
  final m = _monthShortNames[date.month - 1];
  final d = date.day.toString().padLeft(2, '0');
  return '$m $d, ${date.year}';
}

// -----------------------------------------------------------------------------
// Immutable View Models
// -----------------------------------------------------------------------------

class MonthlyCashFlowBucket {
  final DateTime monthStart;
  final String label;
  final double income;
  final double expense;
  final bool hasRecordedActivity;

  const MonthlyCashFlowBucket({
    required this.monthStart,
    required this.label,
    required this.income,
    required this.expense,
    required this.hasRecordedActivity,
  });

  double get netCashFlow => income - expense;
}

class ExpenseCategorySlice {
  final String category;
  final double amount;
  final double percentage;
  final int transactionCount;
  final Color color;

  const ExpenseCategorySlice({
    required this.category,
    required this.amount,
    required this.percentage,
    required this.transactionCount,
    required this.color,
  });
}

enum BudgetHealthStatus { onTrack, approaching, overBudget }

class BudgetComparisonItem {
  final String categoryName;
  final double limit;
  final double actualSpent;
  final double remaining;
  final double usageRatio;
  final BudgetHealthStatus status;

  const BudgetComparisonItem({
    required this.categoryName,
    required this.limit,
    required this.actualSpent,
    required this.remaining,
    required this.usageRatio,
    required this.status,
  });

  double get percentConsumed => usageRatio * 100.0;
}

class DailySpendEntry {
  final DateTime date;
  final double amount;
  final int transactionCount;

  const DailySpendEntry({
    required this.date,
    required this.amount,
    required this.transactionCount,
  });
}

class RecurringCategoryBreakdown {
  final String category;
  final double monthlyCost;
  final double percentage;
  final int count;
  final Color color;

  const RecurringCategoryBreakdown({
    required this.category,
    required this.monthlyCost,
    required this.percentage,
    required this.count,
    required this.color,
  });
}

enum RecurringDueState { upcoming, dueToday, overdue, recordedDateOnly }

class RecurringSubscriptionView {
  final String name;
  final String vendor;
  final String category;
  final String frequency;
  final double billedAmount;
  final double monthlyEquivalent;
  final DateTime? recordedAnchorDate;
  final DateTime? resolvedDueDate;
  final RecurringDueState dueState;
  final String scheduleDisplayText;
  final String status;

  const RecurringSubscriptionView({
    required this.name,
    required this.vendor,
    required this.category,
    required this.frequency,
    required this.billedAmount,
    required this.monthlyEquivalent,
    required this.recordedAnchorDate,
    required this.resolvedDueDate,
    required this.dueState,
    required this.scheduleDisplayText,
    required this.status,
  });
}

class RecurringExpenseSummary {
  final double totalMonthlyCommitted;
  final List<RecurringSubscriptionView> items;
  final List<RecurringCategoryBreakdown> categoryBreakdowns;

  const RecurringExpenseSummary({
    required this.totalMonthlyCommitted,
    required this.items,
    required this.categoryBreakdowns,
  });

  bool get isEmpty => items.isEmpty;
}

class DashboardAnalyticsSnapshot {
  // All-time confirmed totals (never converted from missing feeds)
  final double totalIncome;
  final double totalExpenses;
  final double netBalance;

  // Reporting-window totals (reconciled with Chart 1, Chart 2, Chart 3)
  final double windowIncome;
  final double windowExpenses;
  final double windowNetCashFlow;
  final String periodRangeLabel;
  final DateTime currentReferenceDate;

  final bool hasIncomeTransactions;
  final bool hasExpenseTransactions;
  final int activeMonthsInWindowCount;

  final List<MonthlyCashFlowBucket> monthlySeries;
  final List<ExpenseCategorySlice> expenseCategories;
  final List<BudgetComparisonItem> reconciledBudgets;
  final String? budgetUnavailableReason;
  final bool hasDepartmentOnlyBudgets;

  final Map<DateTime, DailySpendEntry> dailySpendingMap;
  final List<DateTime> heatmapWindowMonths;
  final DateTime defaultHeatmapMonth;
  final double maxDailySpendInWindow;

  final RecurringExpenseSummary recurringSummary;

  // Explicit data-source flags
  final bool hasInvestmentDataSource;
  final bool hasPeopleDirectorySource;
  final bool hasSavingsGoalSource;
  final bool hasAccountBalanceSource;

  const DashboardAnalyticsSnapshot({
    required this.totalIncome,
    required this.totalExpenses,
    required this.netBalance,
    required this.windowIncome,
    required this.windowExpenses,
    required this.windowNetCashFlow,
    required this.periodRangeLabel,
    required this.currentReferenceDate,
    required this.hasIncomeTransactions,
    required this.hasExpenseTransactions,
    required this.activeMonthsInWindowCount,
    required this.monthlySeries,
    required this.expenseCategories,
    required this.reconciledBudgets,
    required this.budgetUnavailableReason,
    required this.hasDepartmentOnlyBudgets,
    required this.dailySpendingMap,
    required this.heatmapWindowMonths,
    required this.defaultHeatmapMonth,
    required this.maxDailySpendInWindow,
    required this.recurringSummary,
    this.hasInvestmentDataSource = false,
    this.hasPeopleDirectorySource = false,
    this.hasSavingsGoalSource = false,
    this.hasAccountBalanceSource = false,
  });

  /// Sum of visible category breakdown slices (must equal windowExpenses).
  double get categoryBreakdownSum =>
      expenseCategories.fold<double>(0.0, (sum, s) => sum + s.amount);
}

// -----------------------------------------------------------------------------
// Pure Read-Only Aggregation Engine
// -----------------------------------------------------------------------------

class DashboardAnalyticsAggregator {
  DashboardAnalyticsAggregator._();

  static DashboardAnalyticsSnapshot aggregate({
    required List<IncomeRecord> incomeRecords,
    required List<AccountingEntry> accountingEntries,
    required List<Map<String, dynamic>> rawBudgets,
    required List<Map<String, dynamic>> rawSubscriptions,
    int monthsWindow = 6,
    DateTime? now,
  }) {
    final effectiveNow = (now ?? DateTime.now()).toLocal();
    final today = DateTime(
      effectiveNow.year,
      effectiveNow.month,
      effectiveNow.day,
    );
    final safeWindow = monthsWindow <= 0 ? 6 : monthsWindow;

    // Reporting window ALWAYS ends on current local month (e.g. Jul..Dec 2026 for Dec 1, 2026)
    final endMonthStart = DateTime(today.year, today.month, 1);
    final startMonthStart = DateTime(
      today.year,
      today.month - (safeWindow - 1),
      1,
    );
    final endOfEndMonth = DateTime(
      endMonthStart.year,
      endMonthStart.month + 1,
      0,
    );

    bool isInReportingWindow(DateTime d) {
      return !d.isBefore(startMonthStart) && !d.isAfter(endOfEndMonth);
    }

    final seenIds = <String>{};
    int totalIncomePaise = 0;
    int totalExpensePaise = 0;
    int windowIncomePaise = 0;
    int windowExpensePaise = 0;
    bool hasIncome = false;
    bool hasExpenses = false;

    final monthlyIncomePaiseMap = <DateTime, int>{};
    final monthlyExpensePaiseMap = <DateTime, int>{};
    final activeMonthsSet = <DateTime>{};

    final windowExpenseCategoryPaise = <String, int>{};
    final windowExpenseCategoryCount = <String, int>{};
    final dailySpendPaiseAcc = <DateTime, _MutableDailyPaiseAcc>{};
    double maxDailySpendInWindow = 0.0;

    // 1. Confirmed Income Records
    for (final rec in incomeRecords) {
      if (!seenIds.add('inc_${rec.id}')) continue;
      if (rec.amount <= 0) continue;

      final paise = (rec.amount * 100).round();
      hasIncome = true;
      totalIncomePaise += paise;

      final localDay = rec.date.toLocal();
      final day = DateTime(localDay.year, localDay.month, localDay.day);
      if (isInReportingWindow(day)) {
        windowIncomePaise += paise;
        final monthKey = DateTime(day.year, day.month, 1);
        monthlyIncomePaiseMap[monthKey] =
            (monthlyIncomePaiseMap[monthKey] ?? 0) + paise;
        activeMonthsSet.add(monthKey);
      }
    }

    // 2. Confirmed Accounting Ledger Entries
    // Strictly exclude 'Transfer', 'Journal Entry', and 'Asset Purchase'.
    for (final entry in accountingEntries) {
      if (!seenIds.add('acc_${entry.id}')) continue;

      final type = entry.entryType.trim().toLowerCase();
      final isIncomeEntry = type == 'income / sales' || type == 'income';
      final isExpenseEntry = type == 'expense';
      if (!isIncomeEntry && !isExpenseEntry) continue;
      if (entry.amount <= 0) continue;

      final paise = (entry.amount * 100).round();
      final parsedDate = parseDashboardDate(entry.date);

      if (isIncomeEntry) {
        hasIncome = true;
        totalIncomePaise += paise;
        if (parsedDate != null && isInReportingWindow(parsedDate)) {
          windowIncomePaise += paise;
          final monthKey = DateTime(parsedDate.year, parsedDate.month, 1);
          monthlyIncomePaiseMap[monthKey] =
              (monthlyIncomePaiseMap[monthKey] ?? 0) + paise;
          activeMonthsSet.add(monthKey);
        }
      } else if (isExpenseEntry) {
        hasExpenses = true;
        totalExpensePaise += paise;

        if (parsedDate == null || isInReportingWindow(parsedDate)) {
          windowExpensePaise += paise;
          final rawCat = entry.category.trim();
          final catName = rawCat.isEmpty ? 'Uncategorized' : rawCat;
          windowExpenseCategoryPaise[catName] =
              (windowExpenseCategoryPaise[catName] ?? 0) + paise;
          windowExpenseCategoryCount[catName] =
              (windowExpenseCategoryCount[catName] ?? 0) + 1;
        }

        if (parsedDate != null) {
          final dayKey = DateTime(
            parsedDate.year,
            parsedDate.month,
            parsedDate.day,
          );
          final acc = dailySpendPaiseAcc.putIfAbsent(
            dayKey,
            _MutableDailyPaiseAcc.new,
          );
          acc.paise += paise;
          acc.count += 1;

          if (isInReportingWindow(parsedDate)) {
            final monthKey = DateTime(parsedDate.year, parsedDate.month, 1);
            monthlyExpensePaiseMap[monthKey] =
                (monthlyExpensePaiseMap[monthKey] ?? 0) + paise;
            activeMonthsSet.add(monthKey);
          }
        }
      }
    }

    // 3. Build Reporting Window Monthly Buckets (Chronological ending at current month)
    final windowMonths = <DateTime>[];
    final monthlySeries = <MonthlyCashFlowBucket>[];
    for (int offset = safeWindow - 1; offset >= 0; offset--) {
      final mDate = DateTime(
        endMonthStart.year,
        endMonthStart.month - offset,
        1,
      );
      windowMonths.add(mDate);
      if (hasIncome || hasExpenses) {
        monthlySeries.add(
          MonthlyCashFlowBucket(
            monthStart: mDate,
            label: formatMonthYearShort(mDate),
            income: (monthlyIncomePaiseMap[mDate] ?? 0) / 100.0,
            expense: (monthlyExpensePaiseMap[mDate] ?? 0) / 100.0,
            hasRecordedActivity: activeMonthsSet.contains(mDate),
          ),
        );
      }
    }

    // 4. Reconciled Expense Category Breakdown (Sum == windowExpensePaise)
    final sortedCategories = windowExpenseCategoryPaise.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final categorySlices = <ExpenseCategorySlice>[];
    for (int i = 0; i < sortedCategories.length; i++) {
      final entry = sortedCategories[i];
      final amt = entry.value / 100.0;
      final pct = windowExpensePaise > 0
          ? (entry.value / windowExpensePaise) * 100.0
          : 0.0;
      categorySlices.add(
        ExpenseCategorySlice(
          category: entry.key,
          amount: amt,
          percentage: pct,
          transactionCount: windowExpenseCategoryCount[entry.key] ?? 0,
          color: DashboardTheme
              .chartPalette[i % DashboardTheme.chartPalette.length],
        ),
      );
    }

    // 5. Strict Category-Matched Personal Budget Reconciliation
    // Only match budgets whose explicit category identifier matches personal
    // expense categories (do not re-label unrelated 'team' department budgets).
    final normalizedExpensePaiseByCat = <String, int>{};
    windowExpenseCategoryPaise.forEach((key, value) {
      normalizedExpensePaiseByCat[key.toLowerCase().trim()] = value;
    });

    final reconciledBudgets = <BudgetComparisonItem>[];
    bool hasDepartmentOnlyBudgets = false;

    for (final raw in rawBudgets) {
      final explicitCat = raw['category']?.toString().trim();
      final teamName = raw['team']?.toString().trim();

      if ((explicitCat == null || explicitCat.isEmpty) &&
          (teamName != null && teamName.isNotEmpty)) {
        // Department allocation record rather than personal expense category budget
        hasDepartmentOnlyBudgets = true;
        continue;
      }

      if (explicitCat == null || explicitCat.isEmpty) continue;
      final limit = parseInrString(raw['limit']) ?? 0.0;
      if (limit <= 0) continue;

      final normCat = explicitCat.toLowerCase();
      final actualPaise = normalizedExpensePaiseByCat[normCat] ?? 0;
      final actual = actualPaise / 100.0;
      final ratio = actual / limit;
      final remaining = limit - actual;

      final BudgetHealthStatus status;
      if (actual > limit) {
        status = BudgetHealthStatus.overBudget;
      } else if (ratio >= 0.75) {
        status = BudgetHealthStatus.approaching;
      } else {
        status = BudgetHealthStatus.onTrack;
      }

      reconciledBudgets.add(
        BudgetComparisonItem(
          categoryName: explicitCat,
          limit: limit,
          actualSpent: actual,
          remaining: remaining,
          usageRatio: ratio,
          status: status,
        ),
      );
    }

    String? budgetUnavailableReason;
    if (reconciledBudgets.isEmpty) {
      budgetUnavailableReason = hasDepartmentOnlyBudgets
          ? 'No category-matched personal budgets configured for this period. Existing team records track separate department allocations.'
          : 'No personal category budgets configured yet.';
    }

    // 6. Daily Spending Map + Window Peak Calibration
    final dailySpendingMap = <DateTime, DailySpendEntry>{};
    dailySpendPaiseAcc.forEach((day, acc) {
      final amt = acc.paise / 100.0;
      dailySpendingMap[day] = DailySpendEntry(
        date: day,
        amount: amt,
        transactionCount: acc.count,
      );
      if (isInReportingWindow(day) && amt > maxDailySpendInWindow) {
        maxDailySpendInWindow = amt;
      }
    });

    // 7. Date-Aware Recurring Commitments (anchored against effectiveNow)
    final recurringItems = <RecurringSubscriptionView>[];
    final recurringCatTotals = <String, _MutableCategoryAcc>{};
    double totalMonthlyCommitted = 0.0;

    for (final raw in rawSubscriptions) {
      final status = (raw['status'] ?? 'Active').toString().trim();
      final lowerStatus = status.toLowerCase();
      if (lowerStatus == 'cancelled' || lowerStatus == 'paused') continue;

      final name = (raw['name'] ?? '').toString().trim();
      final cost = parseInrString(raw['cost']) ?? 0.0;
      if (name.isEmpty || cost <= 0) continue;

      final freq = (raw['freq'] ?? '').toString().trim();
      final monthlyEq = _toMonthlyEquivalent(cost, freq);
      final category = (raw['category'] ?? 'Other').toString().trim();
      final anchorDate = parseDashboardDate(raw['nextDue']?.toString());

      final schedule = _resolveSchedule(
        anchorDate: anchorDate,
        frequency: freq,
        status: status,
        today: today,
      );

      totalMonthlyCommitted += monthlyEq;
      recurringItems.add(
        RecurringSubscriptionView(
          name: name,
          vendor: (raw['vendor'] ?? '').toString().trim(),
          category: category,
          frequency: freq.isEmpty ? 'Unspecified' : freq,
          billedAmount: cost,
          monthlyEquivalent: monthlyEq,
          recordedAnchorDate: anchorDate,
          resolvedDueDate: schedule.resolvedDate,
          dueState: schedule.dueState,
          scheduleDisplayText: schedule.displayText,
          status: status,
        ),
      );

      final catAcc = recurringCatTotals.putIfAbsent(
        category,
        _MutableCategoryAcc.new,
      );
      catAcc.total += monthlyEq;
      catAcc.count += 1;
    }

    final sortedRecCats = recurringCatTotals.entries.toList()
      ..sort((a, b) => b.value.total.compareTo(a.value.total));
    final recBreakdowns = <RecurringCategoryBreakdown>[];
    for (int i = 0; i < sortedRecCats.length; i++) {
      final entry = sortedRecCats[i];
      final pct = totalMonthlyCommitted > 0
          ? (entry.value.total / totalMonthlyCommitted) * 100.0
          : 0.0;
      recBreakdowns.add(
        RecurringCategoryBreakdown(
          category: entry.key,
          monthlyCost: entry.value.total,
          percentage: pct,
          count: entry.value.count,
          color: DashboardTheme
              .chartPalette[i % DashboardTheme.chartPalette.length],
        ),
      );
    }

    final periodRangeLabel =
        '${formatMonthYearShort(startMonthStart)} – ${formatMonthYearShort(endMonthStart)}';

    return DashboardAnalyticsSnapshot(
      totalIncome: totalIncomePaise / 100.0,
      totalExpenses: totalExpensePaise / 100.0,
      netBalance: (totalIncomePaise - totalExpensePaise) / 100.0,
      windowIncome: windowIncomePaise / 100.0,
      windowExpenses: windowExpensePaise / 100.0,
      windowNetCashFlow: (windowIncomePaise - windowExpensePaise) / 100.0,
      periodRangeLabel: periodRangeLabel,
      currentReferenceDate: today,
      hasIncomeTransactions: hasIncome,
      hasExpenseTransactions: hasExpenses,
      activeMonthsInWindowCount: activeMonthsSet.length,
      monthlySeries: monthlySeries,
      expenseCategories: categorySlices,
      reconciledBudgets: reconciledBudgets,
      budgetUnavailableReason: budgetUnavailableReason,
      hasDepartmentOnlyBudgets: hasDepartmentOnlyBudgets,
      dailySpendingMap: dailySpendingMap,
      heatmapWindowMonths: windowMonths,
      defaultHeatmapMonth: endMonthStart,
      maxDailySpendInWindow: maxDailySpendInWindow,
      recurringSummary: RecurringExpenseSummary(
        totalMonthlyCommitted: totalMonthlyCommitted,
        items: recurringItems,
        categoryBreakdowns: recBreakdowns,
      ),
    );
  }

  static double _toMonthlyEquivalent(double cost, String freq) {
    final f = freq.toLowerCase();
    if (f.contains('year') || f.contains('annual')) return cost / 12.0;
    if (f.contains('quarter')) return cost / 3.0;
    if (f.contains('week')) return (cost * 52.0) / 12.0;
    return cost;
  }

  static _ResolvedSchedule _resolveSchedule({
    required DateTime? anchorDate,
    required String frequency,
    required String status,
    required DateTime today,
  }) {
    if (anchorDate == null) {
      return const _ResolvedSchedule(
        resolvedDate: null,
        dueState: RecurringDueState.recordedDateOnly,
        displayText: 'No schedule date recorded',
      );
    }

    final lowerStatus = status.toLowerCase();
    final lowerFreq = frequency.toLowerCase();

    if (lowerStatus.contains('overdue') || lowerStatus == 'due') {
      return _ResolvedSchedule(
        resolvedDate: anchorDate,
        dueState: RecurringDueState.overdue,
        displayText: 'Overdue since ${formatDayMonthYear(anchorDate)}',
      );
    }

    final hasSupportedRule =
        lowerFreq.contains('month') ||
        lowerFreq.contains('week') ||
        lowerFreq.contains('quarter') ||
        lowerFreq.contains('year') ||
        lowerFreq.contains('annual');

    if (!hasSupportedRule || lowerStatus != 'active') {
      return _ResolvedSchedule(
        resolvedDate: anchorDate,
        dueState: RecurringDueState.recordedDateOnly,
        displayText: 'Recorded date: ${formatDayMonthYear(anchorDate)}',
      );
    }

    DateTime candidate = anchorDate;
    int guard = 0;
    while (candidate.isBefore(today) && guard < 1200) {
      guard++;
      if (lowerFreq.contains('week')) {
        candidate = candidate.add(const Duration(days: 7));
      } else if (lowerFreq.contains('quarter')) {
        candidate = _addMonthsClamped(candidate, 3, anchorDate.day);
      } else if (lowerFreq.contains('year') || lowerFreq.contains('annual')) {
        candidate = _addMonthsClamped(candidate, 12, anchorDate.day);
      } else {
        candidate = _addMonthsClamped(candidate, 1, anchorDate.day);
      }
    }

    if (candidate.year == today.year &&
        candidate.month == today.month &&
        candidate.day == today.day) {
      return _ResolvedSchedule(
        resolvedDate: candidate,
        dueState: RecurringDueState.dueToday,
        displayText: 'Due today · ${formatDayMonthYear(candidate)}',
      );
    }

    return _ResolvedSchedule(
      resolvedDate: candidate,
      dueState: RecurringDueState.upcoming,
      displayText: 'Next: ${formatDayMonthYear(candidate)}',
    );
  }

  static DateTime _addMonthsClamped(
    DateTime base,
    int monthsToAdd,
    int preferredDay,
  ) {
    final targetYear = base.year + ((base.month - 1 + monthsToAdd) ~/ 12);
    final targetMonth = ((base.month - 1 + monthsToAdd) % 12) + 1;
    final daysInTarget = DateUtils.getDaysInMonth(targetYear, targetMonth);
    final clampedDay = math.min(preferredDay, daysInTarget);
    return DateTime(targetYear, targetMonth, clampedDay);
  }
}

class _ResolvedSchedule {
  final DateTime? resolvedDate;
  final RecurringDueState dueState;
  final String displayText;

  const _ResolvedSchedule({
    required this.resolvedDate,
    required this.dueState,
    required this.displayText,
  });
}

class _MutableDailyPaiseAcc {
  int paise = 0;
  int count = 0;
}

class _MutableCategoryAcc {
  double total = 0.0;
  int count = 0;
}
