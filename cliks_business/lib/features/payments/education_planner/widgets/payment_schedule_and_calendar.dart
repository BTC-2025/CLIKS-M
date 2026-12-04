import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../logic/education_calculators.dart';
import '../models/education_planner_models.dart';

void showPaymentHistoryModal({
  required BuildContext context,
  required FeeObligationSummary obligation,
  required ValueChanged<EducationPayment> onEditPayment,
  required ValueChanged<EducationPayment> onCancelPayment,
}) {
  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540, maxHeight: 580),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 14),
              decoration: const BoxDecoration(
                color: Color(0xFFF0FDF4),
                borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  const Icon(
                    LucideIcons.history,
                    size: 18,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${obligation.fee.feeName}: ${formatEduInr(obligation.fee.amount)}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Total Paid: ${formatEduInr(obligation.confirmedPaid)} • Outstanding: ${formatEduInr(obligation.remainingAmount)} • Status: ${obligation.status.label}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.x, size: 18),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: obligation.history.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(28),
                      child: Center(
                        child: Text(
                          'No payment entries recorded for this fee yet.',
                          style: TextStyle(color: AppColors.secondaryText),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      shrinkWrap: true,
                      itemCount: obligation.history.length,
                      separatorBuilder: (_, _) =>
                          const Divider(height: 16, color: AppColors.border),
                      itemBuilder: (context, idx) {
                        final p = obligation.history[idx];
                        return Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Payment ${idx + 1}: ${formatEduInr(p.amount)} (${p.status.label})',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      decoration:
                                          p.status ==
                                              EducationPaymentRecordStatus
                                                  .cancelled
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Payment Date: ${formatEduDate(p.paymentDate)} • ${p.paymentMethod.label}'
                                    '${p.referenceNumber.isNotEmpty ? ' • Ref: ${p.referenceNumber}' : ''}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (p.status !=
                                EducationPaymentRecordStatus.cancelled) ...[
                              IconButton(
                                tooltip: 'Edit Entry',
                                icon: const Icon(LucideIcons.pencil, size: 15),
                                onPressed: () {
                                  Navigator.of(ctx).pop();
                                  onEditPayment(p);
                                },
                              ),
                              IconButton(
                                tooltip: 'Cancel Entry',
                                icon: const Icon(
                                  LucideIcons.ban,
                                  size: 15,
                                  color: Color(0xFFDC2626),
                                ),
                                onPressed: () {
                                  Navigator.of(ctx).pop();
                                  onCancelPayment(p);
                                },
                              ),
                            ],
                          ],
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              child: Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Close'),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class PaymentScheduleAndCalendarSection extends StatefulWidget {
  final PlanCostSnapshot snapshot;
  final List<EducationSemester> semesters;
  final List<FeeObligationSummary> obligations;
  final ReminderLeadDays reminderPreference;
  final ValueChanged<ReminderLeadDays> onReminderChanged;
  final ValueChanged<FeeObligationSummary> onRecordPayment;
  final ValueChanged<FeeObligationSummary> onViewHistory;

  const PaymentScheduleAndCalendarSection({
    super.key,
    required this.snapshot,
    required this.semesters,
    required this.obligations,
    required this.reminderPreference,
    required this.onReminderChanged,
    required this.onRecordPayment,
    required this.onViewHistory,
  });

  @override
  State<PaymentScheduleAndCalendarSection> createState() =>
      _PaymentScheduleAndCalendarSectionState();
}

class _PaymentScheduleAndCalendarSectionState
    extends State<PaymentScheduleAndCalendarSection> {
  String _semesterFilterId = '';
  FeePaymentStatus? _statusFilter;
  late DateTime _calendarMonth;
  DateTime? _selectedCalendarDay;

  @override
  void initState() {
    super.initState();
    final firstDue = widget.obligations
        .where((o) => o.fee.dueDate != null)
        .map((o) => o.fee.dueDate!)
        .firstOrNull;
    final base = firstDue ?? DateTime.now();
    _calendarMonth = DateTime(base.year, base.month, 1);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.obligations.where((o) {
      if (_semesterFilterId.isNotEmpty &&
          o.fee.semesterId != _semesterFilterId) {
        return false;
      }
      if (_statusFilter != null && o.status != _statusFilter) return false;
      return true;
    }).toList();

    final daySelectedObligations = _selectedCalendarDay == null
        ? const <FeeObligationSummary>[]
        : EducationExpiryAndDueDateCalculator.obligationsForDate(
            _selectedCalendarDay!,
            widget.obligations,
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Payment Schedule Table Card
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
                  const title = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.calendarCheck,
                        size: 16,
                        color: AppColors.primaryGreen,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Payment Schedule',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkText,
                          ),
                        ),
                      ),
                    ],
                  );
                  final filters = Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      DropdownButtonHideUnderline(
                        child: Container(
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButton<String>(
                            value: _semesterFilterId,
                            isDense: true,
                            items: [
                              const DropdownMenuItem(
                                value: '',
                                child: Text(
                                  'All Semesters',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                              ...widget.semesters.map(
                                (s) => DropdownMenuItem(
                                  value: s.id,
                                  child: Text(
                                    s.semesterName,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (v) =>
                                setState(() => _semesterFilterId = v ?? ''),
                          ),
                        ),
                      ),
                      DropdownButtonHideUnderline(
                        child: Container(
                          height: 36,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: DropdownButton<FeePaymentStatus?>(
                            value: _statusFilter,
                            isDense: true,
                            items: [
                              const DropdownMenuItem(
                                value: null,
                                child: Text(
                                  'All Statuses',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                              ...FeePaymentStatus.values.map(
                                (st) => DropdownMenuItem(
                                  value: st,
                                  child: Text(
                                    st.label,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (v) => setState(() => _statusFilter = v),
                          ),
                        ),
                      ),
                    ],
                  );
                  if (c.maxWidth < 740) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [title, const SizedBox(height: 10), filters],
                    );
                  }
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: title),
                      filters,
                    ],
                  );
                },
              ),
              const SizedBox(height: 6),
              const Text(
                'Manual record-keeping schedule. Recording a payment updates local ledger totals only without initiating any bank transaction.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28),
                  child: Center(
                    child: Column(
                      children: [
                        Text(
                          'No Upcoming Payments',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkText,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'There are no education fee payments due in the selected period.',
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
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: WidgetStateProperty.all(
                      const Color(0xFFF8FAFC),
                    ),
                    columns: const [
                      DataColumn(label: Text('Fee')),
                      DataColumn(label: Text('Semester')),
                      DataColumn(label: Text('Amount'), numeric: true),
                      DataColumn(label: Text('Due Date')),
                      DataColumn(label: Text('Paid'), numeric: true),
                      DataColumn(label: Text('Remaining'), numeric: true),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: filtered.map((ob) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Text(
                              ob.fee.feeName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          DataCell(Text(ob.semester?.semesterName ?? '—')),
                          DataCell(Text(formatEduInr(ob.fee.amount))),
                          DataCell(Text(formatEduDate(ob.fee.dueDate))),
                          DataCell(
                            Text(
                              formatEduInr(ob.confirmedPaid),
                              style: const TextStyle(
                                color: Color(0xFF059669),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              formatEduInr(ob.remainingAmount),
                              style: TextStyle(
                                color: ob.remainingAmount > 0
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFF059669),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              ob.status.label,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: ob.status == FeePaymentStatus.overdue
                                    ? const Color(0xFFDC2626)
                                    : (ob.status == FeePaymentStatus.paid
                                          ? const Color(0xFF059669)
                                          : AppColors.darkText),
                              ),
                            ),
                          ),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (ob.remainingAmount > 0 &&
                                    !ob.fee.isCancelled)
                                  TextButton(
                                    onPressed: () => widget.onRecordPayment(ob),
                                    child: const Text('Record Pay'),
                                  ),
                                TextButton(
                                  onPressed: () => widget.onViewHistory(ob),
                                  child: const Text('History'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 2. Upcoming Education Payments Monthly Calendar + Reminder Preferences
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
                  const title = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        LucideIcons.calendarDays,
                        size: 16,
                        color: AppColors.primaryGreen,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Upcoming Education Payments',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkText,
                          ),
                        ),
                      ),
                    ],
                  );
                  final monthCtrl = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(LucideIcons.chevronLeft, size: 17),
                        onPressed: () => setState(() {
                          _calendarMonth = DateTime(
                            _calendarMonth.year,
                            _calendarMonth.month - 1,
                            1,
                          );
                        }),
                      ),
                      Text(
                        _monthYearLabel(_calendarMonth),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(LucideIcons.chevronRight, size: 17),
                        onPressed: () => setState(() {
                          _calendarMonth = DateTime(
                            _calendarMonth.year,
                            _calendarMonth.month + 1,
                            1,
                          );
                        }),
                      ),
                    ],
                  );
                  if (c.maxWidth < 500) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [title, monthCtrl],
                    );
                  }
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [title, monthCtrl],
                  );
                },
              ),
              const SizedBox(height: 10),
              _buildMonthGrid(),
              if (_selectedCalendarDay != null) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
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
                        'Obligations due on ${formatEduDate(_selectedCalendarDay)}:',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (daySelectedObligations.isEmpty)
                        const Text(
                          'No fee obligations due on this date.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                        )
                      else
                        ...daySelectedObligations.map(
                          (o) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              '• ${o.fee.feeName} (${o.semester?.semesterName ?? 'Semester'}) — Due: ${formatEduInr(o.remainingAmount)} [${o.status.label}]',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              // Informational Reminder Preference (in-memory UI only)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Reminder Preference (In-Memory UI Preference)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E40AF),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: ReminderLeadDays.values.map((lead) {
                        final active = widget.reminderPreference == lead;
                        return ChoiceChip(
                          label: Text(lead.label),
                          selected: active,
                          onSelected: (_) => widget.onReminderChanged(lead),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Stored in memory only for this session. Real push/email reminders require future backend notification integration.',
                      style: TextStyle(fontSize: 11, color: Color(0xFF1E3A8A)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMonthGrid() {
    final firstDay = _calendarMonth;
    final daysInMonth = DateTime(firstDay.year, firstDay.month + 1, 0).day;
    final startOffset = (firstDay.weekday - DateTime.monday) % 7;
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Column(
      children: [
        Row(
          children: weekdays
              .map(
                (d) => Expanded(
                  child: Center(
                    child: Text(
                      d,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 6),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: startOffset + daysInMonth,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1.25,
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
          ),
          itemBuilder: (context, index) {
            if (index < startOffset) return const SizedBox.shrink();
            final dayNum = index - startOffset + 1;
            final date = DateTime(firstDay.year, firstDay.month, dayNum);
            final obs = EducationExpiryAndDueDateCalculator.obligationsForDate(
              date,
              widget.obligations,
            );
            final hasOverdue = obs.any(
              (o) => o.status == FeePaymentStatus.overdue,
            );
            final hasDue = obs.isNotEmpty;
            final isSelected =
                _selectedCalendarDay != null &&
                dateOnly(_selectedCalendarDay!) == dateOnly(date);

            return InkWell(
              onTap: () => setState(() => _selectedCalendarDay = date),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primaryGreen.withValues(alpha: 0.14)
                      : (hasDue ? const Color(0xFFF8FAFC) : Colors.transparent),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primaryGreen
                        : (hasDue ? AppColors.border : Colors.transparent),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$dayNum',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: hasDue ? FontWeight.w800 : FontWeight.w500,
                        color: AppColors.darkText,
                      ),
                    ),
                    if (hasDue)
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: hasOverdue
                              ? const Color(0xFFDC2626)
                              : AppColors.primaryGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  String _monthYearLabel(DateTime d) {
    const names = [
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
    return '${names[d.month - 1]} ${d.year}';
  }
}
