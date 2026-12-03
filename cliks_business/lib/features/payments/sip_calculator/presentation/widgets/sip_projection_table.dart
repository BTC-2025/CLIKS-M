import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/investment_projection_generator.dart';
import '../../models/sip_calculation_result.dart';
import '../../models/sip_calculator_inputs.dart';
import 'sip_calculator_theme.dart';

class SipProjectionTable extends StatelessWidget {
  final SipCalculationResult result;
  final bool isMobile;

  const SipProjectionTable({
    super.key,
    required this.result,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final isSip = result.inputs.mode == SipCalculatorMode.sip;
    final completedYears = result.yearProjections
        .where((y) => y.year > 0)
        .toList();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: SipCalculatorTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                LucideIcons.table,
                size: 17,
                color: SipCalculatorTheme.forestGreen,
              ),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Your Investment Journey',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: SipCalculatorTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            isSip
                ? 'Year-by-year SIP contributions, invested capital & estimated portfolio value (${result.inputs.investmentYears} years)'
                : 'Year-by-year compound growth from initial lump sum (${result.inputs.investmentYears} years)',
            style: const TextStyle(
              fontSize: 12,
              color: SipCalculatorTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 38,
              dataRowMinHeight: 36,
              dataRowMaxHeight: 42,
              columnSpacing: isMobile ? 18 : 24,
              headingRowColor: WidgetStateProperty.all(
                SipCalculatorTheme.mainCanvas,
              ),
              columns: isSip
                  ? const [
                      DataColumn(label: Text('Year')),
                      DataColumn(label: Text('Monthly SIP'), numeric: true),
                      DataColumn(
                        label: Text('Annual Contribution'),
                        numeric: true,
                      ),
                      DataColumn(
                        label: Text('Cumulative Invested'),
                        numeric: true,
                      ),
                      DataColumn(
                        label: Text('Estimated Portfolio Value'),
                        numeric: true,
                      ),
                      DataColumn(
                        label: Text('Estimated Returns'),
                        numeric: true,
                      ),
                    ]
                  : const [
                      DataColumn(label: Text('Year')),
                      DataColumn(
                        label: Text('Initial Investment'),
                        numeric: true,
                      ),
                      DataColumn(
                        label: Text('Cumulative Invested'),
                        numeric: true,
                      ),
                      DataColumn(
                        label: Text('Estimated Portfolio Value'),
                        numeric: true,
                      ),
                      DataColumn(
                        label: Text('Estimated Returns'),
                        numeric: true,
                      ),
                    ],
              rows: completedYears.map((row) {
                final isFinal = row.year == result.inputs.investmentYears;
                final rowColor = isFinal
                    ? WidgetStateProperty.all(
                        SipCalculatorTheme.mintBg.withValues(alpha: 0.65),
                      )
                    : null;
                if (!isSip) {
                  return DataRow(
                    color: rowColor,
                    cells: [
                      DataCell(
                        Text(
                          'Year ${row.year}',
                          style: TextStyle(
                            fontWeight: isFinal
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          InvestmentProjectionGenerator.formatInr(
                            row.initialInvestment,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          InvestmentProjectionGenerator.formatInr(
                            row.cumulativeInvested,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          InvestmentProjectionGenerator.formatInr(
                            row.estimatedPortfolioValue,
                          ),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: isFinal
                                ? SipCalculatorTheme.forestGreen
                                : SipCalculatorTheme.textPrimary,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          InvestmentProjectionGenerator.formatInr(
                            row.estimatedReturns,
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: SipCalculatorTheme.emerald,
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return DataRow(
                  color: rowColor,
                  cells: [
                    DataCell(
                      Text(
                        'Year ${row.year}',
                        style: TextStyle(
                          fontWeight: isFinal
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        InvestmentProjectionGenerator.formatInr(row.monthlySip),
                      ),
                    ),
                    DataCell(
                      Text(
                        InvestmentProjectionGenerator.formatInr(
                          row.annualContribution,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        InvestmentProjectionGenerator.formatInr(
                          row.cumulativeInvested,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        InvestmentProjectionGenerator.formatInr(
                          row.estimatedPortfolioValue,
                        ),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: isFinal
                              ? SipCalculatorTheme.forestGreen
                              : SipCalculatorTheme.textPrimary,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        InvestmentProjectionGenerator.formatInr(
                          row.estimatedReturns,
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: SipCalculatorTheme.emerald,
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
