import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../logic/investment_projection_generator.dart';
import '../../models/investment_projection.dart';
import '../../models/sip_calculation_result.dart';
import '../../models/sip_calculator_inputs.dart';
import 'sip_calculator_theme.dart';

class InvestmentGrowthChart extends StatefulWidget {
  final SipCalculationResult result;
  final bool isMobile;

  const InvestmentGrowthChart({
    super.key,
    required this.result,
    required this.isMobile,
  });

  @override
  State<InvestmentGrowthChart> createState() => _InvestmentGrowthChartState();
}

class _InvestmentGrowthChartState extends State<InvestmentGrowthChart> {
  int? _activeIdx;

  @override
  void didUpdateWidget(covariant InvestmentGrowthChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result != widget.result) {
      _activeIdx = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.result.yearProjections;
    double maxVal = 0.0;
    for (final r in rows) {
      maxVal = math.max(
        maxVal,
        math.max(r.estimatedPortfolioValue, r.cumulativeInvested),
      );
    }
    final ceiling = SipCalculatorTheme.niceCeiling(maxVal);
    final activeRow =
        (_activeIdx != null && _activeIdx! >= 0 && _activeIdx! < rows.length)
        ? rows[_activeIdx!]
        : null;

    final isSip = widget.result.inputs.mode == SipCalculatorMode.sip;
    final sipYears = rows.where((r) => r.year > 0).toList();

    return Column(
      children: [
        // Chart 1 — Your Investment Growth
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(widget.isMobile ? 16 : 20),
          decoration: SipCalculatorTheme.cardDecoration(),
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
                        'Your Investment Growth',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w800,
                          color: SipCalculatorTheme.textPrimary,
                        ),
                      ),
                      Text(
                        'Projected portfolio value vs cumulative principal across years',
                        style: TextStyle(
                          fontSize: 12,
                          color: SipCalculatorTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 12,
                    children: [
                      _legendDot(SipCalculatorTheme.emerald, 'Portfolio Value'),
                      _legendDot(
                        SipCalculatorTheme.deepNavy,
                        'Cumulative Invested',
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (activeRow != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: SipCalculatorTheme.deepNavy,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Text(
                        activeRow.year == 0
                            ? 'Start (Year 0)'
                            : 'Year ${activeRow.year}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Portfolio: ${InvestmentProjectionGenerator.formatInr(activeRow.estimatedPortfolioValue)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: SipCalculatorTheme.brightGreen,
                        ),
                      ),
                      Text(
                        'Invested: ${InvestmentProjectionGenerator.formatInr(activeRow.cumulativeInvested)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFFCBD5E1),
                        ),
                      ),
                    ],
                  ),
                ),
              SizedBox(
                height: 205,
                child: Row(
                  children: [
                    SizedBox(
                      width: 56,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children:
                            [
                                  InvestmentProjectionGenerator.formatCompact(
                                    ceiling,
                                  ),
                                  InvestmentProjectionGenerator.formatCompact(
                                    ceiling * 0.5,
                                  ),
                                  '₹0',
                                ]
                                .map(
                                  (lbl) => Text(
                                    lbl,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: SipCalculatorTheme.textSecondary,
                                    ),
                                  ),
                                )
                                .toList(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          void pick(double dx) {
                            if (rows.isEmpty || constraints.maxWidth <= 0) {
                              return;
                            }
                            final idx =
                                ((dx / constraints.maxWidth) * rows.length)
                                    .floor()
                                    .clamp(0, rows.length - 1);
                            if (_activeIdx != idx) {
                              setState(() => _activeIdx = idx);
                            }
                          }

                          return MouseRegion(
                            onHover: (e) => pick(e.localPosition.dx),
                            onExit: (_) => setState(() => _activeIdx = null),
                            child: GestureDetector(
                              onTapDown: (d) => pick(d.localPosition.dx),
                              child: CustomPaint(
                                size: Size(constraints.maxWidth, 205),
                                painter: _GrowthAreaPainter(
                                  rows: rows,
                                  maxY: ceiling,
                                  activeIndex: _activeIdx,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 64),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _buildXLabels(rows),
                ),
              ),
            ],
          ),
        ),

        // Chart 3 — SIP Contribution Growth (SIP Mode only; hidden in Lump-Sum)
        if (isSip && sipYears.isNotEmpty) ...[
          const SizedBox(height: 14),
          _buildContributionGrowthCard(sipYears),
        ],
      ],
    );
  }

  Widget _buildContributionGrowthCard(List<InvestmentYearProjection> sipYears) {
    final maxMonthly = math.max(
      1.0,
      sipYears.fold<double>(0.0, (prev, y) => math.max(prev, y.monthlySip)),
    );
    final hasStepUp = widget.result.inputs.annualStepUpPercent > 0.01;
    final visibleYears = sipYears.length <= 12
        ? sipYears
        : [
            sipYears.first,
            for (int i = 1; i < sipYears.length - 1; i++)
              if (i % ((sipYears.length / 8).ceil()) == 0) sipYears[i],
            sipYears.last,
          ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(widget.isMobile ? 16 : 20),
      decoration: SipCalculatorTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              const Text(
                'SIP Contribution Growth',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: SipCalculatorTheme.textPrimary,
                ),
              ),
              Text(
                hasStepUp
                    ? '+${widget.result.inputs.annualStepUpPercent.toStringAsFixed(1)}% Annual Step-Up'
                    : 'Fixed Monthly SIP',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: SipCalculatorTheme.emerald,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          const Text(
            'Monthly SIP instalment & total annual contribution per year',
            style: TextStyle(
              fontSize: 12,
              color: SipCalculatorTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          ...visibleYears.map((y) {
            final ratio = (y.monthlySip / maxMonthly).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          'Year ${y.year}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: SipCalculatorTheme.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${InvestmentProjectionGenerator.formatInr(y.monthlySip)}/mo (${InvestmentProjectionGenerator.formatInr(y.annualContribution)}/yr)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: SipCalculatorTheme.emerald,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 7,
                      backgroundColor: SipCalculatorTheme.mainCanvas,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        SipCalculatorTheme.infoBlue,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  List<Widget> _buildXLabels(List<InvestmentYearProjection> rows) {
    final step = math.max(1, (rows.length / (widget.isMobile ? 4 : 7)).ceil());
    return rows.asMap().entries.map((entry) {
      final show =
          entry.key == 0 ||
          entry.key == rows.length - 1 ||
          entry.key % step == 0;
      if (!show) return const SizedBox.shrink();
      return Flexible(
        child: Text(
          entry.value.yearLabel,
          maxLines: 1,
          overflow: TextOverflow.clip,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: _activeIdx == entry.key
                ? FontWeight.w800
                : FontWeight.w600,
            color: _activeIdx == entry.key
                ? SipCalculatorTheme.deepNavy
                : SipCalculatorTheme.textSecondary,
          ),
        ),
      );
    }).toList();
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: SipCalculatorTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _GrowthAreaPainter extends CustomPainter {
  final List<InvestmentYearProjection> rows;
  final double maxY;
  final int? activeIndex;

  _GrowthAreaPainter({
    required this.rows,
    required this.maxY,
    this.activeIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (rows.isEmpty || maxY <= 0) return;
    const topPad = 10.0;
    const bottomPad = 8.0;
    final baselineY = size.height - bottomPad;
    final plotHeight = math.max(1.0, baselineY - topPad);

    final guidePaint = Paint()
      ..color = SipCalculatorTheme.border
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, topPad), Offset(size.width, topPad), guidePaint);
    canvas.drawLine(
      Offset(0, topPad + plotHeight * 0.5),
      Offset(size.width, topPad + plotHeight * 0.5),
      guidePaint,
    );
    canvas.drawLine(
      Offset(0, baselineY),
      Offset(size.width, baselineY),
      Paint()
        ..color = SipCalculatorTheme.textSecondary.withValues(alpha: 0.6)
        ..strokeWidth = 1.2,
    );

    final slotWidth = rows.length > 1
        ? size.width / (rows.length - 1)
        : size.width;
    final valuePts = <Offset>[];
    final invPts = <Offset>[];

    for (int i = 0; i < rows.length; i++) {
      final x = rows.length == 1 ? size.width / 2 : slotWidth * i;
      final vY =
          baselineY -
          ((rows[i].estimatedPortfolioValue / maxY).clamp(0.0, 1.0) *
              plotHeight);
      final cY =
          baselineY -
          ((rows[i].cumulativeInvested / maxY).clamp(0.0, 1.0) * plotHeight);
      valuePts.add(Offset(x, vY));
      invPts.add(Offset(x, cY));
    }

    if (valuePts.length > 1) {
      final area = _spline(valuePts, topPad, baselineY)
        ..lineTo(valuePts.last.dx, baselineY)
        ..lineTo(valuePts.first.dx, baselineY)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              SipCalculatorTheme.brightGreen.withValues(alpha: 0.25),
              SipCalculatorTheme.emerald.withValues(alpha: 0.02),
            ],
          ).createShader(Rect.fromLTWH(0, topPad, size.width, plotHeight)),
      );
      canvas.drawPath(
        _spline(invPts, topPad, baselineY),
        Paint()
          ..color = SipCalculatorTheme.deepNavy.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      canvas.drawPath(
        _spline(valuePts, topPad, baselineY),
        Paint()
          ..color = SipCalculatorTheme.emerald
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8
          ..strokeCap = StrokeCap.round,
      );
    }

    if (activeIndex != null &&
        activeIndex! >= 0 &&
        activeIndex! < valuePts.length) {
      final pt = valuePts[activeIndex!];
      canvas.drawLine(
        Offset(pt.dx, topPad),
        Offset(pt.dx, baselineY),
        Paint()
          ..color = SipCalculatorTheme.deepNavy.withValues(alpha: 0.3)
          ..strokeWidth = 1.2,
      );
      canvas.drawCircle(
        pt,
        7.5,
        Paint()..color = SipCalculatorTheme.emerald.withValues(alpha: 0.24),
      );
      canvas.drawCircle(pt, 4.8, Paint()..color = SipCalculatorTheme.emerald);
      canvas.drawCircle(pt, 2.0, Paint()..color = Colors.white);
    }
  }

  Path _spline(List<Offset> pts, double minY, double maxY) {
    final path = Path()..moveTo(pts.first.dx, pts.first.dy.clamp(minY, maxY));
    for (int i = 0; i < pts.length - 1; i++) {
      final midX = (pts[i].dx + pts[i + 1].dx) / 2.0;
      path.cubicTo(
        midX,
        pts[i].dy.clamp(minY, maxY),
        midX,
        pts[i + 1].dy.clamp(minY, maxY),
        pts[i + 1].dx,
        pts[i + 1].dy.clamp(minY, maxY),
      );
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _GrowthAreaPainter oldDelegate) {
    return oldDelegate.rows != rows ||
        oldDelegate.maxY != maxY ||
        oldDelegate.activeIndex != activeIndex;
  }
}
