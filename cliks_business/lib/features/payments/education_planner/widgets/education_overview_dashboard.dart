import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../logic/education_calculators.dart';
import '../models/education_planner_models.dart';

class OverallFinanceSummaryStrip extends StatelessWidget {
  final GlobalEducationSummary summary;

  const OverallFinanceSummaryStrip({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final items = [
      ('Education Plans', '${summary.planCount}', AppColors.darkText),
      (
        'Combined Course Cost',
        formatEduInr(summary.totalPlannedCourseCost),
        AppColors.darkText,
      ),
      (
        'Confirmed Paid',
        formatEduInr(summary.totalPaid),
        const Color(0xFF059669),
      ),
      (
        'Total Outstanding',
        formatEduInr(summary.totalOutstanding),
        const Color(0xFFDC2626),
      ),
      (
        'Due Next 30 Days',
        formatEduInr(summary.totalUpcoming30Days),
        const Color(0xFFD97706),
      ),
      (
        'Confirmed Funding',
        formatEduInr(summary.totalConfirmedFunding),
        AppColors.blue,
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final int cols = w >= 980 ? 6 : (w >= 540 ? 3 : 2);
          const spacing = 10.0;
          final cellW = (w - spacing * (cols - 1)) / cols;
          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: items
                .map(
                  (it) => Container(
                    width: cellW,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          it.$1,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            it.$2,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: it.$3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }
}

class MyEducationPlansSection extends StatelessWidget {
  final List<EducationPlan> allPlans;
  final List<EducationPlan> filteredPlans;
  final String? selectedPlanId;
  final ValueChanged<String> onSelectPlan;
  final ValueChanged<EducationPlan> onEditPlan;
  final ValueChanged<EducationPlan> onDeletePlan;
  final VoidCallback onCreatePlan;

  const MyEducationPlansSection({
    super.key,
    required this.allPlans,
    required this.filteredPlans,
    required this.selectedPlanId,
    required this.onSelectPlan,
    required this.onEditPlan,
    required this.onDeletePlan,
    required this.onCreatePlan,
  });

  @override
  Widget build(BuildContext context) {
    if (allPlans.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 38),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: const Color(0xFFECFDF5),
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: const Icon(
                LucideIcons.graduationCap,
                size: 28,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'No Education Plans Yet',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.darkText,
              ),
            ),
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: const Text(
                'Create your first education plan to organize course costs, semester fees and upcoming payments.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.secondaryText,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: onCreatePlan,
              icon: const Icon(LucideIcons.plus, size: 15),
              label: const Text('Create Education Plan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                LucideIcons.bookOpenCheck,
                size: 17,
                color: AppColors.primaryGreen,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'My Education Plans (${filteredPlans.length})',
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (filteredPlans.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: Text(
                  'No education plans match the active search or status filters.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final w = constraints.maxWidth;
                final cols = w >= 920 ? 3 : (w >= 560 ? 2 : 1);
                const spacing = 12.0;
                final cardW = (w - spacing * (cols - 1)) / cols;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: filteredPlans.map((plan) {
                    final selected = plan.id == selectedPlanId;
                    return InkWell(
                      onTap: () => onSelectPlan(plan.id),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: cardW,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFFF0FDF4)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? AppColors.primaryGreen
                                : AppColors.border,
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    plan.studentName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryGreen,
                                    ),
                                  ),
                                ),
                                _PlanStatusChip(status: plan.academicStatus),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              plan.courseName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              plan.institutionName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.secondaryText,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    '${plan.courseDurationYears.toStringAsFixed(0)} Yrs • ${plan.totalSemesters} Semesters',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      tooltip: 'Edit Plan',
                                      icon: const Icon(
                                        LucideIcons.pencil,
                                        size: 14,
                                        color: AppColors.secondaryText,
                                      ),
                                      onPressed: () => onEditPlan(plan),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      tooltip: 'Delete Plan',
                                      icon: const Icon(
                                        LucideIcons.trash2,
                                        size: 14,
                                        color: Color(0xFFDC2626),
                                      ),
                                      onPressed: () => onDeletePlan(plan),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }
}

class SelectedPlanOverviewGrid extends StatelessWidget {
  final PlanCostSnapshot snapshot;
  final VoidCallback onEditPlan;

  const SelectedPlanOverviewGrid({
    super.key,
    required this.snapshot,
    required this.onEditPlan,
  });

  @override
  Widget build(BuildContext context) {
    final plan = snapshot.plan;
    final isCompleted = plan.academicStatus == AcademicPlanStatus.completed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              plan.courseName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.darkText,
                              ),
                            ),
                            _PlanStatusChip(status: plan.academicStatus),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Institution: ${plan.institutionName} • Student: ${plan.studentName}'
                          '${plan.department.isNotEmpty ? ' • ${plan.department}' : ''}'
                          '${plan.location.isNotEmpty ? ' • ${plan.location}' : ''}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: onEditPlan,
                    icon: const Icon(LucideIcons.pencil, size: 14),
                    label: const Text('Edit'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final int cols = w >= 980 ? 3 : (w >= 560 ? 2 : 1);
                  const spacing = 12.0;
                  final cardW = (w - spacing * (cols - 1)) / cols;

                  final cards = [
                    _KpiCard(
                      width: cardW,
                      title: 'Total Course Cost',
                      value: formatEduInr(snapshot.totalPlannedCourseCost),
                      subtitle: snapshot.escalationImpact > 0
                          ? 'With ${plan.annualFeeIncreasePercent.toStringAsFixed(1)}% hike: ${formatEduInr(snapshot.projectedCourseCost)}'
                          : 'Across ${snapshot.totalSemesters} planned semesters',
                      icon: LucideIcons.graduationCap,
                      iconColor: AppColors.primaryGreen,
                      iconBg: const Color(0xFFECFDF5),
                    ),
                    _KpiCard(
                      width: cardW,
                      title: 'Total Fees Paid',
                      value: formatEduInr(snapshot.totalFeesPaid),
                      subtitle: snapshot.totalOverpaymentCredit > 0
                          ? 'Confirmed payments (+${formatEduInr(snapshot.totalOverpaymentCredit)} credit)'
                          : 'Confirmed manual payments only',
                      icon: LucideIcons.checkCircle2,
                      iconColor: const Color(0xFF059669),
                      iconBg: const Color(0xFFDCFCE7),
                      valueColor: const Color(0xFF059669),
                    ),
                    _KpiCard(
                      width: cardW,
                      title: 'Outstanding Fees',
                      value: formatEduInr(snapshot.outstandingCourseCost),
                      subtitle: snapshot.overdueCount > 0
                          ? '${snapshot.overdueCount} overdue (${formatEduInr(snapshot.overdueAmount)})'
                          : 'Remaining unpaid fee obligations',
                      icon: LucideIcons.alertCircle,
                      iconColor: const Color(0xFFDC2626),
                      iconBg: const Color(0xFFFEE2E2),
                      valueColor: snapshot.outstandingCourseCost > 0
                          ? const Color(0xFFDC2626)
                          : const Color(0xFF059669),
                    ),
                    _KpiCard(
                      width: cardW,
                      title: 'Upcoming Payments (30d)',
                      value: formatEduInr(snapshot.upcoming30DaysAmount),
                      subtitle:
                          '${snapshot.upcoming30DaysCount} fee obligations due within 30 days',
                      icon: LucideIcons.calendarClock,
                      iconColor: const Color(0xFFD97706),
                      iconBg: const Color(0xFFFEF3C7),
                    ),
                    _KpiCard(
                      width: cardW,
                      title: 'Funding Available',
                      value: formatEduInr(snapshot.confirmedAvailableFunding),
                      subtitle:
                          'Received: ${formatEduInr(snapshot.confirmedAvailableFunding)} | Expected: ${formatEduInr(snapshot.expectedFutureFunding)}',
                      icon: LucideIcons.landmark,
                      iconColor: AppColors.blue,
                      iconBg: const Color(0xFFDBEAFE),
                      valueColor: AppColors.blue,
                    ),
                    _KpiCard(
                      width: cardW,
                      title: 'Course Completion Progress',
                      value:
                          '${snapshot.completedSemesters} of ${snapshot.totalSemesters} Semesters Completed',
                      subtitle:
                          '${snapshot.completionPercentage.toStringAsFixed(0)}% academic completion',
                      icon: LucideIcons.barChart3,
                      iconColor: const Color(0xFF7C3AED),
                      iconBg: const Color(0xFFF3E8FF),
                      progressFraction: snapshot.completionPercentage / 100.0,
                    ),
                  ];

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: cards,
                  );
                },
              ),
              if (isCompleted) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primaryGreen.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.badgeCheck,
                        size: 20,
                        color: AppColors.primaryGreen,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Course Completed Summary — Final Planned Cost: ${formatEduInr(snapshot.totalPlannedCourseCost)}, Confirmed Paid: ${formatEduInr(snapshot.totalFeesPaid)}, Remaining Balance: ${formatEduInr(snapshot.outstandingCourseCost)}.',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF065F46),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class RecentActivityCard extends StatelessWidget {
  final List<EducationActivityItem> activities;

  const RecentActivityCard({super.key, required this.activities});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                LucideIcons.activity,
                size: 16,
                color: AppColors.primaryGreen,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Recent Updates & Activity',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (activities.isEmpty)
            const Text(
              'No planner updates recorded yet for this education plan.',
              style: TextStyle(fontSize: 12.5, color: AppColors.secondaryText),
            )
          else
            Column(
              children: activities.take(6).map((item) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: item.accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.darkText,
                              ),
                            ),
                            Text(
                              item.subtitle,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final double width;
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final Color? valueColor;
  final double? progressFraction;

  const _KpiCard({
    required this.width,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    this.valueColor,
    this.progressFraction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFEFE),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 16, color: iconColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: valueColor ?? AppColors.darkText,
              ),
            ),
          ),
          if (progressFraction != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progressFraction!.clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: const Color(0xFFEDE9FE),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF7C3AED),
                ),
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanStatusChip extends StatelessWidget {
  final AcademicPlanStatus status;

  const _PlanStatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      AcademicPlanStatus.currentlyStudying => (
        const Color(0xFFECFDF5),
        const Color(0xFF059669),
      ),
      AcademicPlanStatus.completed => (
        const Color(0xFFDBEAFE),
        const Color(0xFF2563EB),
      ),
      AcademicPlanStatus.onHold => (
        const Color(0xFFFEF3C7),
        const Color(0xFFD97706),
      ),
      AcademicPlanStatus.cancelled => (
        const Color(0xFFFEE2E2),
        const Color(0xFFDC2626),
      ),
      AcademicPlanStatus.admissionConfirmed => (
        const Color(0xFFCCFBF1),
        const Color(0xFF0F766E),
      ),
      AcademicPlanStatus.planned => (
        const Color(0xFFF1F5F9),
        const Color(0xFF475569),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
