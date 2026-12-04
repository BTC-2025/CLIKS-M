import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../core/navigation/navigation_provider.dart';
import '../../data/income_provider.dart';
import '../../widgets/modals/add_transaction_modal.dart';
import '../billing/providers/accounting_provider.dart';
import '../billing/providers/expenses_provider.dart';
import 'analytics/dashboard_analytics_aggregator.dart';
import 'theme/dashboard_theme.dart';
import 'widgets/cash_flow_insights_view.dart';
import 'widgets/configure_quick_actions_dialog.dart';
import 'widgets/dashboard_charts.dart';
import 'widgets/dashboard_kpi_section.dart';
import 'widgets/dashboard_quick_actions_and_panels.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  final TextEditingController _searchController = TextEditingController();
  int _analyticsMonthsWindow = 6;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openCustomizeDialog() {
    showDialog(
      context: context,
      builder: (_) => const ConfigureQuickActionsDialog(),
    );
  }

  void _openTransactionModal(TransactionType type) {
    showDialog(
      context: context,
      builder: (_) => AddTransactionModal(initialType: type),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 850;
    final paddingVal = isMobile ? 16.0 : 28.0;

    // Read strictly existing providers (zero new API requests)
    final incomeRecords = ref.watch(incomeEntriesProvider);
    final accountingEntries = ref.watch(accountingEntriesProvider);
    final rawBudgets = ref.watch(expensesBudgetsProvider);
    final rawSubscriptions = ref.watch(expensesSubscriptionsProvider);

    final snapshot = DashboardAnalyticsAggregator.aggregate(
      incomeRecords: incomeRecords,
      accountingEntries: accountingEntries,
      rawBudgets: rawBudgets,
      rawSubscriptions: rawSubscriptions,
      monthsWindow: _analyticsMonthsWindow,
    );

    final nav = ref.read(navigationProvider.notifier);
    final activeTab = ref.watch(
      navigationProvider.select((n) => n.dashboardTabIndex),
    );

    return Scaffold(
      backgroundColor: DashboardTheme.mainCanvas,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(paddingVal, 24, paddingVal, paddingVal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Executive Title Strip (Books Console + Search + Customise)
            _buildHeader(
              screenWidth,
              isMobile,
            ).animate().fadeIn(duration: 320.ms),
            const SizedBox(height: 16),

            // Dashboard Tab Bar: Overview | Cash Flow Insights
            _buildDashboardTabBar(activeTab, nav),
            const SizedBox(height: 18),

            if (activeTab == 1) ...[
              const CashFlowInsightsView(),
              SizedBox(height: isMobile ? 110 : 36),
            ] else ...[
              // 2. Section A (Midnight-Navy Financial Hero) & Section B (Supporting Counts)
              DashboardKpiSection(
                screenWidth: screenWidth,
                snapshot: snapshot,
                onTapIncome: () => nav.setRoute(AppRoute.income),
                onTapExpenses: () => nav.setRoute(AppRoute.expenses),
                onTapNetBalance: () => nav.setRoute(AppRoute.accounting),
                onTapInvestments: () => nav.setRoute(AppRoute.fintech),
                onTapPeople: () => nav.setRoute(AppRoute.people),
                onTapSegregations: () => nav.setRoute(AppRoute.segregation),
              ).animate().fadeIn(duration: 380.ms, delay: 50.ms),
              const SizedBox(height: 28),

              // 3. Asymmetric Financial Analytics Center
              FinancialAnalyticsCenter(
                snapshot: snapshot,
                monthsWindow: _analyticsMonthsWindow,
                onMonthsWindowChanged: (m) =>
                    setState(() => _analyticsMonthsWindow = m),
                onNavigateExpenses: () => nav.setRoute(AppRoute.expenses),
                onNavigateGoalBuckets: () => nav.setRoute(AppRoute.goalBuckets),
                onNavigateSegregation: () => nav.setRoute(AppRoute.segregation),
                onNavigateWallet: () => nav.setRoute(AppRoute.wallet),
              ).animate().fadeIn(duration: 420.ms, delay: 90.ms),
              const SizedBox(height: 28),

              // 4. Quick Action Center
              DashboardQuickActionCenter(
                searchQuery: _searchController.text,
                onAddIncome: () =>
                    _openTransactionModal(TransactionType.income),
                onAddExpense: () =>
                    _openTransactionModal(TransactionType.expense),
                onTapStock: () => nav.setRoute(AppRoute.stock),
                onTapPeople: () => nav.setRoute(AppRoute.people),
                onTapExpenses: () => nav.setRoute(AppRoute.expenses),
                onTapBudgets: () => nav.setRoute(AppRoute.accounting),
                onTapSplitCollect: () => nav.setRoute(AppRoute.splitCollect),
                onTapSegregation: () => nav.setRoute(AppRoute.segregation),
                onManageShortcuts: _openCustomizeDialog,
              ).animate().fadeIn(duration: 420.ms, delay: 130.ms),
              const SizedBox(height: 28),

              // 5. Lower Body: Modules & Management Suite + Fund Segregation & Bills Banner
              if (isMobile) ...[
                DashboardModulesSuitePanel(
                  isMobile: isMobile,
                  searchQuery: _searchController.text,
                  onTapStock: () => nav.setRoute(AppRoute.stock),
                  onTapPeople: () => nav.setRoute(AppRoute.people),
                  onTapFinance: () => nav.setRoute(AppRoute.accounting),
                ).animate().fadeIn(duration: 420.ms, delay: 190.ms),
                const SizedBox(height: 18),
                DashboardFundSegregationPanel(
                  isMobile: isMobile,
                  onManage: () => nav.setRoute(AppRoute.segregation),
                ).animate().fadeIn(duration: 420.ms, delay: 220.ms),
                const SizedBox(height: 18),
                DashboardPersonalizedBillsBanner(
                  isMobile: isMobile,
                  onViewJointExpenses: () =>
                      nav.setRoute(AppRoute.splitCollect),
                ).animate().fadeIn(duration: 420.ms, delay: 250.ms),
              ] else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: DashboardModulesSuitePanel(
                        isMobile: isMobile,
                        searchQuery: _searchController.text,
                        onTapStock: () => nav.setRoute(AppRoute.stock),
                        onTapPeople: () => nav.setRoute(AppRoute.people),
                        onTapFinance: () => nav.setRoute(AppRoute.accounting),
                      ).animate().fadeIn(duration: 420.ms, delay: 190.ms),
                    ),
                    const SizedBox(width: 22),
                    Expanded(
                      flex: 4,
                      child: Column(
                        children: [
                          DashboardFundSegregationPanel(
                            isMobile: isMobile,
                            onManage: () => nav.setRoute(AppRoute.segregation),
                          ).animate().fadeIn(duration: 420.ms, delay: 220.ms),
                          const SizedBox(height: 20),
                          DashboardPersonalizedBillsBanner(
                            isMobile: isMobile,
                            onViewJointExpenses: () =>
                                nav.setRoute(AppRoute.splitCollect),
                          ).animate().fadeIn(duration: 420.ms, delay: 250.ms),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
            SizedBox(height: isMobile ? 110 : 36),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardTabBar(int activeTab, NavigationNotifier nav) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: DashboardTheme.border),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _DashboardTabPill(
              label: 'Overview',
              icon: LucideIcons.layoutDashboard,
              isSelected: activeTab == 0,
              onTap: () => nav.setDashboardTab(0),
            ),
            const SizedBox(width: 4),
            _DashboardTabPill(
              label: 'Cash Flow Insights',
              icon: LucideIcons.activity,
              isSelected: activeTab == 1,
              onTap: () => nav.setDashboardTab(1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(double screenWidth, bool isMobile) {
    final searchField = SizedBox(
      width: isMobile ? double.infinity : 275,
      height: 42,
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        style: const TextStyle(
          fontSize: 13.5,
          color: DashboardTheme.textPrimary,
        ),
        decoration: InputDecoration(
          hintText: 'Find modules, assets...',
          hintStyle: const TextStyle(
            fontSize: 13,
            color: DashboardTheme.textMuted,
          ),
          prefixIcon: const Icon(
            LucideIcons.search,
            size: 16,
            color: DashboardTheme.textMuted,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(LucideIcons.x, size: 15),
                  color: DashboardTheme.textSecondary,
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(vertical: 8),
          filled: true,
          fillColor: Colors.white,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: DashboardTheme.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: DashboardTheme.primaryEmerald,
              width: 1.4,
            ),
          ),
        ),
      ),
    );

    final customiseButton = ElevatedButton.icon(
      onPressed: _openCustomizeDialog,
      icon: const Icon(LucideIcons.settings, size: 15),
      label: const Text(
        'Customise',
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: DashboardTheme.deepNavy,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 14 : 18,
          vertical: isMobile ? 11 : 13,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    runSpacing: 6,
                    children: [
                      Text(
                        'Books Console',
                        style: DashboardTheme.dashboardTitle(screenWidth),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: DashboardTheme.mint,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: DashboardTheme.softEmeraldBorder,
                          ),
                        ),
                        child: const Text(
                          'Financial Intelligence',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: DashboardTheme.primaryEmerald,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Monitor your personal finance & operational intelligence suite.',
                    style: DashboardTheme.body,
                  ),
                ],
              ),
            ),
            if (!isMobile) ...[
              const SizedBox(width: 16),
              searchField,
              const SizedBox(width: 12),
              customiseButton,
            ],
          ],
        ),
        if (isMobile) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: searchField),
              const SizedBox(width: 10),
              customiseButton,
            ],
          ),
        ],
      ],
    );
  }
}

class _DashboardTabPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _DashboardTabPill({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? DashboardTheme.primaryEmerald : Colors.transparent,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 15,
                color: isSelected ? Colors.white : DashboardTheme.textSecondary,
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? Colors.white : DashboardTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
