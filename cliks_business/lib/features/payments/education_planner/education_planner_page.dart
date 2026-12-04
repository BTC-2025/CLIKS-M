import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import 'charts/education_cost_charts.dart';
import 'logic/education_calculators.dart';
import 'models/education_planner_models.dart';
import 'state/education_planner_controller.dart';
import 'widgets/education_overview_dashboard.dart';
import 'widgets/education_planner_dialogs.dart';
import 'widgets/education_planner_header.dart';
import 'widgets/loans_and_funding_section.dart';
import 'widgets/payment_schedule_and_calendar.dart';
import 'widgets/semester_and_fee_section.dart';

/// Independent Payments section: **Education Fee & Semester Planner**.
///
/// Manages multiple education plans, semesters, fee structures, manual payment
/// tracking, loan disbursements, scholarships/funding, due-date calendar, and
/// complete course cost forecasting purely in frontend in-memory state.
class EducationPlannerPage extends ConsumerStatefulWidget {
  final DateTime? referenceNow;

  const EducationPlannerPage({super.key, this.referenceNow});

  @override
  ConsumerState<EducationPlannerPage> createState() =>
      _EducationPlannerPageState();
}

class _EducationPlannerPageState extends ConsumerState<EducationPlannerPage> {
  final TextEditingController _searchController = TextEditingController();
  AcademicPlanStatus? _academicStatusFilter;
  FeePaymentStatus? _paymentStatusFilter;
  FundingStatus? _fundingStatusFilter;
  EducationDateFilter _dateFilter = EducationDateFilter.all;
  DateTimeRange? _customRange;
  int _activeTabIndex = 0;

  static const List<(String, IconData)> _sectionTabs = [
    ('Overview & Forecast', LucideIcons.layoutDashboard),
    ('Semesters & Fees', LucideIcons.layers),
    ('Payment Schedule & Calendar', LucideIcons.calendarDays),
    ('Loans & Scholarships', LucideIcons.landmark),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  DateTime get _now => widget.referenceNow ?? DateTime.now();

  bool get _hasActiveFilters =>
      _searchController.text.trim().isNotEmpty ||
      _academicStatusFilter != null ||
      _paymentStatusFilter != null ||
      _fundingStatusFilter != null ||
      _dateFilter != EducationDateFilter.all;

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _academicStatusFilter = null;
      _paymentStatusFilter = null;
      _fundingStatusFilter = null;
      _dateFilter = EducationDateFilter.all;
      _customRange = null;
    });
  }

  Future<void> _pickCustomRange() async {
    final now = _now;
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2015),
      lastDate: DateTime(2045),
      initialDateRange:
          _customRange ??
          DateTimeRange(start: now, end: now.add(const Duration(days: 60))),
    );
    if (picked != null) {
      setState(() {
        _customRange = picked;
        _dateFilter = EducationDateFilter.customRange;
      });
    }
  }

  List<EducationPlan> _filterPlans(EducationPlannerState state) {
    final q = _searchController.text.trim().toLowerCase();
    return state.plans.where((plan) {
      if (_academicStatusFilter != null &&
          plan.academicStatus != _academicStatusFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      if (plan.studentName.toLowerCase().contains(q) ||
          plan.institutionName.toLowerCase().contains(q) ||
          plan.courseName.toLowerCase().contains(q) ||
          plan.department.toLowerCase().contains(q)) {
        return true;
      }
      final semMatch = state.semesters.any(
        (s) =>
            s.educationPlanId == plan.id &&
            s.semesterName.toLowerCase().contains(q),
      );
      final feeMatch = state.fees.any(
        (f) =>
            f.educationPlanId == plan.id &&
            (f.feeName.toLowerCase().contains(q) ||
                f.displayCategory.toLowerCase().contains(q)),
      );
      final fundMatch = state.fundings.any(
        (f) =>
            f.educationPlanId == plan.id &&
            f.fundingName.toLowerCase().contains(q),
      );
      final refMatch = state.payments.any(
        (p) =>
            p.educationPlanId == plan.id &&
            p.referenceNumber.toLowerCase().contains(q),
      );
      return semMatch || feeMatch || fundMatch || refMatch;
    }).toList();
  }

  void _openPlanDialog([EducationPlan? existing]) {
    final notifier = ref.read(educationPlannerProvider.notifier);
    showDialog<void>(
      context: context,
      builder: (_) =>
          EducationPlanFormDialog(existing: existing, notifier: notifier),
    );
  }

  Future<void> _confirmDeletePlan(EducationPlan plan) async {
    final ok = await showEducationConfirmDialog(
      context: context,
      title: 'Delete Education Plan?',
      message:
          'Removing "${plan.courseName}" for ${plan.studentName} will delete all semesters, fees, manual payments, loans and scholarships linked to this plan.',
    );
    if (ok) {
      ref.read(educationPlannerProvider.notifier).deletePlan(plan.id);
    }
  }

  void _openSemesterDialog(
    String planId,
    List<EducationSemester> planSemesters, [
    EducationSemester? existing,
  ]) {
    final nextNum = planSemesters.isEmpty
        ? 1
        : planSemesters
                  .map((s) => s.semesterNumber)
                  .reduce((a, b) => a > b ? a : b) +
              1;
    final notifier = ref.read(educationPlannerProvider.notifier);
    showDialog<void>(
      context: context,
      builder: (_) => SemesterFormDialog(
        planId: planId,
        existing: existing,
        nextSemesterNumber: nextNum,
        notifier: notifier,
      ),
    );
  }

  Future<void> _confirmDeleteSemester(
    EducationSemester sem,
    EducationPlannerState state,
  ) async {
    final semFees = state.fees.where((f) => f.semesterId == sem.id).toList();
    final semPayments = state.payments
        .where((p) => p.semesterId == sem.id)
        .toList();
    final hasFinancials = semFees.isNotEmpty || semPayments.isNotEmpty;
    final ok = await showEducationConfirmDialog(
      context: context,
      title: 'Delete ${sem.semesterName}?',
      message: hasFinancials
          ? 'This semester contains ${semFees.length} fee record(s) and ${semPayments.length} payment record(s). Deleting it will permanently remove those linked records from memory.'
          : 'Remove "${sem.semesterName}" (${sem.academicYearLabel}) from this education plan?',
    );
    if (ok) {
      ref.read(educationPlannerProvider.notifier).deleteSemester(sem.id);
    }
  }

  void _openFeeDialog(
    String planId,
    List<EducationSemester> semesters, {
    String? initialSemesterId,
    EducationFee? existing,
  }) {
    if (semesters.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please create at least one semester before adding fees.',
          ),
        ),
      );
      return;
    }
    final notifier = ref.read(educationPlannerProvider.notifier);
    showDialog<void>(
      context: context,
      builder: (_) => FeeFormDialog(
        planId: planId,
        semesters: semesters,
        initialSemesterId: initialSemesterId,
        existing: existing,
        notifier: notifier,
      ),
    );
  }

  Future<void> _confirmDeleteFee(EducationFee fee) async {
    final ok = await showEducationConfirmDialog(
      context: context,
      title: 'Delete Fee Component?',
      message:
          'Delete "${fee.feeName}" (${formatEduInr(fee.amount)}) and any manual payment entries attached to it?',
    );
    if (ok) {
      ref.read(educationPlannerProvider.notifier).deleteFee(fee.id);
    }
  }

  void _openRecordPaymentDialog(
    FeeObligationSummary obligation, [
    EducationPayment? existing,
  ]) {
    final notifier = ref.read(educationPlannerProvider.notifier);
    showDialog<void>(
      context: context,
      builder: (_) => RecordPaymentDialog(
        obligation: obligation,
        existing: existing,
        notifier: notifier,
      ),
    );
  }

  void _openHistoryDialog(FeeObligationSummary obligation) {
    showPaymentHistoryModal(
      context: context,
      obligation: obligation,
      onEditPayment: (p) => _openRecordPaymentDialog(obligation, p),
      onCancelPayment: (p) async {
        final ok = await showEducationConfirmDialog(
          context: context,
          title: 'Cancel Payment Entry?',
          confirmLabel: 'Cancel Entry',
          message:
              'Mark manual payment entry of ${formatEduInr(p.amount)} as cancelled? Cancelled entries are excluded from paid totals.',
        );
        if (ok) {
          ref.read(educationPlannerProvider.notifier).cancelPayment(p.id);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(educationPlannerProvider);
    final notifier = ref.read(educationPlannerProvider.notifier);
    final screenW = MediaQuery.sizeOf(context).width;
    final horizontalPad = screenW < 600 ? 14.0 : 24.0;
    final isMobile = screenW < 850;

    final globalSummary = EducationCourseCostCalculator.calculateGlobal(
      state: state,
      now: _now,
    );
    final filteredPlans = _filterPlans(state);
    final selectedPlan = state.selectedPlan;

    PlanCostSnapshot? planSnapshot;
    List<EducationSemester> planSemesters = const [];
    List<EducationLoan> planLoans = const [];
    List<LoanDisbursement> planDisbursements = const [];
    List<EducationFunding> planFundings = const [];
    List<EducationActivityItem> planActivities = const [];
    List<FeeObligationSummary> filteredObligations = const [];

    if (selectedPlan != null) {
      planSnapshot = EducationCourseCostCalculator.calculatePlan(
        plan: selectedPlan,
        allSemesters: state.semesters,
        allFees: state.fees,
        allPayments: state.payments,
        allLoans: state.loans,
        allDisbursements: state.disbursements,
        allFundings: state.fundings,
        now: _now,
      );
      planSemesters =
          state.semesters
              .where((s) => s.educationPlanId == selectedPlan.id)
              .toList()
            ..sort((a, b) => a.semesterNumber.compareTo(b.semesterNumber));
      planLoans = state.loans
          .where((l) => l.educationPlanId == selectedPlan.id)
          .toList();
      planDisbursements = state.disbursements
          .where((d) => d.educationPlanId == selectedPlan.id)
          .toList();
      planFundings = state.fundings.where((f) {
        if (f.educationPlanId != selectedPlan.id) return false;
        if (_fundingStatusFilter != null && f.status != _fundingStatusFilter) {
          return false;
        }
        return true;
      }).toList();
      planActivities = state.activities
          .where((a) => a.educationPlanId == selectedPlan.id)
          .toList();

      final inProgressSem = planSemesters
          .where((s) => s.academicStatus == SemesterAcademicStatus.inProgress)
          .firstOrNull;

      filteredObligations =
          EducationExpiryAndDueDateCalculator.filterObligations(
            obligations: planSnapshot.feeObligations,
            query: _searchController.text,
            statusFilter: _paymentStatusFilter,
            dateFilter: _dateFilter,
            customRange: _customRange,
            currentAcademicYearNumber: inProgressSem?.academicYearNumber,
            now: _now,
          );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          horizontalPad,
          20,
          horizontalPad,
          isMobile ? 110 : 32,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1320),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EducationPlannerHeader(
                  searchController: _searchController,
                  academicStatusFilter: _academicStatusFilter,
                  paymentStatusFilter: _paymentStatusFilter,
                  fundingStatusFilter: _fundingStatusFilter,
                  dateFilter: _dateFilter,
                  customRange: _customRange,
                  hasActiveFilters: _hasActiveFilters,
                  onAddPlan: () => _openPlanDialog(),
                  onSearchChanged: () => setState(() {}),
                  onAcademicFilterChanged: (v) =>
                      setState(() => _academicStatusFilter = v),
                  onPaymentFilterChanged: (v) =>
                      setState(() => _paymentStatusFilter = v),
                  onFundingFilterChanged: (v) =>
                      setState(() => _fundingStatusFilter = v),
                  onDateFilterChanged: (v) => setState(() => _dateFilter = v),
                  onPickCustomRange: _pickCustomRange,
                  onClearFilters: _clearFilters,
                ),
                const SizedBox(height: 16),
                OverallFinanceSummaryStrip(summary: globalSummary),
                const SizedBox(height: 16),
                MyEducationPlansSection(
                  allPlans: state.plans,
                  filteredPlans: filteredPlans,
                  selectedPlanId: selectedPlan?.id,
                  onSelectPlan: notifier.selectPlan,
                  onEditPlan: (p) => _openPlanDialog(p),
                  onDeletePlan: _confirmDeletePlan,
                  onCreatePlan: () => _openPlanDialog(),
                ),
                if (selectedPlan != null && planSnapshot != null) ...[
                  const SizedBox(height: 18),
                  // Section Workspace Switcher
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(_sectionTabs.length, (i) {
                        final (label, icon) = _sectionTabs[i];
                        final active = _activeTabIndex == i;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            avatar: Icon(
                              icon,
                              size: 15,
                              color: active
                                  ? Colors.white
                                  : AppColors.secondaryText,
                            ),
                            label: Text(
                              label,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: active
                                    ? Colors.white
                                    : AppColors.darkText,
                              ),
                            ),
                            selected: active,
                            selectedColor: AppColors.primaryGreen,
                            backgroundColor: AppColors.cardBackground,
                            side: BorderSide(
                              color: active
                                  ? AppColors.primaryGreen
                                  : AppColors.border,
                            ),
                            onSelected: (_) =>
                                setState(() => _activeTabIndex = i),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_activeTabIndex == 0) ...[
                    SelectedPlanOverviewGrid(
                      snapshot: planSnapshot,
                      onEditPlan: () => _openPlanDialog(selectedPlan),
                    ),
                    const SizedBox(height: 16),
                    CourseForecastAndChartsSection(
                      snapshot: planSnapshot,
                      onAnnualIncreaseChanged: (val) =>
                          notifier.updateAnnualIncrease(selectedPlan.id, val),
                    ),
                    const SizedBox(height: 16),
                    _QuickSectionCardsRow(
                      snapshot: planSnapshot,
                      onOpenSemesters: () =>
                          setState(() => _activeTabIndex = 1),
                      onOpenPayments: () => setState(() => _activeTabIndex = 2),
                      onOpenFunding: () => setState(() => _activeTabIndex = 3),
                    ),
                    const SizedBox(height: 16),
                    RecentActivityCard(activities: planActivities),
                  ] else if (_activeTabIndex == 1) ...[
                    SemesterAndFeeSection(
                      snapshot: planSnapshot,
                      semesters: planSemesters,
                      filteredObligations: filteredObligations,
                      onAddSemester: () =>
                          _openSemesterDialog(selectedPlan.id, planSemesters),
                      onEditSemester: (sem) => _openSemesterDialog(
                        selectedPlan.id,
                        planSemesters,
                        sem,
                      ),
                      onDeleteSemester: (sem) =>
                          _confirmDeleteSemester(sem, state),
                      onAddFee: (semId) => _openFeeDialog(
                        selectedPlan.id,
                        planSemesters,
                        initialSemesterId: semId,
                      ),
                      onEditFee: (fee) => _openFeeDialog(
                        selectedPlan.id,
                        planSemesters,
                        existing: fee,
                      ),
                      onDeleteFee: _confirmDeleteFee,
                      onRecordPayment: (ob) => _openRecordPaymentDialog(ob),
                      onViewHistory: _openHistoryDialog,
                    ),
                  ] else if (_activeTabIndex == 2) ...[
                    PaymentScheduleAndCalendarSection(
                      snapshot: planSnapshot,
                      semesters: planSemesters,
                      obligations: filteredObligations,
                      reminderPreference: selectedPlan.reminderLeadDays,
                      onReminderChanged: (lead) => notifier
                          .updateReminderPreference(selectedPlan.id, lead),
                      onRecordPayment: (ob) => _openRecordPaymentDialog(ob),
                      onViewHistory: _openHistoryDialog,
                    ),
                  ] else ...[
                    LoansAndFundingSection(
                      snapshot: planSnapshot,
                      loans: planLoans,
                      disbursements: planDisbursements,
                      fundings: planFundings,
                      onAddLoan: () => showDialog<void>(
                        context: context,
                        builder: (_) => LoanFormDialog(
                          planId: selectedPlan.id,
                          notifier: notifier,
                        ),
                      ),
                      onEditLoan: (l) => showDialog<void>(
                        context: context,
                        builder: (_) => LoanFormDialog(
                          planId: selectedPlan.id,
                          existing: l,
                          notifier: notifier,
                        ),
                      ),
                      onDeleteLoan: (l) async {
                        final ok = await showEducationConfirmDialog(
                          context: context,
                          title: 'Delete Education Loan?',
                          message:
                              'Remove "${l.lenderName}" and all scheduled disbursements linked to it?',
                        );
                        if (ok) notifier.deleteLoan(l.id);
                      },
                      onAddDisbursement: () => showDialog<void>(
                        context: context,
                        builder: (_) => DisbursementFormDialog(
                          planId: selectedPlan.id,
                          loans: planLoans,
                          semesters: planSemesters,
                          notifier: notifier,
                        ),
                      ),
                      onEditDisbursement: (d) => showDialog<void>(
                        context: context,
                        builder: (_) => DisbursementFormDialog(
                          planId: selectedPlan.id,
                          loans: planLoans,
                          semesters: planSemesters,
                          existing: d,
                          notifier: notifier,
                        ),
                      ),
                      onDeleteDisbursement: (d) async {
                        final ok = await showEducationConfirmDialog(
                          context: context,
                          title: 'Delete Disbursement?',
                          message: 'Remove "${d.disbursementName}"?',
                        );
                        if (ok) notifier.deleteDisbursement(d.id);
                      },
                      onAddFunding: () => showDialog<void>(
                        context: context,
                        builder: (_) => FundingFormDialog(
                          planId: selectedPlan.id,
                          semesters: planSemesters,
                          notifier: notifier,
                        ),
                      ),
                      onEditFunding: (f) => showDialog<void>(
                        context: context,
                        builder: (_) => FundingFormDialog(
                          planId: selectedPlan.id,
                          semesters: planSemesters,
                          existing: f,
                          notifier: notifier,
                        ),
                      ),
                      onDeleteFunding: (f) async {
                        final ok = await showEducationConfirmDialog(
                          context: context,
                          title: 'Delete Funding Source?',
                          message: 'Remove "${f.fundingName}"?',
                        );
                        if (ok) notifier.deleteFunding(f.id);
                      },
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickSectionCardsRow extends StatelessWidget {
  final PlanCostSnapshot snapshot;
  final VoidCallback onOpenSemesters;
  final VoidCallback onOpenPayments;
  final VoidCallback onOpenFunding;

  const _QuickSectionCardsRow({
    required this.snapshot,
    required this.onOpenSemesters,
    required this.onOpenPayments,
    required this.onOpenFunding,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final cols = w >= 880 ? 3 : 1;
        const spacing = 12.0;
        final cardW = (w - spacing * (cols - 1)) / cols;
        final items = [
          (
            'Semester Payment Overview',
            '${snapshot.semesterSummaries.length} Semesters • Outstanding ${formatEduInr(snapshot.outstandingCourseCost)}',
            'Manage Semesters & Fees',
            LucideIcons.layers,
            onOpenSemesters,
          ),
          (
            'Upcoming Fee Payments',
            'Due in 30 days: ${formatEduInr(snapshot.upcoming30DaysAmount)} (${snapshot.upcoming30DaysCount} due)',
            'Open Payment Schedule & Calendar',
            LucideIcons.calendarClock,
            onOpenPayments,
          ),
          (
            'Education Funding Overview',
            'Confirmed: ${formatEduInr(snapshot.confirmedAvailableFunding)} • Expected: ${formatEduInr(snapshot.expectedFutureFunding)}',
            'Manage Loans & Scholarships',
            LucideIcons.award,
            onOpenFunding,
          ),
        ];

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: items
              .map(
                (it) => Container(
                  width: cardW,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(it.$4, size: 16, color: AppColors.primaryGreen),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              it.$1,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        it.$2,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton.icon(
                        onPressed: it.$5,
                        icon: const Icon(LucideIcons.arrowRight, size: 14),
                        label: Text(it.$3),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          foregroundColor: AppColors.primaryGreen,
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}
