import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/retirement_calculator.dart';
import '../../models/retirement_projection_result.dart';
import 'retirement_planner_theme.dart';

class ScenarioComparisonSection extends StatelessWidget {
  final List<TextEditingController> rateControllers;
  final Map<int, String> scenarioErrors;
  final List<RetirementScenarioResult> scenarios;
  final void Function(int index) onRateChanged;
  final bool isMobile;

  const ScenarioComparisonSection({
    super.key,
    required this.rateControllers,
    required this.scenarioErrors,
    required this.scenarios,
    required this.onRateChanged,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    const names = ['Conservative (%)', 'Moderate (%)', 'Optimistic (%)'];
    const colors = [
      RetirementPlannerTheme.infoBlue,
      RetirementPlannerTheme.emerald,
      RetirementPlannerTheme.warningAmber,
    ];
    final maxCorpus = scenarios.fold<double>(
      1.0,
      (prev, s) => math.max(prev, s.projectedCorpus),
    );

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
                LucideIcons.gitCompareArrows,
                size: 17,
                color: RetirementPlannerTheme.infoBlue,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Compare Retirement Scenarios',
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
          const Text(
            'Illustrative return assumptions using identical age, contributions, inflation, and withdrawal inputs (not guaranteed returns).',
            style: TextStyle(
              fontSize: 12,
              color: RetirementPlannerTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          if (isMobile)
            Column(
              children: [
                for (int i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _rateField(i, names[i]),
                ],
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(child: _rateField(i, names[i])),
                ],
              ],
            ),
          const SizedBox(height: 16),
          if (scenarios.isNotEmpty) ...[
            if (isMobile)
              Column(
                children: [
                  for (int i = 0; i < scenarios.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _scenarioCard(
                      scenarios[i],
                      colors[i % colors.length],
                      maxCorpus,
                    ),
                  ],
                ],
              )
            else
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (int i = 0; i < scenarios.length; i++) ...[
                      if (i > 0) const SizedBox(width: 12),
                      Expanded(
                        child: _scenarioCard(
                          scenarios[i],
                          colors[i % colors.length],
                          maxCorpus,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _rateField(int idx, String label) {
    final err = scenarioErrors[idx];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: RetirementPlannerTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: rateControllers[idx],
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          onChanged: (_) => onRateChanged(idx),
          decoration: InputDecoration(
            suffixText: '% p.a.',
            isDense: true,
            filled: true,
            fillColor: RetirementPlannerTheme.mainCanvas,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: err != null ? Colors.red : RetirementPlannerTheme.border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: err != null ? Colors.red : RetirementPlannerTheme.border,
              ),
            ),
          ),
        ),
        if (err != null) ...[
          const SizedBox(height: 4),
          Text(err, style: const TextStyle(fontSize: 11, color: Colors.red)),
        ],
      ],
    );
  }

  Widget _scenarioCard(
    RetirementScenarioResult item,
    Color accent,
    double maxCorpus,
  ) {
    final ratio = (item.projectedCorpus / maxCorpus).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RetirementPlannerTheme.mainCanvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RetirementPlannerTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  item.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: RetirementPlannerTheme.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${item.annualReturnPercent.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            RetirementCalculator.formatCorpusHeadline(item.projectedCorpus),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: accent,
            ),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 7,
              backgroundColor: Colors.white,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          const SizedBox(height: 10),
          _rowMetric(
            "Today's Money",
            RetirementCalculator.formatCorpusHeadline(
              item.inflationAdjustedCorpus,
            ),
          ),
          const SizedBox(height: 4),
          _rowMetric(
            'Est. Growth',
            RetirementCalculator.formatCorpusHeadline(item.estimatedGrowth),
          ),
          const SizedBox(height: 4),
          _rowMetric(
            'Monthly Income',
            '${RetirementCalculator.formatInr(item.monthlyRetirementIncome)}/mo',
          ),
        ],
      ),
    );
  }

  Widget _rowMetric(String k, String v) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            k,
            style: const TextStyle(
              fontSize: 11.5,
              color: RetirementPlannerTheme.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          v,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: RetirementPlannerTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
