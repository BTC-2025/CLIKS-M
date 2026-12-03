import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/portfolio_rebalancing_calculator.dart';
import '../../models/rebalancing_result.dart';
import 'portfolio_rebalancing_theme.dart';

enum _TableSortColumn {
  assetClass,
  currentValue,
  currentPct,
  targetPct,
  drift,
  adjustment,
}

class RebalancingActionTable extends StatefulWidget {
  final RebalancingResult result;
  final bool isMobile;

  const RebalancingActionTable({
    super.key,
    required this.result,
    required this.isMobile,
  });

  @override
  State<RebalancingActionTable> createState() => _RebalancingActionTableState();
}

class _RebalancingActionTableState extends State<RebalancingActionTable> {
  _TableSortColumn _sortColumn = _TableSortColumn.adjustment;
  bool _ascending = false;

  void _toggleSort(_TableSortColumn column) {
    setState(() {
      if (_sortColumn == column) {
        _ascending = !_ascending;
      } else {
        _sortColumn = column;
        _ascending = column == _TableSortColumn.assetClass;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final sorted = List<AssetRebalancingResult>.from(
      widget.result.assetResults,
    );
    sorted.sort((a, b) {
      final cmp = switch (_sortColumn) {
        _TableSortColumn.assetClass => a.assetName.compareTo(b.assetName),
        _TableSortColumn.currentValue => a.currentValue.compareTo(
          b.currentValue,
        ),
        _TableSortColumn.currentPct => a.currentAllocationPercent.compareTo(
          b.currentAllocationPercent,
        ),
        _TableSortColumn.targetPct => a.targetPercent.compareTo(
          b.targetPercent,
        ),
        _TableSortColumn.drift => a.allocationDifferencePp.abs().compareTo(
          b.allocationDifferencePp.abs(),
        ),
        _TableSortColumn.adjustment => a.requiredAdjustment.abs().compareTo(
          b.requiredAdjustment.abs(),
        ),
      };
      return _ascending ? cmp : -cmp;
    });

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(widget.isMobile ? 16 : 20),
      decoration: PortfolioRebalancingTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.table,
                    size: 17,
                    color: PortfolioRebalancingTheme.forestGreen,
                  ),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Required Portfolio Adjustments',
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: PortfolioRebalancingTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                widget.result.toleranceBandPp > 0
                    ? 'Tolerance Band: ±${widget.result.toleranceBandPp.toStringAsFixed(1)} pp (Exact math adjustments displayed separately)'
                    : 'Exact target adjustments · Tap headers to sort',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: PortfolioRebalancingTheme.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (sorted.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No portfolio assets entered.',
                  style: TextStyle(
                    color: PortfolioRebalancingTheme.textSecondary,
                  ),
                ),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowHeight: 40,
                dataRowMinHeight: 42,
                dataRowMaxHeight: 48,
                columnSpacing: widget.isMobile ? 16 : 22,
                sortColumnIndex: switch (_sortColumn) {
                  _TableSortColumn.assetClass => 0,
                  _TableSortColumn.currentValue => 1,
                  _TableSortColumn.currentPct => 2,
                  _TableSortColumn.targetPct => 3,
                  _TableSortColumn.drift => 4,
                  _TableSortColumn.adjustment => 6,
                },
                sortAscending: _ascending,
                headingRowColor: WidgetStateProperty.all(
                  PortfolioRebalancingTheme.mainCanvas,
                ),
                columns: [
                  DataColumn(
                    label: const Text('Asset Class'),
                    onSort: (_, _) => _toggleSort(_TableSortColumn.assetClass),
                  ),
                  DataColumn(
                    label: const Text('Current Value'),
                    numeric: true,
                    onSort: (_, _) =>
                        _toggleSort(_TableSortColumn.currentValue),
                  ),
                  DataColumn(
                    label: const Text('Current %'),
                    numeric: true,
                    onSort: (_, _) => _toggleSort(_TableSortColumn.currentPct),
                  ),
                  DataColumn(
                    label: const Text('Target %'),
                    numeric: true,
                    onSort: (_, _) => _toggleSort(_TableSortColumn.targetPct),
                  ),
                  DataColumn(
                    label: const Text('Drift (pp)'),
                    numeric: true,
                    onSort: (_, _) => _toggleSort(_TableSortColumn.drift),
                  ),
                  const DataColumn(label: Text('Target Value'), numeric: true),
                  DataColumn(
                    label: const Text('Exact Adjustment'),
                    numeric: true,
                    onSort: (_, _) => _toggleSort(_TableSortColumn.adjustment),
                  ),
                  const DataColumn(label: Text('Action')),
                  const DataColumn(label: Text('Tolerance Status')),
                  const DataColumn(
                    label: Text('Projected Post-Rebalance'),
                    numeric: true,
                  ),
                ],
                rows: sorted.map((r) {
                  final adjColor = r.requiredAdjustment > 0.5
                      ? PortfolioRebalancingTheme.emerald
                      : (r.requiredAdjustment < -0.5
                            ? PortfolioRebalancingTheme.coral
                            : PortfolioRebalancingTheme.textSecondary);
                  return DataRow(
                    cells: [
                      DataCell(
                        Text(
                          r.assetName,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      DataCell(
                        Text(
                          PortfolioRebalancingCalculator.formatInr(
                            r.currentValue,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          '${r.currentAllocationPercent.toStringAsFixed(2)}%',
                        ),
                      ),
                      DataCell(Text('${r.targetPercent.toStringAsFixed(2)}%')),
                      DataCell(
                        Text(
                          PortfolioRebalancingCalculator.formatPp(
                            r.allocationDifferencePp,
                          ),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: r.allocationDifferencePp > 0.01
                                ? PortfolioRebalancingTheme.coral
                                : (r.allocationDifferencePp < -0.01
                                      ? PortfolioRebalancingTheme.emerald
                                      : PortfolioRebalancingTheme
                                            .textSecondary),
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          PortfolioRebalancingCalculator.formatInr(
                            r.targetValue,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          PortfolioRebalancingCalculator.formatInr(
                            r.requiredAdjustment,
                            showPositiveSign: true,
                          ),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: adjColor,
                          ),
                        ),
                      ),
                      DataCell(
                        PortfolioRebalancingTheme.actionBadge(
                          r.toleranceAction,
                        ),
                      ),
                      DataCell(
                        PortfolioRebalancingTheme.toleranceStatusBadge(
                          r.toleranceStatus,
                        ),
                      ),
                      DataCell(
                        Text(
                          PortfolioRebalancingCalculator.formatInr(
                            r.projectedValueAfterRebalancing,
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w700),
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
