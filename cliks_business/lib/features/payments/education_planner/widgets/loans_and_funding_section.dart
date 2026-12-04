import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../logic/education_calculators.dart';
import '../models/education_planner_models.dart';

class LoansAndFundingSection extends StatelessWidget {
  final PlanCostSnapshot snapshot;
  final List<EducationLoan> loans;
  final List<LoanDisbursement> disbursements;
  final List<EducationFunding> fundings;
  final VoidCallback onAddLoan;
  final ValueChanged<EducationLoan> onEditLoan;
  final ValueChanged<EducationLoan> onDeleteLoan;
  final VoidCallback onAddDisbursement;
  final ValueChanged<LoanDisbursement> onEditDisbursement;
  final ValueChanged<LoanDisbursement> onDeleteDisbursement;
  final VoidCallback onAddFunding;
  final ValueChanged<EducationFunding> onEditFunding;
  final ValueChanged<EducationFunding> onDeleteFunding;

  const LoansAndFundingSection({
    super.key,
    required this.snapshot,
    required this.loans,
    required this.disbursements,
    required this.fundings,
    required this.onAddLoan,
    required this.onEditLoan,
    required this.onDeleteLoan,
    required this.onAddDisbursement,
    required this.onEditDisbursement,
    required this.onDeleteDisbursement,
    required this.onAddFunding,
    required this.onEditFunding,
    required this.onDeleteFunding,
  });

  @override
  Widget build(BuildContext context) {
    final loanSum = snapshot.loanSummary;
    final fundSum = snapshot.fundingSummary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Education Loan & Disbursement Tracking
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
                        LucideIcons.landmark,
                        size: 16,
                        color: AppColors.blue,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Education Loan & Funding',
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
                        onPressed: loans.isEmpty ? null : onAddDisbursement,
                        icon: const Icon(LucideIcons.calendarPlus, size: 14),
                        label: const Text('Add Disbursement'),
                      ),
                      ElevatedButton.icon(
                        onPressed: onAddLoan,
                        icon: const Icon(LucideIcons.plus, size: 14),
                        label: const Text('Add Loan'),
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
              const SizedBox(height: 6),
              const Text(
                'Tracks loan capacity and disbursement schedule. Loan disbursements do not automatically mark fee obligations as paid.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  _MiniStatPill(
                    label: 'Approved Loan',
                    value: formatEduInr(loanSum.approvedLoanAmount),
                    color: AppColors.darkText,
                  ),
                  _MiniStatPill(
                    label: 'Total Received',
                    value: formatEduInr(loanSum.totalReceived),
                    color: const Color(0xFF059669),
                  ),
                  _MiniStatPill(
                    label: 'Planned Future',
                    value: formatEduInr(loanSum.plannedFutureDisbursements),
                    color: AppColors.blue,
                  ),
                  _MiniStatPill(
                    label: 'Remaining Approved',
                    value: formatEduInr(loanSum.remainingApprovedAmount),
                    color: const Color(0xFF7C3AED),
                  ),
                  if (loanSum.delayedDisbursements > 0)
                    _MiniStatPill(
                      label: 'Delayed',
                      value: formatEduInr(loanSum.delayedDisbursements),
                      color: const Color(0xFFDC2626),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              if (loans.isEmpty)
                const Text(
                  'No education loans added yet.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.secondaryText,
                  ),
                )
              else
                Column(
                  children: loans.map((l) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l.lenderName,
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Approved: ${formatEduInr(l.approvedAmount)}'
                                  '${l.loanReference.isNotEmpty ? ' • Ref: ${l.loanReference}' : ''}'
                                  '${l.interestRate != null ? ' • ${l.interestRate!.toStringAsFixed(2)}% info rate' : ''}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(LucideIcons.pencil, size: 15),
                            onPressed: () => onEditLoan(l),
                          ),
                          IconButton(
                            icon: const Icon(
                              LucideIcons.trash2,
                              size: 15,
                              color: Color(0xFFDC2626),
                            ),
                            onPressed: () => onDeleteLoan(l),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              if (disbursements.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Text(
                  'Disbursement Schedule',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                ...disbursements.map((d) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${d.disbursementName} (${d.status.label})',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Expected: ${formatEduDate(d.expectedDate)} • ${formatEduInr(d.amount)}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(LucideIcons.pencil, size: 14),
                          onPressed: () => onEditDisbursement(d),
                        ),
                        IconButton(
                          icon: const Icon(
                            LucideIcons.trash2,
                            size: 14,
                            color: Color(0xFFDC2626),
                          ),
                          onPressed: () => onDeleteDisbursement(d),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 2. Scholarships & Financial Assistance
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
                        LucideIcons.award,
                        size: 16,
                        color: Color(0xFF7C3AED),
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Scholarships & Financial Assistance',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkText,
                          ),
                        ),
                      ),
                    ],
                  );
                  final addBtn = ElevatedButton.icon(
                    onPressed: onAddFunding,
                    icon: const Icon(LucideIcons.plus, size: 14),
                    label: const Text('Add Funding Source'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                    ),
                  );
                  if (c.maxWidth < 520) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [title, const SizedBox(height: 10), addBtn],
                    );
                  }
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: title),
                      addBtn,
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  _MiniStatPill(
                    label: 'Total Approved',
                    value: formatEduInr(fundSum.totalApproved),
                    color: AppColors.darkText,
                  ),
                  _MiniStatPill(
                    label: 'Confirmed Received',
                    value: formatEduInr(fundSum.totalConfirmedReceived),
                    color: const Color(0xFF059669),
                  ),
                  _MiniStatPill(
                    label: 'Expected Remaining',
                    value: formatEduInr(fundSum.expectedRemaining),
                    color: const Color(0xFFD97706),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (fundings.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 22),
                  child: Center(
                    child: Column(
                      children: [
                        Text(
                          'No Funding Records',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkText,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Add education loans, scholarships or other funding sources to track your course funding.',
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
                Column(
                  children: fundings.map((f) {
                    final rec =
                        EducationFundingCalculator.confirmedReceivedForRecord(
                          f,
                        );
                    final exp =
                        EducationFundingCalculator.expectedRemainingForRecord(
                          f,
                        );
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDFEFE),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${f.fundingName} • ${f.fundingType.label}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  'Status: ${f.status.label} • Approved: ${formatEduInr(f.approvedAmount)} • Received: ${formatEduInr(rec)} • Expected: ${formatEduInr(exp)}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(LucideIcons.pencil, size: 15),
                            onPressed: () => onEditFunding(f),
                          ),
                          IconButton(
                            icon: const Icon(
                              LucideIcons.trash2,
                              size: 15,
                              color: Color(0xFFDC2626),
                            ),
                            onPressed: () => onDeleteFunding(f),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniStatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniStatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
