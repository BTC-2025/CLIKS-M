import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../logic/education_calculators.dart';

class CourseForecastAndChartsSection extends StatefulWidget {
  final PlanCostSnapshot snapshot;
  final ValueChanged<double> onAnnualIncreaseChanged;

  const CourseForecastAndChartsSection({
    super.key,
    required this.snapshot,
    required this.onAnnualIncreaseChanged,
  });

  @override
  State<CourseForecastAndChartsSection> createState() =>
      _CourseForecastAndChartsSectionState();
}

class _CourseForecastAndChartsSectionState
    extends State<CourseForecastAndChartsSection> {
  int? _selectedDoughnutIndex;
  int? _selectedBarIndex;

  @override
  Widget build(BuildContext context) {
    final s = widget.snapshot;
    final rate = s.plan.annualFeeIncreasePercent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Complete Course Cost Forecast Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    LucideIcons.calculator,
                    size: 17,
                    color: AppColors.primaryGreen,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Complete Course Cost Forecast',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkText,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Combines planned semester fees, one-time charges, confirmed payments, confirmed funding, and optional recurring fee escalation (one-time charges are excluded from escalation).',
                style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
              ),
              const SizedBox(height: 16),

              // Annual Fee Increase assumption slider
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Expected Annual Fee Increase (Recurring Fees Only)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkText,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${rate.toStringAsFixed(1)}% / yr',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: rate.clamp(0.0, 15.0),
                      min: 0.0,
                      max: 15.0,
                      divisions: 30,
                      activeColor: AppColors.primaryGreen,
                      label: '${rate.toStringAsFixed(1)}%',
                      onChanged: widget.onAnnualIncreaseChanged,
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [0.0, 3.0, 5.0, 8.0, 10.0].map((preset) {
                        final active = (rate - preset).abs() < 0.05;
                        return ChoiceChip(
                          label: Text('${preset.toStringAsFixed(0)}%'),
                          selected: active,
                          selectedColor: const Color(0xFFD6EFE0),
                          onSelected: (_) =>
                              widget.onAnnualIncreaseChanged(preset),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Forecast Summary Grid
              LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final cols = w >= 900 ? 3 : (w >= 540 ? 2 : 1);
                  const spacing = 12.0;
                  final boxW = (w - spacing * (cols - 1)) / cols;
                  final boxes = [
                    (
                      'Original Planned Course Cost',
                      formatEduInr(s.totalPlannedCourseCost),
                      'Base planned fees without escalation',
                      AppColors.darkText,
                    ),
                    (
                      'Projected Cost After Escalation',
                      formatEduInr(s.projectedCourseCost),
                      s.escalationImpact > 0
                          ? '+${formatEduInr(s.escalationImpact)} escalation impact'
                          : '0.0% escalation applied',
                      AppColors.primaryGreen,
                    ),
                    (
                      'Confirmed Paid Cost',
                      formatEduInr(s.totalFeesPaid),
                      'Outstanding: ${formatEduInr(s.outstandingCourseCost)}',
                      const Color(0xFF059669),
                    ),
                    (
                      'Confirmed Available Funding',
                      formatEduInr(s.confirmedAvailableFunding),
                      'Loan received + scholarships + confirmed funds',
                      AppColors.blue,
                    ),
                    (
                      'Expected Future Funding',
                      formatEduInr(s.expectedFutureFunding),
                      'Not counted as confirmed money available',
                      const Color(0xFF7C3AED),
                    ),
                    s.fundingSurplus > 0
                        ? (
                            'Projected Funding Surplus',
                            '+${formatEduInr(s.fundingSurplus)}',
                            'Confirmed funding exceeds current outstanding',
                            const Color(0xFF059669),
                          )
                        : (
                            'Estimated Funding Gap',
                            formatEduInr(s.estimatedFundingGap),
                            'Outstanding minus confirmed available funding',
                            s.estimatedFundingGap > 0
                                ? const Color(0xFFDC2626)
                                : const Color(0xFF059669),
                          ),
                  ];

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: boxes
                        .map(
                          (b) => Container(
                            width: boxW,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  b.$1,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    b.$2,
                                    style: TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                      color: b.$4,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  b.$3,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 4 Interactive Visualizations (2x2 on Desktop, Stacked on Mobile/Tablet)
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCol = constraints.maxWidth >= 820;
            final chart1 = _ChartCard(
              title: 'Course Expense Breakdown',
              subtitle: 'Doughnut distribution across planned fee categories',
              icon: LucideIcons.pieChart,
              child: _ExpenseBreakdownDoughnut(
                slices: s.categorySlices,
                totalAmount: s.totalPlannedCourseCost,
                selectedIndex: _selectedDoughnutIndex,
                onSelectSlice: (idx) =>
                    setState(() => _selectedDoughnutIndex = idx),
              ),
            );
            final chart2 = _ChartCard(
              title: 'Semester-Wise Fee Comparison',
              subtitle: 'Estimated total fees per academic semester',
              icon: LucideIcons.barChart2,
              child: _SemesterFeeBarChart(
                semesters: s.semesterSummaries,
                selectedIndex: _selectedBarIndex,
                onSelectBar: (idx) => setState(() => _selectedBarIndex = idx),
              ),
            );
            final chart3 = _ChartCard(
              title: 'Paid vs Outstanding',
              subtitle:
                  'Obligations vs confirmed payments (excludes expected disbursements)',
              icon: LucideIcons.scale,
              child: _PaidVsOutstandingVisual(
                totalObligation: s.totalPlannedCourseCost,
                paid: s.totalFeesPaid,
                outstanding: s.outstandingCourseCost,
              ),
            );
            final chart4 = _ChartCard(
              title: 'Funding Sources Overview',
              subtitle: 'Confirmed received funding vs future expected funds',
              icon: LucideIcons.coins,
              child: _FundingSourcesVisual(snapshot: s),
            );

            if (!twoCol) {
              return Column(
                children: [
                  chart1,
                  const SizedBox(height: 14),
                  chart2,
                  const SizedBox(height: 14),
                  chart3,
                  const SizedBox(height: 14),
                  chart4,
                ],
              );
            }
            return Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: chart1),
                    const SizedBox(width: 14),
                    Expanded(child: chart2),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: chart3),
                    const SizedBox(width: 14),
                    Expanded(child: chart4),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget child;

  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.primaryGreen),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.darkText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _ExpenseBreakdownDoughnut extends StatelessWidget {
  final List<CostCategorySlice> slices;
  final double totalAmount;
  final int? selectedIndex;
  final ValueChanged<int?> onSelectSlice;

  const _ExpenseBreakdownDoughnut({
    required this.slices,
    required this.totalAmount,
    required this.selectedIndex,
    required this.onSelectSlice,
  });

  @override
  Widget build(BuildContext context) {
    if (slices.isEmpty || totalAmount <= 0) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 34),
        child: Center(
          child: Text(
            'Add fee components to view expense breakdown.',
            style: TextStyle(fontSize: 12.5, color: AppColors.secondaryText),
          ),
        ),
      );
    }

    final activeSlice =
        selectedIndex != null &&
            selectedIndex! >= 0 &&
            selectedIndex! < slices.length
        ? slices[selectedIndex!]
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 380;
        final donut = SizedBox(
          width: 156,
          height: 156,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(156, 156),
                painter: _DoughnutPainter(
                  slices: slices,
                  selectedIndex: selectedIndex,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      activeSlice?.label ?? 'Total Course',
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.secondaryText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        formatCompactEduInr(activeSlice?.amount ?? totalAmount),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

        final legend = Column(
          children: List.generate(slices.length, (i) {
            final s = slices[i];
            final selected = selectedIndex == i;
            return InkWell(
              onTap: () => onSelectSlice(selected ? null : i),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFFF1F5F9)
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
                        s.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkText,
                        ),
                      ),
                    ),
                    Text(
                      '${formatEduInr(s.amount)} (${s.percentage.toStringAsFixed(0)}%)',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        );

        if (narrow) {
          return Column(children: [donut, const SizedBox(height: 14), legend]);
        }
        return Row(
          children: [
            donut,
            const SizedBox(width: 16),
            Expanded(child: legend),
          ],
        );
      },
    );
  }
}

class _DoughnutPainter extends CustomPainter {
  final List<CostCategorySlice> slices;
  final int? selectedIndex;

  const _DoughnutPainter({required this.slices, required this.selectedIndex});

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold<double>(0.0, (s, x) => s + x.amount);
    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 14;
    double startAngle = -math.pi / 2;

    for (int i = 0; i < slices.length; i++) {
      final s = slices[i];
      final sweep = (s.amount / total) * (math.pi * 2);
      final paint = Paint()
        ..color = s.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = selectedIndex == i ? 24 : 20
        ..strokeCap = StrokeCap.butt;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        math.max(0.02, sweep - 0.03),
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DoughnutPainter oldDelegate) =>
      oldDelegate.slices != slices ||
      oldDelegate.selectedIndex != selectedIndex;
}

class _SemesterFeeBarChart extends StatelessWidget {
  final List<SemesterFinancialSummary> semesters;
  final int? selectedIndex;
  final ValueChanged<int?> onSelectBar;

  const _SemesterFeeBarChart({
    required this.semesters,
    required this.selectedIndex,
    required this.onSelectBar,
  });

  @override
  Widget build(BuildContext context) {
    if (semesters.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 34),
        child: Center(
          child: Text(
            'Add semesters and fees to compare semester totals.',
            style: TextStyle(fontSize: 12.5, color: AppColors.secondaryText),
          ),
        ),
      );
    }

    final maxFee = semesters.fold<double>(
      1.0,
      (m, s) => math.max(m, s.totalFees),
    );

    final active =
        selectedIndex != null &&
            selectedIndex! >= 0 &&
            selectedIndex! < semesters.length
        ? semesters[selectedIndex!]
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (active != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${active.semester.semesterName}: Total ${formatEduInr(active.totalFees)} • Paid ${formatEduInr(active.paidAmount)} • Outstanding ${formatEduInr(active.outstandingAmount)}',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryGreen,
              ),
            ),
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 320),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(semesters.length, (i) {
                final s = semesters[i];
                final totalH = math.max(6.0, (s.totalFees / maxFee) * 120.0);
                final paidH = s.totalFees > 0
                    ? math.min(totalH, (s.paidAmount / maxFee) * 120.0)
                    : 0.0;
                final isSelected = selectedIndex == i;

                return GestureDetector(
                  onTap: () => onSelectBar(isSelected ? null : i),
                  child: Container(
                    width: 48,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          formatCompactEduInr(s.totalFees),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF475569),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 124,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Stack(
                              alignment: Alignment.bottomCenter,
                              children: [
                                Container(
                                  width: 24,
                                  height: totalH,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? const Color(0xFF1D4ED8)
                                        : const Color(0xFFBFDBFE),
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(6),
                                    ),
                                  ),
                                ),
                                if (paidH > 0)
                                  Container(
                                    width: 24,
                                    height: paidH,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF059669),
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(6),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Sem ${s.semester.semesterNumber}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: isSelected
                                ? FontWeight.w800
                                : FontWeight.w600,
                            color: isSelected
                                ? AppColors.primaryGreen
                                : AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Wrap(
          spacing: 14,
          children: [
            _LegendDot(color: Color(0xFFBFDBFE), label: 'Estimated Fee'),
            _LegendDot(color: Color(0xFF059669), label: 'Confirmed Paid'),
          ],
        ),
      ],
    );
  }
}

class _PaidVsOutstandingVisual extends StatelessWidget {
  final double totalObligation;
  final double paid;
  final double outstanding;

  const _PaidVsOutstandingVisual({
    required this.totalObligation,
    required this.paid,
    required this.outstanding,
  });

  @override
  Widget build(BuildContext context) {
    final paidFrac = totalObligation > 0
        ? (paid / totalObligation).clamp(0.0, 1.0)
        : 0.0;
    final outFrac = totalObligation > 0
        ? (outstanding / totalObligation).clamp(0.0, 1.0)
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MetricBarRow(
          label: 'Total Fee Obligations',
          amount: formatEduInr(totalObligation),
          fraction: totalObligation > 0 ? 1.0 : 0.0,
          color: const Color(0xFF334155),
        ),
        const SizedBox(height: 12),
        _MetricBarRow(
          label:
              'Confirmed Fees Paid (${(paidFrac * 100).toStringAsFixed(0)}%)',
          amount: formatEduInr(paid),
          fraction: paidFrac,
          color: const Color(0xFF059669),
        ),
        const SizedBox(height: 12),
        _MetricBarRow(
          label: 'Outstanding Unpaid (${(outFrac * 100).toStringAsFixed(0)}%)',
          amount: formatEduInr(outstanding),
          fraction: outFrac,
          color: const Color(0xFFDC2626),
        ),
      ],
    );
  }
}

class _FundingSourcesVisual extends StatelessWidget {
  final PlanCostSnapshot snapshot;

  const _FundingSourcesVisual({required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final loanRec = snapshot.loanSummary.totalReceived;
    final schRec = snapshot.fundingSummary.scholarshipsReceived;
    final famRec = snapshot.fundingSummary.familyContributionReceived;
    final savRec = snapshot.fundingSummary.personalSavingsReceived;
    final otherRec = snapshot.fundingSummary.otherConfirmedReceived;
    final expected = snapshot.expectedFutureFunding;

    final maxVal = [
      loanRec,
      schRec,
      famRec,
      savRec,
      otherRec,
      expected,
      1.0,
    ].reduce(math.max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MetricBarRow(
          label: 'Loan Disbursements Received (Confirmed)',
          amount: formatEduInr(loanRec),
          fraction: loanRec / maxVal,
          color: AppColors.blue,
        ),
        const SizedBox(height: 10),
        _MetricBarRow(
          label: 'Scholarships & Grants Received (Confirmed)',
          amount: formatEduInr(schRec),
          fraction: schRec / maxVal,
          color: const Color(0xFF059669),
        ),
        const SizedBox(height: 10),
        _MetricBarRow(
          label: 'Family Contributions (Confirmed)',
          amount: formatEduInr(famRec),
          fraction: famRec / maxVal,
          color: const Color(0xFF0D9488),
        ),
        const SizedBox(height: 10),
        _MetricBarRow(
          label: 'Personal Savings & Other Confirmed',
          amount: formatEduInr(savRec + otherRec),
          fraction: (savRec + otherRec) / maxVal,
          color: const Color(0xFF7C3AED),
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: AppColors.border),
        const SizedBox(height: 10),
        _MetricBarRow(
          label: 'Expected Future Funding (Planned — Not Yet Received)',
          amount: formatEduInr(expected),
          fraction: expected / maxVal,
          color: const Color(0xFFD97706),
        ),
      ],
    );
  }
}

class _MetricBarRow extends StatelessWidget {
  final String label;
  final String amount;
  final double fraction;
  final Color color;

  const _MetricBarRow({
    required this.label,
    required this.amount,
    required this.fraction,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkText,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              amount,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: fraction.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: const Color(0xFFF1F5F9),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.secondaryText),
        ),
      ],
    );
  }
}
