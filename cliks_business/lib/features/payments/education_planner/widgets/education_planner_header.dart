import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../models/education_planner_models.dart';

class EducationPlannerHeader extends StatelessWidget {
  final TextEditingController searchController;
  final AcademicPlanStatus? academicStatusFilter;
  final FeePaymentStatus? paymentStatusFilter;
  final FundingStatus? fundingStatusFilter;
  final EducationDateFilter dateFilter;
  final DateTimeRange? customRange;
  final bool hasActiveFilters;
  final VoidCallback onAddPlan;
  final VoidCallback onSearchChanged;
  final ValueChanged<AcademicPlanStatus?> onAcademicFilterChanged;
  final ValueChanged<FeePaymentStatus?> onPaymentFilterChanged;
  final ValueChanged<FundingStatus?> onFundingFilterChanged;
  final ValueChanged<EducationDateFilter> onDateFilterChanged;
  final VoidCallback onPickCustomRange;
  final VoidCallback onClearFilters;

  const EducationPlannerHeader({
    super.key,
    required this.searchController,
    required this.academicStatusFilter,
    required this.paymentStatusFilter,
    required this.fundingStatusFilter,
    required this.dateFilter,
    required this.customRange,
    required this.hasActiveFilters,
    required this.onAddPlan,
    required this.onSearchChanged,
    required this.onAcademicFilterChanged,
    required this.onPaymentFilterChanged,
    required this.onFundingFilterChanged,
    required this.onDateFilterChanged,
    required this.onPickCustomRange,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    final compact = screenW < 640;

    final titleBlock = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primaryGreen,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: const Icon(
            LucideIcons.graduationCap,
            size: 22,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Education Fee & Semester Planner',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: AppColors.darkText,
                  letterSpacing: -0.3,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Plan your education expenses, manage semester payments and understand the total cost of completing your course.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.secondaryText,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final addButton = ElevatedButton.icon(
      onPressed: onAddPlan,
      icon: const Icon(LucideIcons.plus, size: 16),
      label: const Text(
        'Add Education Plan',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    return Container(
      padding: EdgeInsets.all(compact ? 14 : 20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (compact) ...[
            titleBlock,
            const SizedBox(height: 12),
            addButton,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: titleBlock),
                const SizedBox(width: 16),
                addButton,
              ],
            ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: constraints.maxWidth < 680
                        ? constraints.maxWidth
                        : 320,
                    height: 40,
                    child: TextField(
                      controller: searchController,
                      onChanged: (_) => onSearchChanged(),
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText:
                            'Search student, college, course, fee, ref...',
                        hintStyle: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.secondaryText,
                        ),
                        prefixIcon: const Icon(
                          LucideIcons.search,
                          size: 15,
                          color: AppColors.secondaryText,
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ),
                    ),
                  ),
                  _FilterDropdownPill<AcademicPlanStatus?>(
                    icon: LucideIcons.graduationCap,
                    label: academicStatusFilter?.label ?? 'All Academic Status',
                    value: academicStatusFilter,
                    items: const [
                      DropdownMenuItem(
                        value: null,
                        child: Text('All Academic Status'),
                      ),
                      DropdownMenuItem(
                        value: AcademicPlanStatus.planned,
                        child: Text('Planned'),
                      ),
                      DropdownMenuItem(
                        value: AcademicPlanStatus.admissionConfirmed,
                        child: Text('Admission Confirmed'),
                      ),
                      DropdownMenuItem(
                        value: AcademicPlanStatus.currentlyStudying,
                        child: Text('Currently Studying'),
                      ),
                      DropdownMenuItem(
                        value: AcademicPlanStatus.onHold,
                        child: Text('On Hold'),
                      ),
                      DropdownMenuItem(
                        value: AcademicPlanStatus.completed,
                        child: Text('Completed'),
                      ),
                      DropdownMenuItem(
                        value: AcademicPlanStatus.cancelled,
                        child: Text('Cancelled'),
                      ),
                    ],
                    onChanged: onAcademicFilterChanged,
                  ),
                  _FilterDropdownPill<FeePaymentStatus?>(
                    icon: LucideIcons.creditCard,
                    label: paymentStatusFilter?.label ?? 'All Payment Status',
                    value: paymentStatusFilter,
                    items: const [
                      DropdownMenuItem(
                        value: null,
                        child: Text('All Payment Status'),
                      ),
                      DropdownMenuItem(
                        value: FeePaymentStatus.upcoming,
                        child: Text('Upcoming'),
                      ),
                      DropdownMenuItem(
                        value: FeePaymentStatus.due,
                        child: Text('Due'),
                      ),
                      DropdownMenuItem(
                        value: FeePaymentStatus.partiallyPaid,
                        child: Text('Partially Paid'),
                      ),
                      DropdownMenuItem(
                        value: FeePaymentStatus.paid,
                        child: Text('Paid'),
                      ),
                      DropdownMenuItem(
                        value: FeePaymentStatus.overdue,
                        child: Text('Overdue'),
                      ),
                    ],
                    onChanged: onPaymentFilterChanged,
                  ),
                  _FilterDropdownPill<FundingStatus?>(
                    icon: LucideIcons.award,
                    label: fundingStatusFilter?.label ?? 'All Funding Status',
                    value: fundingStatusFilter,
                    items: const [
                      DropdownMenuItem(
                        value: null,
                        child: Text('All Funding Status'),
                      ),
                      DropdownMenuItem(
                        value: FundingStatus.approved,
                        child: Text('Approved'),
                      ),
                      DropdownMenuItem(
                        value: FundingStatus.expected,
                        child: Text('Expected'),
                      ),
                      DropdownMenuItem(
                        value: FundingStatus.received,
                        child: Text('Received'),
                      ),
                    ],
                    onChanged: onFundingFilterChanged,
                  ),
                  _FilterDropdownPill<EducationDateFilter>(
                    icon: LucideIcons.calendar,
                    label:
                        dateFilter == EducationDateFilter.customRange &&
                            customRange != null
                        ? '${customRange!.start.day}/${customRange!.start.month}–${customRange!.end.day}/${customRange!.end.month}'
                        : dateFilter.label,
                    value: dateFilter,
                    items: EducationDateFilter.values
                        .map(
                          (f) =>
                              DropdownMenuItem(value: f, child: Text(f.label)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v == null) return;
                      if (v == EducationDateFilter.customRange) {
                        onPickCustomRange();
                      } else {
                        onDateFilterChanged(v);
                      }
                    },
                  ),
                  if (hasActiveFilters)
                    TextButton.icon(
                      onPressed: onClearFilters,
                      icon: const Icon(LucideIcons.rotateCcw, size: 14),
                      label: const Text('Clear Filters'),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFDC2626),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FilterDropdownPill<T> extends StatelessWidget {
  final IconData icon;
  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _FilterDropdownPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: AppColors.secondaryText),
            const SizedBox(width: 6),
            DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                value: value,
                isDense: true,
                icon: const Icon(
                  LucideIcons.chevronDown,
                  size: 14,
                  color: AppColors.secondaryText,
                ),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkText,
                ),
                items: items,
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
