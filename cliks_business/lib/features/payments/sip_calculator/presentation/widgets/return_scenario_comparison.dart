import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/investment_projection_generator.dart';
import '../../models/investment_projection.dart';
import 'sip_calculator_theme.dart';

class ReturnScenarioComparison extends StatelessWidget {
  final List<TextEditingController> rateControllers;
  final Map<int, String> scenarioErrors;
  final List<ReturnScenarioResult> scenarios;
  final void Function(int index) onRateChanged;
  final bool isMobile;

  const ReturnScenarioComparison({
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
      SipCalculatorTheme.infoBlue,
      SipCalculatorTheme.emerald,
      SipCalculatorTheme.warningAmber,
    ];
    final maxMaturity = math.max(
      1.0,
      scenarios.fold<double>(0.0, (a, s) => math.max(a, s.maturityAmount)),
    );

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
                LucideIcons.gitCompareArrows,
                size: 17,
                color: SipCalculatorTheme.infoBlue,
              ),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Compare Investment Returns',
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
          const Text(
            'Illustrative return assumptions using identical contribution, initial sum, duration, and timing inputs (not guaranteed returns).',
            style: TextStyle(
              fontSize: 12,
              color: SipCalculatorTheme.textSecondary,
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
                      maxMaturity,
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
                          maxMaturity,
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

  Widget _rateField(int index, String label) {
    final err = scenarioErrors[index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: SipCalculatorTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: rateControllers[index],
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          onChanged: (_) => onRateChanged(index),
          decoration: InputDecoration(
            suffixText: '% p.a.',
            isDense: true,
            filled: true,
            fillColor: SipCalculatorTheme.mainCanvas,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: err != null ? Colors.red : SipCalculatorTheme.border,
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
    ReturnScenarioResult item,
    Color accent,
    double maxMaturity,
  ) {
    final ratio = (item.maturityAmount / maxMaturity).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SipCalculatorTheme.mainCanvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SipCalculatorTheme.border),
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
                    color: SipCalculatorTheme.textPrimary,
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
            InvestmentProjectionGenerator.formatHeadline(item.maturityAmount),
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
          _kv(
            'Total Invested',
            InvestmentProjectionGenerator.formatInr(item.totalInvested),
          ),
          const SizedBox(height: 4),
          _kv(
            'Est. Returns',
            InvestmentProjectionGenerator.formatInr(item.estimatedReturns),
          ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            k,
            style: const TextStyle(
              fontSize: 11.5,
              color: SipCalculatorTheme.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          v,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: SipCalculatorTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
