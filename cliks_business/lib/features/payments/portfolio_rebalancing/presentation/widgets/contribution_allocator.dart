import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/portfolio_rebalancing_calculator.dart';
import '../../models/rebalancing_result.dart';
import 'portfolio_rebalancing_theme.dart';

class ContributionAllocatorCard extends StatelessWidget {
  final TextEditingController contributionController;
  final String? errorText;
  final ContributionAllocationResult? contributionResult;
  final VoidCallback onChanged;
  final bool isMobile;

  const ContributionAllocatorCard({
    super.key,
    required this.contributionController,
    required this.errorText,
    required this.contributionResult,
    required this.onChanged,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final res = contributionResult;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: PortfolioRebalancingTheme.cardDecoration(
        borderColor: PortfolioRebalancingTheme.infoBlue.withValues(alpha: 0.35),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.plusCircle,
                    size: 17,
                    color: PortfolioRebalancingTheme.infoBlue,
                  ),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Allocate New Investment',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: PortfolioRebalancingTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 3.5,
                ),
                decoration: BoxDecoration(
                  color: PortfolioRebalancingTheme.infoBlue.withValues(
                    alpha: 0.1,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'CONTRIBUTION-ONLY SCENARIO (NO SELLS)',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: PortfolioRebalancingTheme.infoBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Estimate how an additional contribution can be directed toward under-allocated asset classes without selling existing investments.',
            style: TextStyle(
              fontSize: 12,
              color: PortfolioRebalancingTheme.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: contributionController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            onChanged: (_) => onChanged(),
            decoration: InputDecoration(
              labelText: 'New Investment Amount (₹)',
              hintText: 'e.g. 100000',
              prefixText: '₹ ',
              filled: true,
              fillColor: PortfolioRebalancingTheme.mainCanvas,
              errorText: errorText,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(11),
                borderSide: const BorderSide(
                  color: PortfolioRebalancingTheme.border,
                ),
              ),
            ),
          ),

          if (res != null && res.newInvestmentAmount > 0.005) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: PortfolioRebalancingTheme.mainCanvas,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: PortfolioRebalancingTheme.border),
              ),
              child: Wrap(
                spacing: 18,
                runSpacing: 8,
                children: [
                  _stat(
                    'New Portfolio Total',
                    PortfolioRebalancingCalculator.formatInr(
                      res.newPortfolioTotal,
                    ),
                    PortfolioRebalancingTheme.deepNavy,
                  ),
                  _stat(
                    'Total New Cash Allocated',
                    PortfolioRebalancingCalculator.formatInr(
                      res.totalAllocated,
                    ),
                    PortfolioRebalancingTheme.emerald,
                  ),
                  _stat(
                    'Unallocated Surplus',
                    PortfolioRebalancingCalculator.formatInr(
                      res.unallocatedSurplus,
                    ),
                    res.unallocatedSurplus > 0.05
                        ? PortfolioRebalancingTheme.warningAmber
                        : PortfolioRebalancingTheme.textSecondary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowHeight: 36,
                dataRowMinHeight: 36,
                dataRowMaxHeight: 42,
                columnSpacing: isMobile ? 16 : 22,
                headingRowColor: WidgetStateProperty.all(
                  PortfolioRebalancingTheme.mainCanvas,
                ),
                columns: const [
                  DataColumn(label: Text('Asset Class')),
                  DataColumn(label: Text('Current Value'), numeric: true),
                  DataColumn(
                    label: Text('Target After Contrib.'),
                    numeric: true,
                  ),
                  DataColumn(label: Text('Allocate New Cash'), numeric: true),
                  DataColumn(label: Text('Projected Value'), numeric: true),
                  DataColumn(label: Text('Projected %'), numeric: true),
                ],
                rows: res.allocations.map((row) {
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          row.assetName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      DataCell(
                        Text(
                          PortfolioRebalancingCalculator.formatInr(
                            row.currentValue,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          PortfolioRebalancingCalculator.formatInr(
                            row.targetValueAfterContribution,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          PortfolioRebalancingCalculator.formatInr(
                            row.allocatedAmount,
                          ),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: row.allocatedAmount > 0.05
                                ? PortfolioRebalancingTheme.emerald
                                : PortfolioRebalancingTheme.textSecondary,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          PortfolioRebalancingCalculator.formatInr(
                            row.projectedPostContributionValue,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          '${row.projectedPostContributionPercent.toStringAsFixed(2)}%',
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _stat(String label, String val, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: PortfolioRebalancingTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          val,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}
