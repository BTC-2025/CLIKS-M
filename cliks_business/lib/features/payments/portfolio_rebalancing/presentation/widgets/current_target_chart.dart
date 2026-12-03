import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../logic/portfolio_rebalancing_calculator.dart';
import '../../models/rebalancing_result.dart';
import 'portfolio_rebalancing_theme.dart';

class CurrentTargetChart extends StatefulWidget {
  final RebalancingResult result;
  final bool isMobile;

  const CurrentTargetChart({
    super.key,
    required this.result,
    required this.isMobile,
  });

  @override
  State<CurrentTargetChart> createState() => _CurrentTargetChartState();
}

class _CurrentTargetChartState extends State<CurrentTargetChart> {
  String? _selectedAssetId;

  @override
  Widget build(BuildContext context) {
    final assets = widget.result.assetResults;
    final selected = assets
        .where((a) => a.assetId == _selectedAssetId)
        .firstOrNull;
    final maxPct = math.max(
      10.0,
      assets.fold<double>(
        0.0,
        (prev, a) => math.max(
          prev,
          math.max(a.currentAllocationPercent, a.targetPercent),
        ),
      ),
    );
    final maxDriftPp = math.max(
      1.0,
      assets.fold<double>(
        0.0,
        (prev, a) => math.max(prev, a.allocationDifferencePp.abs()),
      ),
    );

    return Column(
      children: [
        // Chart 1 — Current vs Target Allocation
        Container(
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
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current vs Target Allocation',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: PortfolioRebalancingTheme.textPrimary,
                        ),
                      ),
                      Text(
                        'Tap any asset class to inspect exact allocation and adjustment',
                        style: TextStyle(
                          fontSize: 12,
                          color: PortfolioRebalancingTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 12,
                    children: [
                      _legendChip(
                        PortfolioRebalancingTheme.infoBlue,
                        'Current %',
                      ),
                      _legendChip(
                        PortfolioRebalancingTheme.emerald,
                        'Target %',
                      ),
                    ],
                  ),
                ],
              ),
              if (selected != null) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: PortfolioRebalancingTheme.deepNavy,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Text(
                        selected.assetName,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Current: ${selected.currentAllocationPercent.toStringAsFixed(2)}% (${PortfolioRebalancingCalculator.formatInr(selected.currentValue)})',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF93C5FD),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Target: ${selected.targetPercent.toStringAsFixed(2)}% (${PortfolioRebalancingCalculator.formatInr(selected.targetValue)})',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: PortfolioRebalancingTheme.brightGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              ...assets.map((item) {
                final isSelected = item.assetId == _selectedAssetId;
                final currRatio = (item.currentAllocationPercent / maxPct)
                    .clamp(0.0, 1.0);
                final targRatio = (item.targetPercent / maxPct).clamp(0.0, 1.0);
                return InkWell(
                  onTap: () => setState(() {
                    _selectedAssetId = isSelected ? null : item.assetId;
                  }),
                  borderRadius: BorderRadius.circular(10),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? PortfolioRebalancingTheme.mintBg.withValues(
                              alpha: 0.55,
                            )
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                item.assetName,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: PortfolioRebalancingTheme.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${item.currentAllocationPercent.toStringAsFixed(2)}% → ${item.targetPercent.toStringAsFixed(2)}%',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: PortfolioRebalancingTheme.textSecondary,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: LinearProgressIndicator(
                            value: currRatio,
                            minHeight: 8,
                            backgroundColor:
                                PortfolioRebalancingTheme.mainCanvas,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              PortfolioRebalancingTheme.infoBlue,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: LinearProgressIndicator(
                            value: targRatio,
                            minHeight: 8,
                            backgroundColor:
                                PortfolioRebalancingTheme.mainCanvas,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              PortfolioRebalancingTheme.emerald,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Chart 4 — Allocation Drift (pp)
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(widget.isMobile ? 16 : 20),
          decoration: PortfolioRebalancingTheme.cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Allocation Drift (Percentage Points)',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: PortfolioRebalancingTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Positive pp indicates over-allocation; negative pp indicates under-allocation',
                style: TextStyle(
                  fontSize: 12,
                  color: PortfolioRebalancingTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              ...assets.map((item) {
                final drift = item.allocationDifferencePp;
                final barRatio = (drift.abs() / maxDriftPp).clamp(0.0, 1.0);
                final color = drift > 0.01
                    ? PortfolioRebalancingTheme.coral
                    : (drift < -0.01
                          ? PortfolioRebalancingTheme.emerald
                          : PortfolioRebalancingTheme.textSecondary);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              item.assetName,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: PortfolioRebalancingTheme.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            PortfolioRebalancingCalculator.formatPp(drift),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: color,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: LinearProgressIndicator(
                          value: barRatio,
                          minHeight: 7,
                          backgroundColor: PortfolioRebalancingTheme.mainCanvas,
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _legendChip(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: PortfolioRebalancingTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
