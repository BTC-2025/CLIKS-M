import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/navigation_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/income_provider.dart';
import '../providers/accounting_provider.dart';
import '../providers/expenses_provider.dart';
import '../reports/finance_analytics_card.dart';
import '../reports/interactive_analytics_and_engine.dart';
import '../reports/overview_module_cards.dart';
import '../reports/reports_aggregator.dart';

/// Books **Report** page matching the live Books Console report suite:
/// 1. Finance Analytics (Income vs Expense chart with Year & Series filters)
/// 2. Stock / People / Finance / Financial Contacts overview cards
/// 3. Interactive Analytics (Income vs Expense bars, Category Breakdown, Monthly Savings Growth)
/// 4. Reports Engine (Monthly / Quarterly / Annual statement summary & exports)
class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  int _analyticsYear = 2026;
  FinanceAnalyticsFilter _analyticsFilter =
      FinanceAnalyticsFilter.incomeAndExpenses;
  ReportStatementType _statementType = ReportStatementType.monthly;
  int _statementMonth = 6;
  int _statementQuarter = 2;
  int _statementYear = 2026;

  static const List<int> _baseYears = [2024, 2025, 2026, 2027];

  @override
  Widget build(BuildContext context) {
    final incomeRecords = ref.watch(incomeEntriesProvider);
    final accountingEntries = ref.watch(accountingEntriesProvider);
    final budgets = ref.watch(expensesBudgetsProvider);

    final availableYears = _buildAvailableYears();

    final snapshot = ReportsAggregator.aggregate(
      incomeRecords: incomeRecords,
      accountingEntries: accountingEntries,
      rawBudgets: budgets,
      analyticsYear: _analyticsYear,
      analyticsFilter: _analyticsFilter,
      statementType: _statementType,
      statementMonth: _statementMonth,
      statementQuarter: _statementQuarter,
      statementYear: _statementYear,
    );

    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth < 600 ? 14.0 : 24.0;
    final verticalPadding = screenWidth < 600 ? 16.0 : 22.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: verticalPadding,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1320),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FinanceAnalyticsCard(
                    snapshot: snapshot,
                    availableYears: availableYears,
                    onYearChanged: (year) {
                      setState(() => _analyticsYear = year);
                    },
                    onFilterChanged: (filter) {
                      setState(() => _analyticsFilter = filter);
                    },
                  ),
                  const SizedBox(height: 18),
                  ReportsOverviewModuleCards(
                    onViewStock: () => ref
                        .read(navigationProvider.notifier)
                        .setRoute(AppRoute.stock),
                    onViewPeople: () => ref
                        .read(navigationProvider.notifier)
                        .setRoute(AppRoute.people),
                    onViewFinance: () => ref
                        .read(navigationProvider.notifier)
                        .setRoute(AppRoute.accounting),
                  ),
                  const SizedBox(height: 18),
                  InteractiveAnalyticsCard(snapshot: snapshot),
                  const SizedBox(height: 18),
                  ReportsEngineCard(
                    snapshot: snapshot,
                    availableYears: availableYears,
                    onStatementTypeChanged: (type) {
                      setState(() => _statementType = type);
                    },
                    onMonthChanged: (month) {
                      setState(() => _statementMonth = month);
                    },
                    onQuarterChanged: (quarter) {
                      setState(() => _statementQuarter = quarter);
                    },
                    onYearChanged: (year) {
                      setState(() => _statementYear = year);
                    },
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<int> _buildAvailableYears() {
    final years = <int>{..._baseYears, _analyticsYear, _statementYear};
    return years.toList()..sort();
  }
}
