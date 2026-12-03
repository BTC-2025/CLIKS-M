import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/retirement_calculator.dart';
import '../../models/retirement_projection_result.dart';
import 'retirement_planner_theme.dart';

class InflationImpactChart extends StatelessWidget {
  final RetirementProjectionResult result;
  final bool isMobile;

  const InflationImpactChart({
    super.key,
    required this.result,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final nominal = result.projectedCorpus;
    final real = result.inflationAdjustedCorpus;
    final erosion = math.max(0.0, nominal - real);
    final maxBar = math.max(1.0, nominal);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: RetirementPlannerTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Inflation Impact on Corpus',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: RetirementPlannerTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Comparing future nominal rupees at age ${result.inputs.retirementAge} vs today\'s purchasing power (${result.inputs.expectedAnnualInflationPercent.toStringAsFixed(1)}% annual inflation)',
            style: const TextStyle(
              fontSize: 12,
              color: RetirementPlannerTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          _barRow(
            label: 'Projected Corpus (Future Rupees)',
            valueText: RetirementCalculator.formatInr(nominal),
            ratio: (nominal / maxBar).clamp(0.0, 1.0),
            color: RetirementPlannerTheme.emerald,
          ),
          const SizedBox(height: 12),
          _barRow(
            label: "Estimated Value in Today's Money (Inflation-Adjusted)",
            valueText: RetirementCalculator.formatInr(real),
            ratio: (real / maxBar).clamp(0.0, 1.0),
            color: RetirementPlannerTheme.violet,
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F3FF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: RetirementPlannerTheme.violet.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  LucideIcons.info,
                  size: 16,
                  color: RetirementPlannerTheme.violet,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    erosion > 0.5
                        ? 'While your nominal corpus is ${RetirementCalculator.formatCorpusHeadline(nominal)}, ${result.inputs.yearsUntilRetirement} years of ${result.inputs.expectedAnnualInflationPercent.toStringAsFixed(1)}% annual inflation lowers its purchasing power by ${RetirementCalculator.formatInr(erosion)} to ${RetirementCalculator.formatCorpusHeadline(real)} in today\'s rupees.'
                        : 'At 0.0% annual inflation, nominal future rupees retain 100% of today\'s purchasing power.',
                    style: const TextStyle(
                      fontSize: 12,
                      color: RetirementPlannerTheme.textPrimary,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _barRow({
    required String label,
    required String valueText,
    required double ratio,
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: RetirementPlannerTheme.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              valueText,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 12,
            backgroundColor: RetirementPlannerTheme.mainCanvas,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
