import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../logic/investment_projection_generator.dart';
import '../../models/sip_calculation_result.dart';
import 'sip_calculator_theme.dart';

class InvestmentBreakdownChart extends StatelessWidget {
  final SipCalculationResult result;
  final bool isMobile;

  const InvestmentBreakdownChart({
    super.key,
    required this.result,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final invested = math.max(0.0, result.totalInvestedAmount);
    final returns = math.max(0.0, result.estimatedReturns);
    final total = math.max(1.0, invested + returns);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: SipCalculatorTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Where Your Maturity Amount Comes From',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: SipCalculatorTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Invested principal plus estimated compounding returns equal total maturity value',
            style: TextStyle(
              fontSize: 12,
              color: SipCalculatorTheme.textSecondary,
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
                      painter: _SipBreakdownDonutPainter(
                        invested: invested,
                        returns: returns,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Maturity',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: SipCalculatorTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          InvestmentProjectionGenerator.formatHeadline(
                            result.maturityAmount,
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: SipCalculatorTheme.deepNavy,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );

              final legend = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _segmentRow(
                    label: 'Total Amount Invested',
                    amount: invested,
                    pct: (invested / total) * 100.0,
                    color: SipCalculatorTheme.infoBlue,
                  ),
                  const SizedBox(height: 12),
                  _segmentRow(
                    label: 'Estimated Investment Returns',
                    amount: returns,
                    pct: (returns / total) * 100.0,
                    color: SipCalculatorTheme.emerald,
                  ),
                ],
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

  Widget _segmentRow({
    required String label,
    required double amount,
    required double pct,
    required Color color,
  }) {
    return Column(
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
                      color: color,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: SipCalculatorTheme.textPrimary,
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
                color: SipCalculatorTheme.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Padding(
          padding: const EdgeInsets.only(left: 17),
          child: Text(
            InvestmentProjectionGenerator.formatInr(amount),
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _SipBreakdownDonutPainter extends CustomPainter {
  final double invested;
  final double returns;

  _SipBreakdownDonutPainter({required this.invested, required this.returns});

  @override
  void paint(Canvas canvas, Size size) {
    final total = invested + returns;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 12;
    final rect = Rect.fromCircle(center: center, radius: radius);

    if (total <= 0) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = SipCalculatorTheme.border
          ..style = PaintingStyle.stroke
          ..strokeWidth = 22,
      );
      return;
    }

    final investedSweep = (invested / total) * math.pi * 2;
    final returnsSweep = (returns / total) * math.pi * 2;

    if (investedSweep > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        investedSweep,
        false,
        Paint()
          ..color = SipCalculatorTheme.infoBlue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 22,
      );
    }
    if (returnsSweep > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2 + investedSweep,
        returnsSweep,
        false,
        Paint()
          ..color = SipCalculatorTheme.emerald
          ..style = PaintingStyle.stroke
          ..strokeWidth = 22,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SipBreakdownDonutPainter oldDelegate) {
    return oldDelegate.invested != invested || oldDelegate.returns != returns;
  }
}
