import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../logic/retirement_calculator.dart';
import '../../models/retirement_projection_result.dart';
import 'retirement_planner_theme.dart';

class RetirementProjectionChart extends StatefulWidget {
  final RetirementProjectionResult result;
  final bool isMobile;

  const RetirementProjectionChart({
    super.key,
    required this.result,
    required this.isMobile,
  });

  @override
  State<RetirementProjectionChart> createState() =>
      _RetirementProjectionChartState();
}

class _RetirementProjectionChartState extends State<RetirementProjectionChart> {
  int? _activeIdx;

  @override
  void didUpdateWidget(covariant RetirementProjectionChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.result != widget.result) {
      _activeIdx = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.result.yearRows;
    double maxVal = 0.0;
    for (final r in rows) {
      maxVal = math.max(maxVal, math.max(r.estimatedWealth, r.totalInvested));
    }
    final ceiling = RetirementPlannerTheme.niceCeiling(maxVal);
    final activeRow =
        (_activeIdx != null && _activeIdx! >= 0 && _activeIdx! < rows.length)
        ? rows[_activeIdx!]
        : null;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(widget.isMobile ? 16 : 20),
      decoration: RetirementPlannerTheme.cardDecoration(),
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
                    'Retirement Wealth Growth',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: RetirementPlannerTheme.textPrimary,
                    ),
                  ),
                  Text(
                    'Projected cumulative corpus vs total invested principal',
                    style: TextStyle(
                      fontSize: 12,
                      color: RetirementPlannerTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 12,
                children: [
                  RetirementPlannerTheme.legendDot(
                    RetirementPlannerTheme.emerald,
                    'Projected Wealth',
                  ),
                  RetirementPlannerTheme.legendDot(
                    RetirementPlannerTheme.deepNavy,
                    'Total Invested',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (activeRow != null)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: RetirementPlannerTheme.deepNavy,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(
                    'Age ${activeRow.age} (${activeRow.yearLabel})',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Projected Corpus: ${RetirementCalculator.formatInr(activeRow.estimatedWealth)}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: RetirementPlannerTheme.brightGreen,
                    ),
                  ),
                  Text(
                    'Invested: ${RetirementCalculator.formatInr(activeRow.totalInvested)}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFFCBD5E1),
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(
            height: 210,
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children:
                        [
                              RetirementCalculator.formatCompact(ceiling),
                              RetirementCalculator.formatCompact(ceiling * 0.5),
                              '₹0',
                            ]
                            .map(
                              (lbl) => Text(
                                lbl,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: RetirementPlannerTheme.textSecondary,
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
                      void pickIndex(double dx) {
                        if (rows.isEmpty || constraints.maxWidth <= 0) return;
                        final idx = ((dx / constraints.maxWidth) * rows.length)
                            .floor()
                            .clamp(0, rows.length - 1);
                        if (_activeIdx != idx) {
                          setState(() => _activeIdx = idx);
                        }
                      }

                      return MouseRegion(
                        onHover: (e) => pickIndex(e.localPosition.dx),
                        onExit: (_) => setState(() => _activeIdx = null),
                        child: GestureDetector(
                          onTapDown: (d) => pickIndex(d.localPosition.dx),
                          child: CustomPaint(
                            size: Size(constraints.maxWidth, 210),
                            painter: _WealthGrowthLinePainter(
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
              children: _buildAxisLabels(rows),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildAxisLabels(List<RetirementYearRow> rows) {
    final step = math.max(1, (rows.length / (widget.isMobile ? 4 : 7)).ceil());
    return rows.asMap().entries.map((entry) {
      final show =
          entry.key == 0 ||
          entry.key == rows.length - 1 ||
          entry.key % step == 0;
      if (!show) return const SizedBox.shrink();
      return Flexible(
        child: Text(
          'Age ${entry.value.age}',
          maxLines: 1,
          overflow: TextOverflow.clip,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: _activeIdx == entry.key
                ? FontWeight.w800
                : FontWeight.w600,
            color: _activeIdx == entry.key
                ? RetirementPlannerTheme.deepNavy
                : RetirementPlannerTheme.textSecondary,
          ),
        ),
      );
    }).toList();
  }
}

class _WealthGrowthLinePainter extends CustomPainter {
  final List<RetirementYearRow> rows;
  final double maxY;
  final int? activeIndex;

  _WealthGrowthLinePainter({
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
      ..color = RetirementPlannerTheme.border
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
        ..color = RetirementPlannerTheme.textSecondary.withValues(alpha: 0.6)
        ..strokeWidth = 1.2,
    );

    final slotWidth = rows.length > 1
        ? size.width / (rows.length - 1)
        : size.width;
    final wealthPoints = <Offset>[];
    final investedPoints = <Offset>[];

    for (int i = 0; i < rows.length; i++) {
      final x = rows.length == 1 ? size.width / 2 : slotWidth * i;
      final wY =
          baselineY -
          ((rows[i].estimatedWealth / maxY).clamp(0.0, 1.0) * plotHeight);
      final invY =
          baselineY -
          ((rows[i].totalInvested / maxY).clamp(0.0, 1.0) * plotHeight);
      wealthPoints.add(Offset(x, wY));
      investedPoints.add(Offset(x, invY));
    }

    if (wealthPoints.length > 1) {
      final area = _spline(wealthPoints, topPad, baselineY)
        ..lineTo(wealthPoints.last.dx, baselineY)
        ..lineTo(wealthPoints.first.dx, baselineY)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              RetirementPlannerTheme.brightGreen.withValues(alpha: 0.25),
              RetirementPlannerTheme.emerald.withValues(alpha: 0.02),
            ],
          ).createShader(Rect.fromLTWH(0, topPad, size.width, plotHeight)),
      );

      // Invested principal line
      canvas.drawPath(
        _spline(investedPoints, topPad, baselineY),
        Paint()
          ..color = RetirementPlannerTheme.deepNavy.withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );

      // Wealth line
      canvas.drawPath(
        _spline(wealthPoints, topPad, baselineY),
        Paint()
          ..color = RetirementPlannerTheme.emerald
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8
          ..strokeCap = StrokeCap.round,
      );
    }

    if (activeIndex != null &&
        activeIndex! >= 0 &&
        activeIndex! < wealthPoints.length) {
      final pt = wealthPoints[activeIndex!];
      canvas.drawLine(
        Offset(pt.dx, topPad),
        Offset(pt.dx, baselineY),
        Paint()
          ..color = RetirementPlannerTheme.deepNavy.withValues(alpha: 0.3)
          ..strokeWidth = 1.2,
      );
      canvas.drawCircle(
        pt,
        7.5,
        Paint()..color = RetirementPlannerTheme.emerald.withValues(alpha: 0.25),
      );
      canvas.drawCircle(
        pt,
        4.8,
        Paint()..color = RetirementPlannerTheme.emerald,
      );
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
  bool shouldRepaint(covariant _WealthGrowthLinePainter oldDelegate) {
    return oldDelegate.rows != rows ||
        oldDelegate.maxY != maxY ||
        oldDelegate.activeIndex != activeIndex;
  }
}
