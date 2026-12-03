import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../logic/portfolio_rebalancing_calculator.dart';
import '../../models/rebalancing_result.dart';
import 'portfolio_rebalancing_theme.dart';

class PortfolioDistributionChart extends StatefulWidget {
  final RebalancingResult result;
  final bool isMobile;

  const PortfolioDistributionChart({
    super.key,
    required this.result,
    required this.isMobile,
  });

  @override
  State<PortfolioDistributionChart> createState() =>
      _PortfolioDistributionChartState();
}

class _PortfolioDistributionChartState
    extends State<PortfolioDistributionChart> {
  String? _selectedCurrentId;
  String? _selectedProjectedId;

  @override
  Widget build(BuildContext context) {
    final currentSlices = widget.result.assetResults
        .where((a) => a.currentValue > 0.005)
        .toList();
    final projectedSlices = widget.result.assetResults
        .where((a) => a.projectedValueAfterRebalancing > 0.005)
        .toList();

    final colorMap = <String, Color>{};
    for (int i = 0; i < widget.result.assetResults.length; i++) {
      colorMap[widget.result.assetResults[i].assetId] =
          PortfolioRebalancingTheme.chartPalette[i %
              PortfolioRebalancingTheme.chartPalette.length];
    }

    final currentCard = _buildDonutCard(
      title: 'Current Portfolio Distribution',
      subtitle: 'Actual share across active non-zero holdings',
      totalValue: widget.result.totalPortfolioValue,
      slices: currentSlices
          .map(
            (a) => _SliceItem(
              id: a.assetId,
              name: a.assetName,
              value: a.currentValue,
              percent: a.currentAllocationPercent,
              color: colorMap[a.assetId]!,
            ),
          )
          .toList(),
      selectedId: _selectedCurrentId,
      onSelect: (id) => setState(
        () => _selectedCurrentId = _selectedCurrentId == id ? null : id,
      ),
    );

    final projectedCard = _buildDonutCard(
      title: 'Projected Portfolio Distribution',
      subtitle: 'Portfolio allocation after calculated rebalancing adjustments',
      totalValue: widget.result.totalPortfolioValue,
      slices: projectedSlices
          .map(
            (a) => _SliceItem(
              id: a.assetId,
              name: a.assetName,
              value: a.projectedValueAfterRebalancing,
              percent: a.targetPercent,
              color: colorMap[a.assetId]!,
            ),
          )
          .toList(),
      selectedId: _selectedProjectedId,
      onSelect: (id) => setState(
        () => _selectedProjectedId = _selectedProjectedId == id ? null : id,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 780) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: currentCard),
                const SizedBox(width: 14),
                Expanded(child: projectedCard),
              ],
            ),
          );
        }
        return Column(
          children: [currentCard, const SizedBox(height: 14), projectedCard],
        );
      },
    );
  }

  Widget _buildDonutCard({
    required String title,
    required String subtitle,
    required double totalValue,
    required List<_SliceItem> slices,
    required String? selectedId,
    required void Function(String id) onSelect,
  }) {
    final activeSlice = slices.where((s) => s.id == selectedId).firstOrNull;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(widget.isMobile ? 16 : 20),
      decoration: PortfolioRebalancingTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: PortfolioRebalancingTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: PortfolioRebalancingTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          if (slices.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: PortfolioRebalancingTheme.mainCanvas,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'No non-zero asset holdings to display.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: PortfolioRebalancingTheme.textSecondary,
                ),
              ),
            )
          else ...[
            Center(
              child: SizedBox(
                width: 162,
                height: 162,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(162, 162),
                      painter: _PortfolioDonutPainter(
                        slices: slices,
                        selectedId: selectedId,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          activeSlice != null
                              ? '${activeSlice.percent.toStringAsFixed(1)}%'
                              : 'Total Portfolio',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: PortfolioRebalancingTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          PortfolioRebalancingCalculator.formatHeadline(
                            activeSlice != null
                                ? activeSlice.value
                                : totalValue,
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: PortfolioRebalancingTheme.deepNavy,
                          ),
                        ),
                        if (activeSlice != null)
                          SizedBox(
                            width: 92,
                            child: Text(
                              activeSlice.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: activeSlice.color,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            ...slices.map((s) {
              final isSel = s.id == selectedId;
              return InkWell(
                onTap: () => onSelect(s.id),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: isSel
                        ? PortfolioRebalancingTheme.mintBg
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: s.color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSel
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: PortfolioRebalancingTheme.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        PortfolioRebalancingCalculator.formatInr(s.value),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: PortfolioRebalancingTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 48,
                        child: Text(
                          '${s.percent.toStringAsFixed(1)}%',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: PortfolioRebalancingTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}

class _SliceItem {
  final String id;
  final String name;
  final double value;
  final double percent;
  final Color color;

  const _SliceItem({
    required this.id,
    required this.name,
    required this.value,
    required this.percent,
    required this.color,
  });
}

class _PortfolioDonutPainter extends CustomPainter {
  final List<_SliceItem> slices;
  final String? selectedId;

  _PortfolioDonutPainter({required this.slices, this.selectedId});

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold<double>(0.0, (sum, s) => sum + s.value);
    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 14;
    final rect = Rect.fromCircle(center: center, radius: radius);

    double startAngle = -math.pi / 2;
    for (final s in slices) {
      final sweep = (s.value / total) * math.pi * 2;
      final isSel = s.id == selectedId;
      canvas.drawArc(
        rect,
        startAngle,
        sweep,
        false,
        Paint()
          ..color = s.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = isSel ? 26 : 21
          ..strokeCap = StrokeCap.butt,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _PortfolioDonutPainter oldDelegate) {
    return oldDelegate.slices != slices || oldDelegate.selectedId != selectedId;
  }
}
