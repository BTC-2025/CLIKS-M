import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../logic/education_calculators.dart';
import '../models/education_planner_models.dart';

class SemesterAndFeeSection extends StatefulWidget {
  final PlanCostSnapshot snapshot;
  final List<EducationSemester> semesters;
  final List<FeeObligationSummary> filteredObligations;
  final VoidCallback onAddSemester;
  final ValueChanged<EducationSemester> onEditSemester;
  final ValueChanged<EducationSemester> onDeleteSemester;
  final ValueChanged<String?> onAddFee;
  final ValueChanged<EducationFee> onEditFee;
  final ValueChanged<EducationFee> onDeleteFee;
  final ValueChanged<FeeObligationSummary> onRecordPayment;
  final ValueChanged<FeeObligationSummary> onViewHistory;

  const SemesterAndFeeSection({
    super.key,
    required this.snapshot,
    required this.semesters,
    required this.filteredObligations,
    required this.onAddSemester,
    required this.onEditSemester,
    required this.onDeleteSemester,
    required this.onAddFee,
    required this.onEditFee,
    required this.onDeleteFee,
    required this.onRecordPayment,
    required this.onViewHistory,
  });

  @override
  State<SemesterAndFeeSection> createState() => _SemesterAndFeeSectionState();
}

class _SemesterAndFeeSectionState extends State<SemesterAndFeeSection> {
  String? _focusedSemesterId;
  int _selectedYearFilter = 0; // 0 = All years
  bool _sortAscBySemester = true;

  @override
  Widget build(BuildContext context) {
    final s = widget.snapshot;
    final summaries = [...s.semesterSummaries];
    if (!_sortAscBySemester) {
      summaries.sort(
        (a, b) =>
            b.semester.semesterNumber.compareTo(a.semester.semesterNumber),
      );
    }

    final totalTuition = summaries.fold<double>(
      0.0,
      (x, r) => x + r.tuitionTotal,
    );
    final totalOther = summaries.fold<double>(
      0.0,
      (x, r) => x + r.otherFeesTotal,
    );
    final totalFees = summaries.fold<double>(0.0, (x, r) => x + r.totalFees);
    final totalPaid = summaries.fold<double>(0.0, (x, r) => x + r.paidAmount);
    final totalOut = summaries.fold<double>(
      0.0,
      (x, r) => x + r.outstandingAmount,
    );

    final visibleObligations = widget.filteredObligations.where((ob) {
      if (_focusedSemesterId != null &&
          ob.fee.semesterId != _focusedSemesterId) {
        return false;
      }
      if (_selectedYearFilter > 0 &&
          ob.fee.academicYearNumber != _selectedYearFilter) {
        return false;
      }
      return true;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Academic Year Overview
        if (s.academicYearRows.isNotEmpty) ...[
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
                const Row(
                  children: [
                    Icon(
                      LucideIcons.calendarRange,
                      size: 16,
                      color: AppColors.primaryGreen,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Academic Year Overview',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ChoiceChip(
                      label: const Text('All Years'),
                      selected: _selectedYearFilter == 0,
                      onSelected: (_) =>
                          setState(() => _selectedYearFilter = 0),
                    ),
                    ...s.academicYearRows.map(
                      (y) => ChoiceChip(
                        label: Text('Year ${y.academicYearNumber}'),
                        selected: _selectedYearFilter == y.academicYearNumber,
                        onSelected: (_) => setState(
                          () => _selectedYearFilter = y.academicYearNumber,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      const Color(0xFFF8FAFC),
                    ),
                    columns: const [
                      DataColumn(label: Text('Academic Year')),
                      DataColumn(label: Text('Total Fees'), numeric: true),
                      DataColumn(label: Text('Paid'), numeric: true),
                      DataColumn(label: Text('Outstanding'), numeric: true),
                      DataColumn(
                        label: Text('Confirmed Funding'),
                        numeric: true,
                      ),
                      DataColumn(
                        label: Text('Expected Funding'),
                        numeric: true,
                      ),
                      DataColumn(label: Text('Due Next 30d'), numeric: true),
                    ],
                    rows: s.academicYearRows.map((row) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Text(
                              'Year ${row.academicYearNumber}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          DataCell(Text(formatEduInr(row.plannedFees))),
                          DataCell(
                            Text(
                              formatEduInr(row.confirmedPaid),
                              style: const TextStyle(
                                color: Color(0xFF059669),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              formatEduInr(row.outstandingFees),
                              style: TextStyle(
                                color: row.outstandingFees > 0
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFF059669),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          DataCell(Text(formatEduInr(row.confirmedFunding))),
                          DataCell(Text(formatEduInr(row.expectedFunding))),
                          DataCell(Text(formatEduInr(row.upcomingDueAmount))),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // 2. Semester & Academic Year Management + Semester Financial Overview Table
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
              LayoutBuilder(
                builder: (context, c) {
                  final title = const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.layers,
                        size: 16,
                        color: AppColors.primaryGreen,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Semester Financial Overview',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkText,
                          ),
                        ),
                      ),
                    ],
                  );
                  final actions = Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => setState(
                          () => _sortAscBySemester = !_sortAscBySemester,
                        ),
                        icon: const Icon(LucideIcons.arrowUpDown, size: 14),
                        label: Text(
                          _sortAscBySemester ? 'Sem 1 → N' : 'Sem N → 1',
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: widget.onAddSemester,
                        icon: const Icon(LucideIcons.plus, size: 14),
                        label: const Text('Add Semester'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  );
                  if (c.maxWidth < 560) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [title, const SizedBox(height: 10), actions],
                    );
                  }
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: title),
                      actions,
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              if (summaries.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      'No semesters configured yet. Click "Add Semester" to structure your academic timeline.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ),
                )
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      const Color(0xFFF8FAFC),
                    ),
                    columns: const [
                      DataColumn(label: Text('Semester')),
                      DataColumn(label: Text('Academic Stage')),
                      DataColumn(label: Text('Tuition'), numeric: true),
                      DataColumn(label: Text('Other Fees'), numeric: true),
                      DataColumn(label: Text('Total Fees'), numeric: true),
                      DataColumn(label: Text('Paid'), numeric: true),
                      DataColumn(label: Text('Outstanding'), numeric: true),
                      DataColumn(label: Text('Due Date')),
                      DataColumn(label: Text('Fee Status')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: [
                      ...summaries.map((row) {
                        final sem = row.semester;
                        final focused = _focusedSemesterId == sem.id;
                        return DataRow(
                          selected: focused,
                          onSelectChanged: (_) {
                            setState(
                              () =>
                                  _focusedSemesterId = focused ? null : sem.id,
                            );
                          },
                          cells: [
                            DataCell(
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sem.semesterName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    sem.academicYearLabel,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            DataCell(Text(sem.academicStatus.label)),
                            DataCell(Text(formatEduInr(row.tuitionTotal))),
                            DataCell(Text(formatEduInr(row.otherFeesTotal))),
                            DataCell(
                              Text(
                                formatEduInr(row.totalFees),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                formatEduInr(row.paidAmount),
                                style: const TextStyle(
                                  color: Color(0xFF059669),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                formatEduInr(row.outstandingAmount),
                                style: TextStyle(
                                  color: row.outstandingAmount > 0
                                      ? const Color(0xFFDC2626)
                                      : const Color(0xFF059669),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            DataCell(Text(formatEduDate(sem.feeDueDate))),
                            DataCell(
                              _PaymentStatusBadge(status: row.paymentStatus),
                            ),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Add Fee to Semester',
                                    icon: const Icon(
                                      LucideIcons.plusCircle,
                                      size: 16,
                                      color: AppColors.primaryGreen,
                                    ),
                                    onPressed: () => widget.onAddFee(sem.id),
                                  ),
                                  IconButton(
                                    tooltip: 'Edit Semester',
                                    icon: const Icon(
                                      LucideIcons.pencil,
                                      size: 15,
                                      color: AppColors.secondaryText,
                                    ),
                                    onPressed: () => widget.onEditSemester(sem),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete Semester',
                                    icon: const Icon(
                                      LucideIcons.trash2,
                                      size: 15,
                                      color: Color(0xFFDC2626),
                                    ),
                                    onPressed: () =>
                                        widget.onDeleteSemester(sem),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }),
                      DataRow(
                        color: WidgetStateProperty.all(const Color(0xFFF0FDF4)),
                        cells: [
                          const DataCell(
                            Text(
                              'Total',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                          const DataCell(Text('—')),
                          DataCell(
                            Text(
                              formatEduInr(totalTuition),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              formatEduInr(totalOther),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              formatEduInr(totalFees),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              formatEduInr(totalPaid),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF059669),
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              formatEduInr(totalOut),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFDC2626),
                              ),
                            ),
                          ),
                          const DataCell(Text('')),
                          const DataCell(Text('')),
                          const DataCell(Text('')),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3. Fee Structure & Expense Management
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
              LayoutBuilder(
                builder: (context, c) {
                  final title = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Fee Structure & Expense Management',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkText,
                        ),
                      ),
                      if (_focusedSemesterId != null)
                        TextButton.icon(
                          onPressed: () =>
                              setState(() => _focusedSemesterId = null),
                          icon: const Icon(LucideIcons.x, size: 13),
                          label: const Text('Clear selected semester filter'),
                        ),
                    ],
                  );
                  final addFeeBtn = ElevatedButton.icon(
                    onPressed: widget.semesters.isEmpty
                        ? null
                        : () => widget.onAddFee(_focusedSemesterId),
                    icon: const Icon(LucideIcons.plus, size: 14),
                    label: const Text('Add Fee Component'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                    ),
                  );
                  if (c.maxWidth < 540) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [title, const SizedBox(height: 10), addFeeBtn],
                    );
                  }
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: title),
                      addFeeBtn,
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              if (visibleObligations.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Column(
                      children: [
                        Text(
                          'No Fee Records Yet',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkText,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Add tuition, examination, hostel or other educational fee components.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: visibleObligations.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final ob = visibleObligations[idx];
                    final f = ob.fee;
                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDFEFE),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: LayoutBuilder(
                        builder: (context, c) {
                          final info = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    f.feeName,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.darkText,
                                    ),
                                  ),
                                  _PaymentStatusBadge(status: ob.status),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      f.displayCategory,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    f.isMandatory ? 'Mandatory' : 'Optional',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.secondaryText,
                                    ),
                                  ),
                                  if (f.isRecurring)
                                    const Text(
                                      '• Recurring',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryGreen,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${ob.semester?.semesterName ?? 'Semester'} (Year ${f.academicYearNumber}) • Due ${formatEduDate(f.dueDate)} • Paid ${formatEduInr(ob.confirmedPaid)} • Remaining ${formatEduInr(ob.remainingAmount)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                            ],
                          );

                          final actions = Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                formatEduInr(f.amount),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.darkText,
                                ),
                              ),
                              if (ob.remainingAmount > 0 && !f.isCancelled)
                                ElevatedButton(
                                  onPressed: () => widget.onRecordPayment(ob),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryGreen,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                  ),
                                  child: const Text(
                                    'Record Payment',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ),
                              OutlinedButton(
                                onPressed: () => widget.onViewHistory(ob),
                                child: Text(
                                  'History (${ob.history.length})',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Edit Fee',
                                icon: const Icon(LucideIcons.pencil, size: 15),
                                onPressed: () => widget.onEditFee(f),
                              ),
                              IconButton(
                                tooltip: 'Delete Fee',
                                icon: const Icon(
                                  LucideIcons.trash2,
                                  size: 15,
                                  color: Color(0xFFDC2626),
                                ),
                                onPressed: () => widget.onDeleteFee(f),
                              ),
                            ],
                          );

                          if (c.maxWidth < 740) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                info,
                                const SizedBox(height: 10),
                                actions,
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: info),
                              const SizedBox(width: 12),
                              actions,
                            ],
                          );
                        },
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PaymentStatusBadge extends StatelessWidget {
  final FeePaymentStatus status;

  const _PaymentStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      FeePaymentStatus.paid => (
        const Color(0xFFDCFCE7),
        const Color(0xFF059669),
      ),
      FeePaymentStatus.partiallyPaid => (
        const Color(0xFFFEF3C7),
        const Color(0xFFD97706),
      ),
      FeePaymentStatus.overdue => (
        const Color(0xFFFEE2E2),
        const Color(0xFFDC2626),
      ),
      FeePaymentStatus.due => (
        const Color(0xFFFFEDD5),
        const Color(0xFFEA580C),
      ),
      FeePaymentStatus.upcoming => (
        const Color(0xFFDBEAFE),
        const Color(0xFF2563EB),
      ),
      FeePaymentStatus.cancelled => (
        const Color(0xFFF1F5F9),
        const Color(0xFF64748B),
      ),
      FeePaymentStatus.planned => (
        const Color(0xFFF3E8FF),
        const Color(0xFF7C3AED),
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
