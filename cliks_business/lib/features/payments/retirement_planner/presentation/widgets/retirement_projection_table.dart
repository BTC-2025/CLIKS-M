import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/retirement_calculator.dart';
import '../../models/retirement_projection_result.dart';
import 'retirement_planner_theme.dart';

class RetirementProjectionTable extends StatelessWidget {
  final RetirementProjectionResult result;
  final bool isMobile;

  const RetirementProjectionTable({
    super.key,
    required this.result,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: RetirementPlannerTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                LucideIcons.table,
                size: 17,
                color: RetirementPlannerTheme.forestGreen,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your Wealth Journey',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: RetirementPlannerTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Year-by-year accumulation from Age ${result.inputs.currentAge} to Age ${result.inputs.retirementAge} (${result.yearsUntilRetirement} years)',
            style: const TextStyle(
              fontSize: 12,
              color: RetirementPlannerTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 38,
              dataRowMinHeight: 36,
              dataRowMaxHeight: 42,
              columnSpacing: isMobile ? 18 : 26,
              headingRowColor: WidgetStateProperty.all(
                RetirementPlannerTheme.mainCanvas,
              ),
              columns: const [
                DataColumn(label: Text('Age')),
                DataColumn(label: Text('Year')),
                DataColumn(label: Text('Monthly Contribution')),
                DataColumn(label: Text('Total Invested')),
                DataColumn(label: Text('Estimated Wealth')),
              ],
              rows: result.yearRows.map((row) {
                final isFinal = row.yearNumber == result.yearsUntilRetirement;
                return DataRow(
                  color: isFinal
                      ? WidgetStateProperty.all(
                          RetirementPlannerTheme.mintBg.withValues(alpha: 0.65),
                        )
                      : null,
                  cells: [
                    DataCell(
                      Text(
                        '${row.age}',
                        style: TextStyle(
                          fontWeight: isFinal
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                    DataCell(Text(row.yearLabel)),
                    DataCell(
                      Text(
                        row.yearNumber == 0
                            ? '—'
                            : RetirementCalculator.formatInr(
                                row.monthlyContribution,
                              ),
                      ),
                    ),
                    DataCell(
                      Text(RetirementCalculator.formatInr(row.totalInvested)),
                    ),
                    DataCell(
                      Text(
                        RetirementCalculator.formatInr(row.estimatedWealth),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: isFinal
                              ? RetirementPlannerTheme.forestGreen
                              : RetirementPlannerTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
