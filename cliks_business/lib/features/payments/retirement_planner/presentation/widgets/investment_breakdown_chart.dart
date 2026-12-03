import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../logic/retirement_calculator.dart';
import '../../models/retirement_projection_result.dart';
import 'retirement_planner_theme.dart';

class InvestmentBreakdownChart extends StatelessWidget {
  final RetirementProjectionResult result;
  final bool isMobile;

  const InvestmentBreakdownChart({
    super.key,
    required this.result,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final existing = result.inputs.currentSavings;
    final contributions = result.futureMonthlyContributionsTotal;
    final growth = math.max(0.0, result.estimatedInvestmentGrowth);
    final total = math.max(1.0, existing + contributions + growth);

    final segments = [
      (
        label: 'Existing Savings',
        amount: existing,
        color: RetirementPlannerTheme.infoBlue,
      ),
      (
        label: 'Future Monthly Contributions',
        amount: contributions,
        color: RetirementPlannerTheme.deepNavy,
      ),
      (
        label: 'Estimated Investment Growth',
        amount: growth,
        color: RetirementPlannerTheme.emerald,
      ),
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: RetirementPlannerTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Investment Breakdown',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: RetirementPlannerTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Principal vs investment returns summing to projected corpus',
            style: TextStyle(
              fontSize: 12,
              color: RetirementPlannerTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final stack = constraints.maxWidth < 460;
              final donut = SizedBox(
                width: 156,
                height: 156,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(156, 156),
                      painter: _BreakdownDonutPainter(
                        values: segments.map((s) => s.amount).toList(),
                        colors: segments.map((s) => s.color).toList(),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Total Corpus',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: RetirementPlannerTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          RetirementCalculator.formatCorpusHeadline(
                            result.projectedCorpus,
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: RetirementPlannerTheme.deepNavy,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );

              final legend = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: segments.map((seg) {
                  final pct = (seg.amount / total) * 100.0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 10,
                                    height: 10,
                                    decoration: BoxDecoration(
                                      color: seg.color,
                                      borderRadius: BorderRadius.circular(3),
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Flexible(
                                    child: Text(
                                      seg.label,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color:
                                            RetirementPlannerTheme.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${pct.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: RetirementPlannerTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Padding(
                          padding: const EdgeInsets.only(left: 17),
                          child: Text(
                            RetirementCalculator.formatInr(seg.amount),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: seg.color,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );

              if (stack) {
                return Column(
                  children: [
                    Center(child: donut),
                    const SizedBox(height: 14),
                    legend,
                  ],
                );
              }
              return Row(
                children: [
                  donut,
                  const SizedBox(width: 22),
                  Expanded(child: legend),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _BreakdownDonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;

  _BreakdownDonutPainter({required this.values, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<double>(0.0, (a, b) => a + math.max(0.0, b));
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 12;
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (total <= 0) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = RetirementPlannerTheme.border
          ..style = PaintingStyle.stroke
          ..strokeWidth = 22,
      );
      return;
    }

    double startAngle = -math.pi / 2;
    for (int i = 0; i < values.length; i++) {
      final v = math.max(0.0, values[i]);
      if (v <= 0) continue;
      final sweep = (v / total) * math.pi * 2;
      canvas.drawArc(
        rect,
        startAngle,
        sweep,
        false,
        Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 22
          ..strokeCap = StrokeCap.butt,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _BreakdownDonutPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.colors != colors;
  }
}
