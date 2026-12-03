import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/portfolio_rebalancing_calculator.dart';
import '../../models/rebalancing_inputs.dart';
import 'current_portfolio_panel.dart';
import 'portfolio_rebalancing_theme.dart';

class TargetAllocationPanel extends StatelessWidget {
  final List<AssetRowControllers> rows;
  final Map<String, String> targetErrors;
  final TargetAllocationSummary targetSummary;
  final String? portfolioLevelError;
  final TextEditingController toleranceController;
  final String? toleranceError;
  final bool advancedExpanded;
  final VoidCallback onToggleAdvanced;
  final VoidCallback onChanged;
  final VoidCallback onDistributeRemaining;
  final VoidCallback onCalculate;
  final VoidCallback onReset;
  final bool isMobile;

  const TargetAllocationPanel({
    super.key,
    required this.rows,
    required this.targetErrors,
    required this.targetSummary,
    required this.portfolioLevelError,
    required this.toleranceController,
    required this.toleranceError,
    required this.advancedExpanded,
    required this.onToggleAdvanced,
    required this.onChanged,
    required this.onDistributeRemaining,
    required this.onCalculate,
    required this.onReset,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final (
      statusText,
      statusColor,
      statusBg,
    ) = switch (targetSummary.statusKind) {
      TargetAllocationStatusKind.complete => (
        '100% — Allocation Complete',
        PortfolioRebalancingTheme.forestGreen,
        PortfolioRebalancingTheme.mintBg,
      ),
      TargetAllocationStatusKind.belowTarget => (
        'Below 100% — Remaining allocation: ${targetSummary.remainingOrExcessPercent.toStringAsFixed(2)}%',
        PortfolioRebalancingTheme.warningAmber,
        const Color(0xFFFFFBEB),
      ),
      TargetAllocationStatusKind.aboveTarget => (
        'Above 100% — Allocation exceeds the permitted total by ${targetSummary.remainingOrExcessPercent.toStringAsFixed(2)}%',
        PortfolioRebalancingTheme.coral,
        const Color(0xFFFEF2F2),
      ),
    };

    final hasZeroTargetRows = rows.any(
      (r) =>
          (PortfolioRebalancingCalculator.parseNonNegativeNumber(
                r.targetController.text,
              ) ??
              0.0) <=
          0.0001,
    );

    final parsedTolerance =
        (PortfolioRebalancingCalculator.parseNonNegativeNumber(
                  toleranceController.text,
                ) ??
                0.0)
            .clamp(0.0, 10.0);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: PortfolioRebalancingTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: PortfolioRebalancingTheme.infoBlue.withValues(
                    alpha: 0.12,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Icon(
                    LucideIcons.target,
                    size: 16,
                    color: PortfolioRebalancingTheme.infoBlue,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Target Allocation',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: PortfolioRebalancingTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'Set the percentage of your portfolio you want to allocate to each asset class.',
                      style: TextStyle(
                        fontSize: 12,
                        color: PortfolioRebalancingTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Target Total Status Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: statusColor.withValues(alpha: 0.35)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      'Total Target: ${targetSummary.totalTargetPercent.toStringAsFixed(2)}%',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: statusColor,
                      ),
                    ),
                    Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
                if (targetSummary.statusKind ==
                        TargetAllocationStatusKind.belowTarget &&
                    hasZeroTargetRows) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: onDistributeRemaining,
                    icon: const Icon(LucideIcons.sparkles, size: 14),
                    label: const Text('Distribute Remaining Allocation'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: PortfolioRebalancingTheme.forestGreen,
                      side: const BorderSide(
                        color: PortfolioRebalancingTheme.forestGreen,
                      ),
                      visualDensity: VisualDensity.compact,
                      textStyle: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Target sliders + numeric fields
          ...rows.map((row) {
            final label = row.nameController.text.trim().isEmpty
                ? 'Unnamed Asset'
                : row.nameController.text.trim();
            final targetVal =
                (PortfolioRebalancingCalculator.parseNonNegativeNumber(
                          row.targetController.text,
                        ) ??
                        0.0)
                    .clamp(0.0, 100.0);
            final err = targetErrors[row.id];

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: PortfolioRebalancingTheme.textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 92,
                        child: TextField(
                          controller: row.targetController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.]'),
                            ),
                          ],
                          onChanged: (_) => onChanged(),
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: InputDecoration(
                            suffixText: '%',
                            isDense: true,
                            filled: true,
                            fillColor: PortfolioRebalancingTheme.mainCanvas,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(9),
                              borderSide: BorderSide(
                                color: err != null
                                    ? Colors.red
                                    : PortfolioRebalancingTheme.border,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: PortfolioRebalancingTheme.emerald,
                      inactiveTrackColor: PortfolioRebalancingTheme.border,
                      thumbColor: PortfolioRebalancingTheme.forestGreen,
                      trackHeight: 3.5,
                    ),
                    child: Slider(
                      value: targetVal,
                      min: 0.0,
                      max: 100.0,
                      divisions: 200,
                      onChanged: (v) {
                        row.targetController.text = v == v.roundToDouble()
                            ? '${v.round()}'
                            : v.toStringAsFixed(1);
                        onChanged();
                      },
                    ),
                  ),
                  if (err != null)
                    Text(
                      err,
                      style: const TextStyle(fontSize: 11, color: Colors.red),
                    ),
                ],
              ),
            );
          }),

          if (portfolioLevelError != null) ...[
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: PortfolioRebalancingTheme.coral.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                portfolioLevelError!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: PortfolioRebalancingTheme.coral,
                ),
              ),
            ),
          ],

          const Divider(height: 1, color: PortfolioRebalancingTheme.border),
          const SizedBox(height: 12),

          // Collapsible Advanced Settings -> Rebalancing Tolerance
          InkWell(
            onTap: onToggleAdvanced,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Advanced Settings',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: PortfolioRebalancingTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'Rebalancing Tolerance Band (0% – 10% percentage points)',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: PortfolioRebalancingTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    advancedExpanded
                        ? LucideIcons.chevronUp
                        : LucideIcons.chevronDown,
                    size: 18,
                    color: PortfolioRebalancingTheme.forestGreen,
                  ),
                ],
              ),
            ),
          ),

          if (advancedExpanded) ...[
            const SizedBox(height: 10),
            const Text(
              'Rebalancing Tolerance',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: PortfolioRebalancingTheme.forestGreen,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Allowed drift (pp) before an asset is flagged Rebalancing Needed. Exact target amounts are still shown separately.',
                    style: TextStyle(
                      fontSize: 11,
                      color: PortfolioRebalancingTheme.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 92,
                  child: TextField(
                    controller: toleranceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    onChanged: (_) => onChanged(),
                    textAlign: TextAlign.right,
                    decoration: InputDecoration(
                      suffixText: 'pp',
                      isDense: true,
                      filled: true,
                      fillColor: PortfolioRebalancingTheme.mainCanvas,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: PortfolioRebalancingTheme.emerald,
                inactiveTrackColor: PortfolioRebalancingTheme.border,
                thumbColor: PortfolioRebalancingTheme.forestGreen,
                trackHeight: 3.5,
              ),
              child: Slider(
                value: parsedTolerance,
                min: 0.0,
                max: 10.0,
                divisions: 100,
                label: '${parsedTolerance.toStringAsFixed(1)} pp',
                onChanged: (v) {
                  toleranceController.text = v == v.roundToDouble()
                      ? '${v.round()}'
                      : v.toStringAsFixed(1);
                  onChanged();
                },
              ),
            ),
            if (toleranceError != null)
              Text(
                toleranceError!,
                style: const TextStyle(fontSize: 11, color: Colors.red),
              ),
          ],

          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final calcBtn = DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      PortfolioRebalancingTheme.forestGreen,
                      PortfolioRebalancingTheme.emerald,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ElevatedButton.icon(
                  onPressed: onCalculate,
                  icon: const Icon(LucideIcons.calculator, size: 17),
                  label: const Text(
                    'Calculate Rebalancing',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              );
              final resetBtn = OutlinedButton.icon(
                onPressed: onReset,
                icon: const Icon(LucideIcons.rotateCcw, size: 16),
                label: const Text(
                  'Reset',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: PortfolioRebalancingTheme.textPrimary,
                  side: const BorderSide(
                    color: PortfolioRebalancingTheme.border,
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );

              if (constraints.maxWidth < 330) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [calcBtn, const SizedBox(height: 10), resetBtn],
                );
              }
              return Row(
                children: [
                  Expanded(flex: 65, child: calcBtn),
                  const SizedBox(width: 10),
                  Expanded(flex: 35, child: resetBtn),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
