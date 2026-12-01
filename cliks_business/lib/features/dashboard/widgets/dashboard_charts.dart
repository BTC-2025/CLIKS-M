import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../analytics/dashboard_analytics_aggregator.dart';
import '../theme/dashboard_theme.dart';

/// Financial Analytics Center — the visual centerpiece of Books Console.
///
/// Uses an intentional asymmetric desktop grid with large primary charts,
/// reconciled category figures, zero-centred diverging cash flow columns,
/// verified personal budget checks, a current-month calendar heatmap, and
/// date-aware recurring commitment tracking.
class FinancialAnalyticsCenter extends StatelessWidget {
  final DashboardAnalyticsSnapshot snapshot;
  final int monthsWindow;
  final ValueChanged<int> onMonthsWindowChanged;
  final VoidCallback onNavigateExpenses;
  final VoidCallback onNavigateGoalBuckets;
  final VoidCallback onNavigateSegregation;
  final VoidCallback onNavigateWallet;
  final bool isLoading;
  final String? errorMessage;

  const FinancialAnalyticsCenter({
    super.key,
    required this.snapshot,
    required this.monthsWindow,
    required this.onMonthsWindowChanged,
    required this.onNavigateExpenses,
    required this.onNavigateGoalBuckets,
    required this.onNavigateSegregation,
    required this.onNavigateWallet,
    this.isLoading = false,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktopLayout = DashboardTheme.isDesktop(screenWidth);
    final isCompact = DashboardTheme.isMobile(screenWidth);

    final chart1 = _IncomeVsExpenseChartCard(
      series: snapshot.monthlySeries,
      monthsWindow: monthsWindow,
      periodRangeLabel: snapshot.periodRangeLabel,
      activeMonthsCount: snapshot.activeMonthsInWindowCount,
      isCompact: isCompact,
      isLoading: isLoading,
      errorMessage: errorMessage,
    );

    final chart2 = _ExpenseBreakdownChartCard(
      slices: snapshot.expenseCategories,
      reconciledTotal: snapshot.categoryBreakdownSum,
      periodRangeLabel: snapshot.periodRangeLabel,
      isCompact: isCompact,
      isLoading: isLoading,
      errorMessage: errorMessage,
    );

    final chart3 = _CashFlowDivergingChartCard(
      series: snapshot.monthlySeries,
      periodRangeLabel: snapshot.periodRangeLabel,
      activeMonthsCount: snapshot.activeMonthsInWindowCount,
      isCompact: isCompact,
      isLoading: isLoading,
      errorMessage: errorMessage,
    );

    final chart4 = _BudgetVsActualChartCard(
      budgets: snapshot.reconciledBudgets,
      unavailableReason: snapshot.budgetUnavailableReason,
      isCompact: isCompact,
      isLoading: isLoading,
      errorMessage: errorMessage,
      onManageBudgets: onNavigateExpenses,
    );

    final chart5 = _DailySpendingHeatmapCard(
      dailyMap: snapshot.dailySpendingMap,
      windowMonths: snapshot.heatmapWindowMonths,
      defaultMonth: snapshot.defaultHeatmapMonth,
      maxDailySpendInWindow: snapshot.maxDailySpendInWindow,
      hasAnyExpenseHistory: snapshot.hasExpenseTransactions,
      isCompact: isCompact,
      isLoading: isLoading,
      errorMessage: errorMessage,
    );

    final chart6 = _SavingsProgressCard(
      hasGoalSource: snapshot.hasSavingsGoalSource,
      isCompact: isCompact,
      isLoading: isLoading,
      onOpenGoalBuckets: onNavigateGoalBuckets,
      onOpenSegregation: onNavigateSegregation,
    );

    final chart7 = _AccountDistributionCard(
      hasAccountBalances: snapshot.hasAccountBalanceSource,
      isCompact: isCompact,
      isLoading: isLoading,
      onOpenWallet: onNavigateWallet,
    );

    final chart8 = _RecurringExpensesCard(
      summary: snapshot.recurringSummary,
      referenceDate: snapshot.currentReferenceDate,
      isCompact: isCompact,
      isLoading: isLoading,
      onManageSubscriptions: onNavigateExpenses,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header + Period Range + 6M / 12M Control
        LayoutBuilder(
          builder: (context, constraints) {
            final narrowHeader = constraints.maxWidth < 640;
            final titleBlock = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: DashboardTheme.deepNavy,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        LucideIcons.barChart3,
                        size: 17,
                        color: DashboardTheme.brightGreen,
                      ),
                    ),
                    Text(
                      'Financial Analytics Center',
                      style: DashboardTheme.sectionTitle(screenWidth),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: DashboardTheme.border),
                      ),
                      child: Text(
                        snapshot.periodRangeLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: DashboardTheme.deepNavy,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                const Text(
                  'Reconciled multi-chart telemetry derived locally from your confirmed ledger entries, budgets, and recurring commitments.',
                  style: DashboardTheme.subtitle,
                ),
              ],
            );

            final timeframeToggle = _TimeframeToggle(
              selectedMonths: monthsWindow,
              onChanged: onMonthsWindowChanged,
            );

            if (narrowHeader) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  titleBlock,
                  const SizedBox(height: 12),
                  timeframeToggle,
                ],
              );
            }
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(child: titleBlock),
                const SizedBox(width: 16),
                timeframeToggle,
              ],
            );
          },
        ),
        const SizedBox(height: 12),

        if (isDesktopLayout) ...[
          // Paired masonry columns for Trends (left) & Breakdowns/Budgets (right)
          // Eliminates uneven row whitespace below Chart 1 when Chart 2 is taller.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 64,
                child: Column(
                  children: [chart1, const SizedBox(height: 12), chart3],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 36,
                child: Column(
                  children: [chart2, const SizedBox(height: 12), chart4],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Row 3: 55% Daily Spending Heatmap | 45% Savings Progress
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 55, child: chart5),
              const SizedBox(width: 12),
              Expanded(flex: 45, child: chart6),
            ],
          ),
          const SizedBox(height: 12),

          // Row 4: Account Balance Distribution | Recurring Commitments
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 48, child: chart7),
              const SizedBox(width: 12),
              Expanded(flex: 52, child: chart8),
            ],
          ),
        ] else ...[
          chart1,
          const SizedBox(height: 12),
          chart2,
          const SizedBox(height: 12),
          chart3,
          const SizedBox(height: 12),
          chart4,
          const SizedBox(height: 12),
          chart5,
          const SizedBox(height: 12),
          chart6,
          const SizedBox(height: 12),
          chart7,
          const SizedBox(height: 12),
          chart8,
        ],
      ],
    );
  }
}

class _TimeframeToggle extends StatelessWidget {
  final int selectedMonths;
  final ValueChanged<int> onChanged;

  const _TimeframeToggle({
    required this.selectedMonths,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: DashboardTheme.border),
        boxShadow: [
          BoxShadow(
            color: DashboardTheme.deepNavy.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [6, 12].map((months) {
          final isSelected = selectedMonths == months;
          return GestureDetector(
            onTap: () => onChanged(months),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: isSelected
                    ? DashboardTheme.deepNavy
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${months}M',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? Colors.white
                      : DashboardTheme.textSecondary,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Shared Chart Card Shell
// -----------------------------------------------------------------------------

class _ChartCardShell extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final Widget? trailing;
  final Widget child;
  final bool isCompact;
  final bool isLoading;
  final String? errorMessage;

  const _ChartCardShell({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
    this.iconColor = DashboardTheme.primaryEmerald,
    this.iconBgColor = DashboardTheme.mint,
    this.trailing,
    this.isCompact = false,
    this.isLoading = false,
    this.errorMessage,
  });

  @override
  State<_ChartCardShell> createState() => _ChartCardShellState();
}

class _ChartCardShellState extends State<_ChartCardShell> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.all(widget.isCompact ? 14 : 18),
        decoration: DashboardTheme.slateCardDecoration(isHovered: _hovered),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final stackTrailing =
                    widget.trailing != null && constraints.maxWidth < 430;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: widget.iconBgColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: widget.iconColor.withValues(alpha: 0.18),
                            ),
                          ),
                          child: Center(
                            child: Icon(
                              widget.icon,
                              size: 17,
                              color: widget.iconColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.title,
                                style: DashboardTheme.chartTitle(screenWidth),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.subtitle,
                                style: DashboardTheme.subtitle,
                              ),
                            ],
                          ),
                        ),
                        if (widget.trailing != null && !stackTrailing) ...[
                          const SizedBox(width: 8),
                          Flexible(flex: 0, child: widget.trailing!),
                        ],
                      ],
                    ),
                    if (stackTrailing) ...[
                      const SizedBox(height: 10),
                      widget.trailing!,
                    ],
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            if (widget.isLoading)
              const _ChartSkeletonPlaceholder()
            else if (widget.errorMessage != null)
              _ChartStatusPlaceholder(
                icon: LucideIcons.alertCircle,
                iconColor: DashboardTheme.danger,
                bgColor: const Color(0xFFFEF2F2),
                title: 'Unable to render visualization',
                message: widget.errorMessage!,
              )
            else
              widget.child,
          ],
        ),
      ),
    );
  }
}

class _ChartSkeletonPlaceholder extends StatelessWidget {
  const _ChartSkeletonPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: DashboardTheme.elevatedSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DashboardTheme.border),
      ),
      child: const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            color: DashboardTheme.primaryEmerald,
          ),
        ),
      ),
    );
  }
}

class _ChartStatusPlaceholder extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String message;
  final Widget? action;

  const _ChartStatusPlaceholder({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
      decoration: BoxDecoration(
        color: DashboardTheme.elevatedSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DashboardTheme.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: iconColor.withValues(alpha: 0.2)),
            ),
            child: Center(child: Icon(icon, size: 19, color: iconColor)),
          ),
          const SizedBox(height: 11),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: DashboardTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: DashboardTheme.subtitle,
          ),
          if (action != null) ...[const SizedBox(height: 14), action!],
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  final bool isLine;

  const _LegendDot({
    required this.color,
    required this.label,
    this.isLine = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLine)
          SizedBox(
            width: 16,
            height: 10,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 2.5,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Container(
                  width: 6.5,
                  height: 6.5,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: 2),
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        const SizedBox(width: 5.5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: DashboardTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}

void _drawDashedLine(
  Canvas canvas,
  Offset start,
  Offset end,
  Paint paint, {
  double dash = 4.0,
  double gap = 4.0,
}) {
  final delta = end - start;
  final distance = delta.distance;
  if (distance <= 0) return;
  final unit = delta / distance;
  double drawn = 0.0;
  while (drawn < distance) {
    final segEnd = math.min(drawn + dash, distance);
    canvas.drawLine(start + unit * drawn, start + unit * segEnd, paint);
    drawn += dash + gap;
  }
}

/// Builds a smooth horizontal-tangent S-curve path clamped to [minY, maxY]
/// so sharp month-to-month jumps (e.g. ₹0 to ₹42,500 back to ₹0) never
/// overshoot below ₹0 or above maxY.
Path _buildBoundedSplinePath(
  List<Offset> points, {
  required double minY,
  required double maxY,
}) {
  final path = Path();
  if (points.isEmpty) return path;

  final firstY = points.first.dy.clamp(minY, maxY);
  path.moveTo(points.first.dx, firstY);

  for (int i = 0; i < points.length - 1; i++) {
    final p0 = points[i];
    final p1 = points[i + 1];
    final y0 = p0.dy.clamp(minY, maxY);
    final y1 = p1.dy.clamp(minY, maxY);
    final midX = (p0.dx + p1.dx) / 2.0;
    path.cubicTo(midX, y0, midX, y1, p1.dx, y1);
  }
  return path;
}

Path _buildBoundedAreaPath(
  List<Offset> points, {
  required double baselineY,
  required double minY,
  required double maxY,
}) {
  if (points.isEmpty) return Path();
  final spline = _buildBoundedSplinePath(points, minY: minY, maxY: maxY);
  spline
    ..lineTo(points.last.dx, baselineY)
    ..lineTo(points.first.dx, baselineY)
    ..close();
  return spline;
}

void _drawSplineNode(
  Canvas canvas,
  Offset center, {
  required Color accent,
  required bool isActive,
  required bool isZeroValue,
  double baseRadius = 3.6,
}) {
  if (isZeroValue && !isActive) {
    // Confirmed ₹0 subtle hollow marker
    canvas.drawCircle(center, 3.0, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      3.0,
      Paint()
        ..color = accent.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    return;
  }

  final haloRadius = isActive ? baseRadius + 5.5 : baseRadius + 3.2;
  canvas.drawCircle(
    center,
    haloRadius,
    Paint()..color = accent.withValues(alpha: isActive ? 0.24 : 0.14),
  );
  canvas.drawCircle(
    center,
    isActive ? baseRadius + 1.4 : baseRadius,
    Paint()..color = accent,
  );
  canvas.drawCircle(
    center,
    isActive ? 2.6 : 1.9,
    Paint()..color = Colors.white,
  );
}

// -----------------------------------------------------------------------------
// CHART 1: Monthly Inflow vs Outflow (Creative Dual-Spline Area Line Chart)
// -----------------------------------------------------------------------------

class _IncomeVsExpenseChartCard extends StatefulWidget {
  final List<MonthlyCashFlowBucket> series;
  final int monthsWindow;
  final String periodRangeLabel;
  final int activeMonthsCount;
  final bool isCompact;
  final bool isLoading;
  final String? errorMessage;

  const _IncomeVsExpenseChartCard({
    required this.series,
    required this.monthsWindow,
    required this.periodRangeLabel,
    required this.activeMonthsCount,
    required this.isCompact,
    required this.isLoading,
    this.errorMessage,
  });

  @override
  State<_IncomeVsExpenseChartCard> createState() =>
      _IncomeVsExpenseChartCardState();
}

class _IncomeVsExpenseChartCardState extends State<_IncomeVsExpenseChartCard> {
  int? _activeIndex;

  @override
  Widget build(BuildContext context) {
    final hasAnyData = widget.series.any((b) => b.income > 0 || b.expense > 0);
    final maxValue = widget.series.fold<double>(
      0.0,
      (prev, b) => math.max(prev, math.max(b.income, b.expense)),
    );
    final niceMax = maxValue <= 0 ? 1000.0 : _niceCeiling(maxValue);

    final activeBucket =
        (_activeIndex != null &&
            _activeIndex! >= 0 &&
            _activeIndex! < widget.series.length)
        ? widget.series[_activeIndex!]
        : null;

    return _ChartCardShell(
      title: 'Monthly Inflow vs Outflow',
      subtitle:
          '${widget.periodRangeLabel} · ${widget.activeMonthsCount} active month(s) with confirmed entries; other months ₹0',
      icon: LucideIcons.trendingUp,
      iconColor: DashboardTheme.primaryEmerald,
      iconBgColor: DashboardTheme.mint,
      isCompact: widget.isCompact,
      isLoading: widget.isLoading,
      errorMessage: widget.errorMessage,
      trailing: const Wrap(
        spacing: 12,
        children: [
          _LegendDot(
            color: DashboardTheme.primaryEmerald,
            label: 'Inflow',
            isLine: true,
          ),
          _LegendDot(
            color: DashboardTheme.coral,
            label: 'Outflow',
            isLine: true,
          ),
        ],
      ),
      child: !hasAnyData
          ? const _ChartStatusPlaceholder(
              icon: LucideIcons.trendingUp,
              iconColor: DashboardTheme.primaryEmerald,
              bgColor: DashboardTheme.mint,
              title: 'No monthly transaction history in this window',
              message:
                  'Record income or expense ledger entries within the reporting period to inspect monthly inflow vs outflow.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (activeBucket != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: DashboardTheme.deepNavy,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      children: [
                        Text(
                          activeBucket.label,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Inflow: ${formatInrCurrency(activeBucket.income)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: DashboardTheme.brightGreen,
                          ),
                        ),
                        Text(
                          'Outflow: ${formatInrCurrency(activeBucket.expense)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFFCA5A5),
                          ),
                        ),
                        Text(
                          activeBucket.hasRecordedActivity
                              ? 'Confirmed ledger month'
                              : 'Confirmed ₹0 month',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                      ],
                    ),
                  ),
                SizedBox(
                  height: 204,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 50,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6, bottom: 2),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children:
                                [
                                      formatCompactInr(niceMax),
                                      formatCompactInr(niceMax * 0.5),
                                      '₹0',
                                    ]
                                    .map(
                                      (lbl) => Text(
                                        lbl,
                                        style: DashboardTheme.axisLabel
                                            .copyWith(
                                              fontSize: 10.5,
                                              color: DashboardTheme.textMuted,
                                            ),
                                      ),
                                    )
                                    .toList(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return MouseRegion(
                              onHover: (event) => _updateHovered(
                                event.localPosition.dx,
                                constraints.maxWidth,
                              ),
                              onExit: (_) =>
                                  setState(() => _activeIndex = null),
                              child: GestureDetector(
                                onTapDown: (details) => _updateHovered(
                                  details.localPosition.dx,
                                  constraints.maxWidth,
                                ),
                                child: CustomPaint(
                                  size: Size(constraints.maxWidth, 204),
                                  painter: _InflowOutflowSplinePainter(
                                    series: widget.series,
                                    maxY: niceMax,
                                    activeIndex: _activeIndex,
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
                  padding: const EdgeInsets.only(left: 60),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: widget.series.asMap().entries.map((entry) {
                      final dense =
                          widget.isCompact || widget.series.length > 6;
                      final showLabel =
                          !dense ||
                          entry.key % 2 == 0 ||
                          entry.key == widget.series.length - 1;
                      final isActive = _activeIndex == entry.key;
                      return Flexible(
                        child: Text(
                          showLabel ? entry.value.label : '',
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          textAlign: TextAlign.center,
                          style: DashboardTheme.axisLabel.copyWith(
                            fontSize: 10.5,
                            fontWeight: isActive
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: isActive
                                ? DashboardTheme.deepNavy
                                : DashboardTheme.textSecondary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
    );
  }

  void _updateHovered(double dx, double width) {
    if (widget.series.isEmpty || width <= 0) return;
    final idx = ((dx / width) * widget.series.length).floor().clamp(
      0,
      widget.series.length - 1,
    );
    if (_activeIndex != idx) {
      setState(() => _activeIndex = idx);
    }
  }
}

class _InflowOutflowSplinePainter extends CustomPainter {
  final List<MonthlyCashFlowBucket> series;
  final double maxY;
  final int? activeIndex;

  _InflowOutflowSplinePainter({
    required this.series,
    required this.maxY,
    this.activeIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (series.isEmpty || maxY <= 0) return;

    const topPad = 12.0;
    const bottomPad = 6.0;
    final baselineY = size.height - bottomPad;
    final plotHeight = math.max(1.0, baselineY - topPad);

    // Subtle dashed upper/mid guides + crisp ₹0 baseline
    final guidePaint = Paint()
      ..color = DashboardTheme.border.withValues(alpha: 0.75)
      ..strokeWidth = 1;
    _drawDashedLine(
      canvas,
      Offset(0, topPad),
      Offset(size.width, topPad),
      guidePaint,
      dash: 4,
      gap: 5,
    );
    _drawDashedLine(
      canvas,
      Offset(0, topPad + plotHeight * 0.5),
      Offset(size.width, topPad + plotHeight * 0.5),
      guidePaint,
      dash: 4,
      gap: 5,
    );
    canvas.drawLine(
      Offset(0, baselineY),
      Offset(size.width, baselineY),
      Paint()
        ..color = DashboardTheme.textMuted.withValues(alpha: 0.7)
        ..strokeWidth = 1.4,
    );

    final slotWidth = size.width / series.length;
    final inflowPoints = <Offset>[];
    final outflowPoints = <Offset>[];

    for (int i = 0; i < series.length; i++) {
      final bucket = series[i];
      final x = slotWidth * i + slotWidth / 2;

      // Subtle vertical month grid hairline
      _drawDashedLine(
        canvas,
        Offset(x, topPad),
        Offset(x, baselineY),
        Paint()
          ..color = DashboardTheme.border.withValues(alpha: 0.35)
          ..strokeWidth = 1,
        dash: 3,
        gap: 5,
      );

      final incRatio = (bucket.income / maxY).clamp(0.0, 1.0);
      final expRatio = (bucket.expense / maxY).clamp(0.0, 1.0);

      inflowPoints.add(Offset(x, baselineY - incRatio * plotHeight));
      outflowPoints.add(Offset(x, baselineY - expRatio * plotHeight));
    }

    // Active month highlight column + crosshair
    if (activeIndex != null &&
        activeIndex! >= 0 &&
        activeIndex! < series.length) {
      final activeX = slotWidth * activeIndex! + slotWidth / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            slotWidth * activeIndex! + 2,
            topPad - 4,
            slotWidth - 4,
            plotHeight + 4,
          ),
          const Radius.circular(10),
        ),
        Paint()..color = DashboardTheme.elevatedSurface.withValues(alpha: 0.85),
      );
      _drawDashedLine(
        canvas,
        Offset(activeX, topPad),
        Offset(activeX, baselineY),
        Paint()
          ..color = DashboardTheme.deepNavy.withValues(alpha: 0.35)
          ..strokeWidth = 1.2,
        dash: 4,
        gap: 3,
      );
    }

    // 1. Outflow area ribbon & spline (layered behind Inflow)
    final hasOutflow = series.any((b) => b.expense > 0);
    if (hasOutflow && outflowPoints.length > 1) {
      final outflowArea = _buildBoundedAreaPath(
        outflowPoints,
        baselineY: baselineY,
        minY: topPad,
        maxY: baselineY,
      );
      canvas.drawPath(
        outflowArea,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              DashboardTheme.coral.withValues(alpha: 0.22),
              DashboardTheme.coral.withValues(alpha: 0.01),
            ],
          ).createShader(Rect.fromLTWH(0, topPad, size.width, plotHeight)),
      );
    }

    if (outflowPoints.length > 1) {
      final outflowStroke = _buildBoundedSplinePath(
        outflowPoints,
        minY: topPad,
        maxY: baselineY,
      );
      canvas.drawPath(
        outflowStroke,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFF87171), DashboardTheme.coral],
          ).createShader(Rect.fromLTWH(0, topPad, size.width, plotHeight))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // 2. Inflow area ribbon & spline
    final hasInflow = series.any((b) => b.income > 0);
    if (hasInflow && inflowPoints.length > 1) {
      final inflowArea = _buildBoundedAreaPath(
        inflowPoints,
        baselineY: baselineY,
        minY: topPad,
        maxY: baselineY,
      );
      canvas.drawPath(
        inflowArea,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              DashboardTheme.brightGreen.withValues(alpha: 0.24),
              DashboardTheme.primaryEmerald.withValues(alpha: 0.01),
            ],
          ).createShader(Rect.fromLTWH(0, topPad, size.width, plotHeight)),
      );
    }

    if (inflowPoints.length > 1) {
      final inflowStroke = _buildBoundedSplinePath(
        inflowPoints,
        minY: topPad,
        maxY: baselineY,
      );
      canvas.drawPath(
        inflowStroke,
        Paint()
          ..shader = const LinearGradient(
            colors: [DashboardTheme.primaryEmerald, DashboardTheme.brightGreen],
          ).createShader(Rect.fromLTWH(0, topPad, size.width, plotHeight))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // 3. Draw crisp vertex markers for each month
    for (int i = 0; i < series.length; i++) {
      final bucket = series[i];
      final isActive = activeIndex == i;
      _drawSplineNode(
        canvas,
        outflowPoints[i],
        accent: DashboardTheme.coral,
        isActive: isActive,
        isZeroValue: bucket.expense <= 0,
      );
      _drawSplineNode(
        canvas,
        inflowPoints[i],
        accent: DashboardTheme.primaryEmerald,
        isActive: isActive,
        isZeroValue: bucket.income <= 0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _InflowOutflowSplinePainter oldDelegate) {
    return oldDelegate.series != series ||
        oldDelegate.maxY != maxY ||
        oldDelegate.activeIndex != activeIndex;
  }
}

// -----------------------------------------------------------------------------
// CHART 2: Category Spend Breakdown (Reconciled Doughnut Chart)
// -----------------------------------------------------------------------------

class _ExpenseBreakdownChartCard extends StatefulWidget {
  final List<ExpenseCategorySlice> slices;
  final double reconciledTotal;
  final String periodRangeLabel;
  final bool isCompact;
  final bool isLoading;
  final String? errorMessage;

  const _ExpenseBreakdownChartCard({
    required this.slices,
    required this.reconciledTotal,
    required this.periodRangeLabel,
    required this.isCompact,
    required this.isLoading,
    this.errorMessage,
  });

  @override
  State<_ExpenseBreakdownChartCard> createState() =>
      _ExpenseBreakdownChartCardState();
}

class _ExpenseBreakdownChartCardState
    extends State<_ExpenseBreakdownChartCard> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final activeSlice =
        (_selectedIndex != null &&
            _selectedIndex! >= 0 &&
            _selectedIndex! < widget.slices.length)
        ? widget.slices[_selectedIndex!]
        : null;

    return _ChartCardShell(
      title: 'Category Spend Breakdown',
      subtitle: 'Reconciled outflow by category (${widget.periodRangeLabel})',
      icon: LucideIcons.pieChart,
      iconColor: DashboardTheme.violet,
      iconBgColor: const Color(0xFFF5F3FF),
      isCompact: widget.isCompact,
      isLoading: widget.isLoading,
      errorMessage: widget.errorMessage,
      child: widget.slices.isEmpty
          ? const _ChartStatusPlaceholder(
              icon: LucideIcons.pieChart,
              iconColor: DashboardTheme.violet,
              bgColor: Color(0xFFF5F3FF),
              title: 'No categorized spending in this window',
              message:
                  'Categorized expense transactions in the selected period will automatically appear here.',
            )
          : Column(
              children: [
                SizedBox(
                  height: 158,
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 148,
                          height: 148,
                          child: CustomPaint(
                            painter: _DoughnutPainter(
                              slices: widget.slices,
                              selectedIndex: _selectedIndex,
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              activeSlice != null
                                  ? '${activeSlice.percentage.toStringAsFixed(1)}%'
                                  : 'Window Outflow',
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: DashboardTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              formatInrCurrency(
                                activeSlice != null
                                    ? activeSlice.amount
                                    : widget.reconciledTotal,
                              ),
                              style: DashboardTheme.numericMedium.copyWith(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: DashboardTheme.deepNavy,
                              ),
                            ),
                            if (activeSlice != null)
                              SizedBox(
                                width: 92,
                                child: Text(
                                  activeSlice.category,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: DashboardTheme.primaryEmerald,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ...widget.slices.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final slice = entry.value;
                  final isSelected = _selectedIndex == idx;
                  return InkWell(
                    onTap: () => setState(() {
                      _selectedIndex = isSelected ? null : idx;
                    }),
                    borderRadius: BorderRadius.circular(10),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5.5,
                      ),
                      margin: const EdgeInsets.only(bottom: 2),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? DashboardTheme.mint
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: slice.color,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              slice.category,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: DashboardTheme.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            formatInrCurrency(slice.amount),
                            style: DashboardTheme.numericMedium.copyWith(
                              fontSize: 12.5,
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 42,
                            child: Text(
                              '${slice.percentage.toStringAsFixed(0)}%',
                              textAlign: TextAlign.right,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: DashboardTheme.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}

class _DoughnutPainter extends CustomPainter {
  final List<ExpenseCategorySlice> slices;
  final int? selectedIndex;

  _DoughnutPainter({required this.slices, this.selectedIndex});

  @override
  void paint(Canvas canvas, Size size) {
    if (slices.isEmpty) return;
    final total = slices.fold<double>(0.0, (sum, s) => sum + s.amount);
    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = math.min(size.width, size.height) / 2 - 14;
    double startAngle = -math.pi / 2;

    for (int i = 0; i < slices.length; i++) {
      final slice = slices[i];
      final sweep = (slice.amount / total) * (2 * math.pi);
      final isSelected = selectedIndex == i;
      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 25.0 : 20.0
        ..strokeCap = StrokeCap.butt;

      final gap = slices.length > 1 ? 0.032 : 0.0;
      final adjustedSweep = math.max(0.02, sweep - gap);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: baseRadius),
        startAngle,
        adjustedSweep,
        false,
        paint,
      );
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DoughnutPainter oldDelegate) {
    return oldDelegate.slices != slices ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}

// -----------------------------------------------------------------------------
// CHART 3: Monthly Cash Flow Trend (Zero-Centred Split-Gradient Wave Line Chart)
// -----------------------------------------------------------------------------

class _CashFlowDivergingChartCard extends StatefulWidget {
  final List<MonthlyCashFlowBucket> series;
  final String periodRangeLabel;
  final int activeMonthsCount;
  final bool isCompact;
  final bool isLoading;
  final String? errorMessage;

  const _CashFlowDivergingChartCard({
    required this.series,
    required this.periodRangeLabel,
    required this.activeMonthsCount,
    required this.isCompact,
    required this.isLoading,
    this.errorMessage,
  });

  @override
  State<_CashFlowDivergingChartCard> createState() =>
      _CashFlowDivergingChartCardState();
}

class _CashFlowDivergingChartCardState
    extends State<_CashFlowDivergingChartCard> {
  int? _activeIdx;

  @override
  Widget build(BuildContext context) {
    final hasAnyData = widget.series.any((b) => b.income > 0 || b.expense > 0);

    double maxAbsFlow = 0.0;
    for (final b in widget.series) {
      maxAbsFlow = math.max(maxAbsFlow, b.netCashFlow.abs());
    }
    final bound = maxAbsFlow <= 0 ? 1000.0 : _niceCeiling(maxAbsFlow);

    final activeBucket =
        (_activeIdx != null &&
            _activeIdx! >= 0 &&
            _activeIdx! < widget.series.length)
        ? widget.series[_activeIdx!]
        : null;

    return _ChartCardShell(
      title: 'Monthly Cash Flow Trend',
      subtitle: widget.activeMonthsCount <= 1
          ? 'Zero-centred monthly net flow (${widget.periodRangeLabel}) · Sparse history (${widget.activeMonthsCount} active month)'
          : 'Zero-centred net monthly flow (Inflow minus Outflow · ${widget.periodRangeLabel})',
      icon: LucideIcons.activity,
      iconColor: DashboardTheme.teal,
      iconBgColor: const Color(0xFFF0FDFA),
      isCompact: widget.isCompact,
      isLoading: widget.isLoading,
      errorMessage: widget.errorMessage,
      trailing: const Wrap(
        spacing: 12,
        children: [
          _LegendDot(
            color: DashboardTheme.primaryEmerald,
            label: 'Positive',
            isLine: true,
          ),
          _LegendDot(
            color: DashboardTheme.coral,
            label: 'Negative',
            isLine: true,
          ),
        ],
      ),
      child: !hasAnyData
          ? const _ChartStatusPlaceholder(
              icon: LucideIcons.activity,
              iconColor: DashboardTheme.teal,
              bgColor: Color(0xFFF0FDFA),
              title: 'No monthly cash-flow history yet',
              message:
                  'Add confirmed income or expense transactions to view monthly net cash flow.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (activeBucket != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: DashboardTheme.deepNavy,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Wrap(
                      spacing: 14,
                      runSpacing: 4,
                      children: [
                        Text(
                          activeBucket.label,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Net Flow: ${formatInrCurrency(activeBucket.netCashFlow, showPositiveSign: true)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: activeBucket.netCashFlow >= 0
                                ? DashboardTheme.brightGreen
                                : const Color(0xFFFCA5A5),
                          ),
                        ),
                        Text(
                          'In: ${formatInrCurrency(activeBucket.income)} · Out: ${formatInrCurrency(activeBucket.expense)}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                      ],
                    ),
                  ),
                SizedBox(
                  height: 192,
                  child: Row(
                    children: [
                      SizedBox(
                        width: 52,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children:
                                [
                                      '+${formatCompactInr(bound)}',
                                      '₹0',
                                      formatCompactInr(-bound),
                                    ]
                                    .map(
                                      (t) => Text(
                                        t,
                                        style: DashboardTheme.axisLabel
                                            .copyWith(
                                              fontSize: 10.5,
                                              color: DashboardTheme.textMuted,
                                            ),
                                      ),
                                    )
                                    .toList(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return MouseRegion(
                              onHover: (event) => _updateIdx(
                                event.localPosition.dx,
                                constraints.maxWidth,
                              ),
                              onExit: (_) => setState(() => _activeIdx = null),
                              child: GestureDetector(
                                onTapDown: (d) => _updateIdx(
                                  d.localPosition.dx,
                                  constraints.maxWidth,
                                ),
                                child: CustomPaint(
                                  size: Size(constraints.maxWidth, 192),
                                  painter: _CashFlowSplinePainter(
                                    series: widget.series,
                                    symmetricBound: bound,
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
                  padding: const EdgeInsets.only(left: 62),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: widget.series.asMap().entries.map((entry) {
                      final dense =
                          widget.isCompact || widget.series.length > 6;
                      final showLabel =
                          !dense ||
                          entry.key % 2 == 0 ||
                          entry.key == widget.series.length - 1;
                      return Flexible(
                        child: Text(
                          showLabel ? entry.value.label : '',
                          maxLines: 1,
                          overflow: TextOverflow.clip,
                          textAlign: TextAlign.center,
                          style: DashboardTheme.axisLabel.copyWith(
                            fontSize: 10.5,
                            color: _activeIdx == entry.key
                                ? DashboardTheme.deepNavy
                                : DashboardTheme.textSecondary,
                            fontWeight: _activeIdx == entry.key
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
    );
  }

  void _updateIdx(double dx, double width) {
    if (widget.series.isEmpty || width <= 0) return;
    final idx = ((dx / width) * widget.series.length).floor().clamp(
      0,
      widget.series.length - 1,
    );
    if (_activeIdx != idx) {
      setState(() => _activeIdx = idx);
    }
  }
}

class _CashFlowSplinePainter extends CustomPainter {
  final List<MonthlyCashFlowBucket> series;
  final double symmetricBound;
  final int? activeIndex;

  _CashFlowSplinePainter({
    required this.series,
    required this.symmetricBound,
    this.activeIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (series.isEmpty || symmetricBound <= 0) return;

    const topPad = 10.0;
    const bottomPad = 10.0;
    final bottomY = size.height - bottomPad;
    final halfPlot = math.max(1.0, (bottomY - topPad) / 2.0);
    final zeroY = topPad + halfPlot;

    // Subtle zone washes above (surplus) and below (deficit) the ₹0 horizon
    canvas.drawRect(
      Rect.fromLTRB(0, topPad, size.width, zeroY),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            DashboardTheme.mint.withValues(alpha: 0.25),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTRB(0, topPad, size.width, zeroY)),
    );
    canvas.drawRect(
      Rect.fromLTRB(0, zeroY, size.width, bottomY),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            DashboardTheme.coral.withValues(alpha: 0.06),
          ],
        ).createShader(Rect.fromLTRB(0, zeroY, size.width, bottomY)),
    );

    // Dashed +bound / -bound rails + crisp ₹0 center axis
    final railPaint = Paint()
      ..color = DashboardTheme.border.withValues(alpha: 0.75)
      ..strokeWidth = 1;
    _drawDashedLine(
      canvas,
      Offset(0, topPad),
      Offset(size.width, topPad),
      railPaint,
      dash: 4,
      gap: 5,
    );
    _drawDashedLine(
      canvas,
      Offset(0, bottomY),
      Offset(size.width, bottomY),
      railPaint,
      dash: 4,
      gap: 5,
    );
    canvas.drawLine(
      Offset(0, zeroY),
      Offset(size.width, zeroY),
      Paint()
        ..color = DashboardTheme.textSecondary.withValues(alpha: 0.65)
        ..strokeWidth = 1.4,
    );

    final slotWidth = size.width / series.length;
    final points = <Offset>[];
    for (int i = 0; i < series.length; i++) {
      final net = series[i].netCashFlow;
      final x = slotWidth * i + slotWidth / 2;

      _drawDashedLine(
        canvas,
        Offset(x, topPad),
        Offset(x, bottomY),
        Paint()
          ..color = DashboardTheme.border.withValues(alpha: 0.35)
          ..strokeWidth = 1,
        dash: 3,
        gap: 5,
      );

      final normalized = (net / symmetricBound).clamp(-1.0, 1.0);
      final y = zeroY - normalized * halfPlot;
      points.add(Offset(x, y));
    }

    if (activeIndex != null &&
        activeIndex! >= 0 &&
        activeIndex! < series.length) {
      final activeX = slotWidth * activeIndex! + slotWidth / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            slotWidth * activeIndex! + 2,
            topPad - 4,
            slotWidth - 4,
            (bottomY - topPad) + 8,
          ),
          const Radius.circular(10),
        ),
        Paint()..color = DashboardTheme.elevatedSurface.withValues(alpha: 0.8),
      );
      _drawDashedLine(
        canvas,
        Offset(activeX, topPad),
        Offset(activeX, bottomY),
        Paint()
          ..color = DashboardTheme.deepNavy.withValues(alpha: 0.35)
          ..strokeWidth = 1.2,
        dash: 4,
        gap: 3,
      );
    }

    if (points.length > 1) {
      final areaPath = _buildBoundedAreaPath(
        points,
        baselineY: zeroY,
        minY: topPad,
        maxY: bottomY,
      );
      final strokePath = _buildBoundedSplinePath(
        points,
        minY: topPad,
        maxY: bottomY,
      );

      // Positive upper clip zone (Emerald above zeroY)
      canvas.save();
      canvas.clipRect(Rect.fromLTRB(0, 0, size.width, zeroY));
      canvas.drawPath(
        areaPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              DashboardTheme.brightGreen.withValues(alpha: 0.28),
              DashboardTheme.primaryEmerald.withValues(alpha: 0.03),
            ],
          ).createShader(Rect.fromLTRB(0, topPad, size.width, zeroY)),
      );
      canvas.drawPath(
        strokePath,
        Paint()
          ..color = DashboardTheme.primaryEmerald
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.restore();

      // Negative lower clip zone (Coral below zeroY)
      canvas.save();
      canvas.clipRect(Rect.fromLTRB(0, zeroY, size.width, size.height));
      canvas.drawPath(
        areaPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              DashboardTheme.coral.withValues(alpha: 0.03),
              DashboardTheme.danger.withValues(alpha: 0.28),
            ],
          ).createShader(Rect.fromLTRB(0, zeroY, size.width, bottomY)),
      );
      canvas.drawPath(
        strokePath,
        Paint()
          ..color = DashboardTheme.danger
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.restore();
    }

    // Crisp sign-aware vertex markers
    for (int i = 0; i < series.length; i++) {
      final net = series[i].netCashFlow;
      final isZero = net.abs() < 0.01;
      final color = isZero
          ? DashboardTheme.textSecondary
          : (net > 0 ? DashboardTheme.primaryEmerald : DashboardTheme.danger);
      _drawSplineNode(
        canvas,
        points[i],
        accent: color,
        isActive: activeIndex == i,
        isZeroValue: isZero,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CashFlowSplinePainter oldDelegate) {
    return oldDelegate.series != series ||
        oldDelegate.symmetricBound != symmetricBound ||
        oldDelegate.activeIndex != activeIndex;
  }
}

// -----------------------------------------------------------------------------
// CHART 4: Budget vs Actual (Category-Reconciled & Scope-Verified)
// -----------------------------------------------------------------------------

class _BudgetVsActualChartCard extends StatelessWidget {
  final List<BudgetComparisonItem> budgets;
  final String? unavailableReason;
  final bool isCompact;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onManageBudgets;

  const _BudgetVsActualChartCard({
    required this.budgets,
    required this.unavailableReason,
    required this.isCompact,
    required this.isLoading,
    required this.onManageBudgets,
    this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    return _ChartCardShell(
      title: 'Budget vs Actual',
      subtitle: 'Reconciled personal category limits vs confirmed period spend',
      icon: LucideIcons.target,
      iconColor: DashboardTheme.amber,
      iconBgColor: const Color(0xFFFFFBEB),
      isCompact: isCompact,
      isLoading: isLoading,
      errorMessage: errorMessage,
      trailing: budgets.isEmpty
          ? null
          : const Wrap(
              spacing: 10,
              children: [
                _LegendDot(
                  color: DashboardTheme.primaryEmerald,
                  label: 'On Track',
                ),
                _LegendDot(color: DashboardTheme.amber, label: 'Approaching'),
                _LegendDot(color: DashboardTheme.danger, label: 'Over'),
              ],
            ),
      child: budgets.isEmpty
          ? _ChartStatusPlaceholder(
              icon: LucideIcons.target,
              iconColor: DashboardTheme.amber,
              bgColor: const Color(0xFFFFFBEB),
              title: 'No matching personal budgets available',
              message:
                  unavailableReason ??
                  'Configure category budgets matching your personal expense categories to track actual utilization.',
              action: OutlinedButton.icon(
                onPressed: onManageBudgets,
                icon: const Icon(LucideIcons.slidersHorizontal, size: 14),
                label: const Text('Open Expenses & Budgets'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: DashboardTheme.deepNavy,
                  side: const BorderSide(color: DashboardTheme.border),
                ),
              ),
            )
          : Column(
              children: budgets.map((b) {
                final Color barColor;
                final String badgeLabel;
                switch (b.status) {
                  case BudgetHealthStatus.onTrack:
                    barColor = DashboardTheme.primaryEmerald;
                    badgeLabel = 'On Track';
                  case BudgetHealthStatus.approaching:
                    barColor = DashboardTheme.amber;
                    badgeLabel = 'Approaching';
                  case BudgetHealthStatus.overBudget:
                    barColor = DashboardTheme.danger;
                    badgeLabel = 'Over Budget';
                }
                final clampedProgress = b.usageRatio.clamp(0.0, 1.0);
                final isOver = b.remaining < 0;

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: DashboardTheme.elevatedSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: DashboardTheme.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            Text(
                              b.categoryName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: DashboardTheme.textPrimary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2.5,
                              ),
                              decoration: BoxDecoration(
                                color: barColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '$badgeLabel (${b.percentConsumed.toStringAsFixed(0)}%)',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: barColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: clampedProgress,
                          minHeight: 8,
                          backgroundColor: const Color(0xFFE2E8F0),
                          valueColor: AlwaysStoppedAnimation<Color>(barColor),
                        ),
                      ),
                      const SizedBox(height: 7),
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Text(
                              'Spent: ${formatInrCurrency(b.actualSpent)} / ${formatInrCurrency(b.limit)}',
                              style: DashboardTheme.axisLabel.copyWith(
                                fontSize: 11.5,
                              ),
                            ),
                            Text(
                              isOver
                                  ? 'Over by ${formatInrCurrency(b.remaining.abs())}'
                                  : 'Left: ${formatInrCurrency(b.remaining)}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: isOver
                                    ? DashboardTheme.danger
                                    : DashboardTheme.primaryEmerald,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }
}

// -----------------------------------------------------------------------------
// CHART 5: Daily Spending Heatmap (Current-Month Local Calendar Activity)
// -----------------------------------------------------------------------------

class _DailySpendingHeatmapCard extends StatefulWidget {
  final Map<DateTime, DailySpendEntry> dailyMap;
  final List<DateTime> windowMonths;
  final DateTime defaultMonth;
  final double maxDailySpendInWindow;
  final bool hasAnyExpenseHistory;
  final bool isCompact;
  final bool isLoading;
  final String? errorMessage;

  const _DailySpendingHeatmapCard({
    required this.dailyMap,
    required this.windowMonths,
    required this.defaultMonth,
    required this.maxDailySpendInWindow,
    required this.hasAnyExpenseHistory,
    required this.isCompact,
    required this.isLoading,
    this.errorMessage,
  });

  @override
  State<_DailySpendingHeatmapCard> createState() =>
      _DailySpendingHeatmapCardState();
}

class _DailySpendingHeatmapCardState extends State<_DailySpendingHeatmapCard> {
  late int _offsetFromEnd;
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _offsetFromEnd = 0; // Starts at current local month (Dec 2026)
  }

  @override
  void didUpdateWidget(covariant _DailySpendingHeatmapCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.windowMonths.length != widget.windowMonths.length) {
      _offsetFromEnd = 0;
      _selectedDay = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final months = widget.windowMonths;
    final activeIndex = months.isNotEmpty
        ? (months.length - 1 - _offsetFromEnd).clamp(0, months.length - 1)
        : 0;
    final activeMonth = months.isNotEmpty
        ? months[activeIndex]
        : widget.defaultMonth;

    final daysInMonth = DateUtils.getDaysInMonth(
      activeMonth.year,
      activeMonth.month,
    );
    final firstWeekdayOffset = activeMonth.weekday - 1; // Mon=0..Sun=6

    double monthPeak = 0.0;
    double monthTotal = 0.0;
    int activeDaysCount = 0;
    for (int d = 1; d <= daysInMonth; d++) {
      final key = DateTime(activeMonth.year, activeMonth.month, d);
      final amt = widget.dailyMap[key]?.amount ?? 0.0;
      if (amt > 0) {
        monthTotal += amt;
        activeDaysCount++;
        if (amt > monthPeak) monthPeak = amt;
      }
    }

    final intensityRef = math.max(monthPeak, widget.maxDailySpendInWindow);
    final selectedEntry = _selectedDay != null
        ? widget.dailyMap[_selectedDay!]
        : null;

    return _ChartCardShell(
      title: 'Daily Spending Heatmap',
      subtitle: widget.hasAnyExpenseHistory
          ? '${formatMonthYearFull(activeMonth)} · $activeDaysCount active day(s) · ${formatInrCurrency(monthTotal)} recorded'
          : 'Daily calendar intensity across local transaction dates',
      icon: LucideIcons.calendarDays,
      iconColor: DashboardTheme.primaryEmerald,
      iconBgColor: DashboardTheme.mint,
      isCompact: widget.isCompact,
      isLoading: widget.isLoading,
      errorMessage: widget.errorMessage,
      trailing: months.isEmpty
          ? null
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: DashboardTheme.elevatedSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: DashboardTheme.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 26,
                      minHeight: 26,
                    ),
                    icon: const Icon(LucideIcons.chevronLeft, size: 15),
                    onPressed: activeIndex > 0
                        ? () => setState(() {
                            _offsetFromEnd++;
                            _selectedDay = null;
                          })
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      formatMonthYearShort(activeMonth),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: DashboardTheme.deepNavy,
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 26,
                      minHeight: 26,
                    ),
                    icon: const Icon(LucideIcons.chevronRight, size: 15),
                    onPressed: activeIndex < months.length - 1
                        ? () => setState(() {
                            _offsetFromEnd--;
                            _selectedDay = null;
                          })
                        : null,
                  ),
                ],
              ),
            ),
      child: !widget.hasAnyExpenseHistory
          ? const _ChartStatusPlaceholder(
              icon: LucideIcons.calendarDays,
              iconColor: DashboardTheme.primaryEmerald,
              bgColor: DashboardTheme.mint,
              title: 'Transaction date history unavailable',
              message:
                  'Record dated expense transactions to populate the local spending calendar.',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children:
                      const [
                        'Mon',
                        'Tue',
                        'Wed',
                        'Thu',
                        'Fri',
                        'Sat',
                        'Sun',
                      ].asMap().entries.map((entry) {
                        final isWeekend = entry.key >= 5;
                        return Expanded(
                          child: Center(
                            child: Text(
                              entry.value,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: isWeekend
                                    ? DashboardTheme.primaryEmerald
                                    : DashboardTheme.textMuted,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                ),
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: firstWeekdayOffset + daysInMonth,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                    childAspectRatio: 1.25,
                  ),
                  itemBuilder: (context, index) {
                    if (index < firstWeekdayOffset) {
                      return const SizedBox.shrink();
                    }
                    final day = index - firstWeekdayOffset + 1;
                    final dateKey = DateTime(
                      activeMonth.year,
                      activeMonth.month,
                      day,
                    );
                    final isWeekend = dateKey.weekday >= 6;
                    final entry = widget.dailyMap[dateKey];
                    final amount = entry?.amount ?? 0.0;
                    final isSelected = _selectedDay == dateKey;
                    final ratio = intensityRef > 0
                        ? (amount / intensityRef)
                        : 0.0;

                    // 5 distinct emerald intensity levels (None, Low, Moderate, High, Very High)
                    final Color cellColor;
                    final Color numColor;
                    if (amount <= 0) {
                      cellColor = isWeekend
                          ? const Color(0xFFEEF2F6)
                          : const Color(0xFFF8FAFC);
                      numColor = DashboardTheme.textSecondary;
                    } else if (ratio <= 0.25) {
                      cellColor = const Color(0xFFD1FAE5);
                      numColor = DashboardTheme.deepForest;
                    } else if (ratio <= 0.50) {
                      cellColor = const Color(0xFF6EE7B7);
                      numColor = DashboardTheme.deepNavy;
                    } else if (ratio <= 0.75) {
                      cellColor = DashboardTheme.brightGreen;
                      numColor = Colors.white;
                    } else {
                      cellColor = DashboardTheme.deepForest;
                      numColor = Colors.white;
                    }

                    return Tooltip(
                      message: amount > 0
                          ? '${formatDayMonthYear(dateKey)}: ${formatInrCurrency(amount)} (${entry!.transactionCount} tx)'
                          : '${formatDayMonthYear(dateKey)}: ₹0 confirmed activity',
                      child: InkWell(
                        onTap: () => setState(() => _selectedDay = dateKey),
                        borderRadius: BorderRadius.circular(8),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          decoration: BoxDecoration(
                            color: cellColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected
                                  ? DashboardTheme.deepNavy
                                  : DashboardTheme.border.withValues(
                                      alpha: 0.7,
                                    ),
                              width: isSelected ? 1.7 : 0.9,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              day.toString().padLeft(2, '0'),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: amount > 0
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: numColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Text(
                        _selectedDay != null
                            ? '${formatDayMonthYear(_selectedDay!)}: ${selectedEntry != null ? '${formatInrCurrency(selectedEntry.amount)} (${selectedEntry.transactionCount} entries)' : '₹0 confirmed spend (no activity)'}'
                            : 'Tap a date cell · Use < > to inspect other months',
                        style: DashboardTheme.metadata.copyWith(
                          color: DashboardTheme.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('None', style: DashboardTheme.metadata),
                          const SizedBox(width: 4),
                          ...[
                            const Color(0xFFF8FAFC),
                            const Color(0xFFD1FAE5),
                            const Color(0xFF6EE7B7),
                            DashboardTheme.brightGreen,
                            DashboardTheme.deepForest,
                          ].map(
                            (c) => Container(
                              width: 11,
                              height: 11,
                              margin: const EdgeInsets.only(left: 3),
                              decoration: BoxDecoration(
                                color: c,
                                borderRadius: BorderRadius.circular(3),
                                border: Border.all(
                                  color: DashboardTheme.border,
                                  width: 0.6,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text('Peak', style: DashboardTheme.metadata),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

// -----------------------------------------------------------------------------
// CHART 6: Savings Progress
// -----------------------------------------------------------------------------

class _SavingsProgressCard extends StatelessWidget {
  final bool hasGoalSource;
  final bool isCompact;
  final bool isLoading;
  final VoidCallback onOpenGoalBuckets;
  final VoidCallback onOpenSegregation;

  const _SavingsProgressCard({
    required this.hasGoalSource,
    required this.isCompact,
    required this.isLoading,
    required this.onOpenGoalBuckets,
    required this.onOpenSegregation,
  });

  @override
  Widget build(BuildContext context) {
    return _ChartCardShell(
      title: 'Savings Progress',
      subtitle: 'Goal Buckets & Purpose Wallets completion status',
      icon: LucideIcons.trophy,
      iconColor: DashboardTheme.violet,
      iconBgColor: const Color(0xFFF5F3FF),
      isCompact: isCompact,
      isLoading: isLoading,
      child: _ChartStatusPlaceholder(
        icon: LucideIcons.trophy,
        iconColor: DashboardTheme.violet,
        bgColor: const Color(0xFFF5F3FF),
        title: 'Create a savings goal to track progress.',
        message:
            'Goal Buckets and Fund Segregation currently manage savings targets inside independent page state without a shared dashboard feed.',
        action: Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: onOpenGoalBuckets,
              icon: const Icon(LucideIcons.target, size: 14),
              label: const Text('Open Goal Buckets'),
              style: OutlinedButton.styleFrom(
                foregroundColor: DashboardTheme.deepNavy,
                side: const BorderSide(color: DashboardTheme.border),
              ),
            ),
            OutlinedButton.icon(
              onPressed: onOpenSegregation,
              icon: const Icon(LucideIcons.layers, size: 14),
              label: const Text('Purpose Wallets'),
              style: OutlinedButton.styleFrom(
                foregroundColor: DashboardTheme.deepNavy,
                side: const BorderSide(color: DashboardTheme.border),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// CHART 7: Account Balance Distribution
// -----------------------------------------------------------------------------

class _AccountDistributionCard extends StatelessWidget {
  final bool hasAccountBalances;
  final bool isCompact;
  final bool isLoading;
  final VoidCallback onOpenWallet;

  const _AccountDistributionCard({
    required this.hasAccountBalances,
    required this.isCompact,
    required this.isLoading,
    required this.onOpenWallet,
  });

  @override
  Widget build(BuildContext context) {
    return _ChartCardShell(
      title: 'Account Balance Distribution',
      subtitle: 'Share of liquid reserves across connected financial accounts',
      icon: LucideIcons.landmark,
      iconColor: DashboardTheme.blue,
      iconBgColor: const Color(0xFFEFF6FF),
      isCompact: isCompact,
      isLoading: isLoading,
      child: _ChartStatusPlaceholder(
        icon: LucideIcons.landmark,
        iconColor: DashboardTheme.blue,
        bgColor: const Color(0xFFEFF6FF),
        title: 'Account balance data is unavailable',
        message:
            'Connected account records expose user identity profiles only and do not return bank or wallet balances.',
        action: OutlinedButton.icon(
          onPressed: onOpenWallet,
          icon: const Icon(LucideIcons.wallet, size: 14),
          label: const Text('Open Wallet & Treasury'),
          style: OutlinedButton.styleFrom(
            foregroundColor: DashboardTheme.deepNavy,
            side: const BorderSide(color: DashboardTheme.border),
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// CHART 8: Recurring Commitments (Date-Aware Relative to Current Date)
// -----------------------------------------------------------------------------

class _RecurringExpensesCard extends StatelessWidget {
  final RecurringExpenseSummary summary;
  final DateTime referenceDate;
  final bool isCompact;
  final bool isLoading;
  final VoidCallback onManageSubscriptions;

  const _RecurringExpensesCard({
    required this.summary,
    required this.referenceDate,
    required this.isCompact,
    required this.isLoading,
    required this.onManageSubscriptions,
  });

  @override
  Widget build(BuildContext context) {
    return _ChartCardShell(
      title: 'Recurring Commitments',
      subtitle:
          'Active recurring schedule calculated relative to ${formatDayMonthYear(referenceDate)}',
      icon: LucideIcons.repeat,
      iconColor: DashboardTheme.teal,
      iconBgColor: const Color(0xFFF0FDFA),
      isCompact: isCompact,
      isLoading: isLoading,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: DashboardTheme.deepNavy,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '${formatInrCurrency(summary.totalMonthlyCommitted)}/mo',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: DashboardTheme.brightGreen,
          ),
        ),
      ),
      child: summary.isEmpty
          ? _ChartStatusPlaceholder(
              icon: LucideIcons.repeat,
              iconColor: DashboardTheme.teal,
              bgColor: const Color(0xFFF0FDFA),
              title: 'No recurring commitments found',
              message:
                  'Add active subscriptions in Expenses to project monthly recurring obligations.',
              action: OutlinedButton(
                onPressed: onManageSubscriptions,
                child: const Text('Manage Subscriptions'),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 11,
                    child: Row(
                      children: summary.categoryBreakdowns.map((cat) {
                        final flex = math.max(1, cat.percentage.round());
                        return Expanded(
                          flex: flex,
                          child: Container(
                            color: cat.color,
                            margin: const EdgeInsets.only(right: 1.5),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: summary.categoryBreakdowns.map((cat) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: cat.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            '${cat.category}: ${formatInrCurrency(cat.monthlyCost)} (${cat.percentage.toStringAsFixed(0)}%)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: DashboardTheme.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                ...summary.items.map((item) {
                  final Color stateColor;
                  final Color stateBg;
                  switch (item.dueState) {
                    case RecurringDueState.overdue:
                      stateColor = DashboardTheme.danger;
                      stateBg = const Color(0xFFFEF2F2);
                    case RecurringDueState.dueToday:
                      stateColor = DashboardTheme.amber;
                      stateBg = const Color(0xFFFFFBEB);
                    case RecurringDueState.upcoming:
                      stateColor = DashboardTheme.primaryEmerald;
                      stateBg = DashboardTheme.mint;
                    case RecurringDueState.recordedDateOnly:
                      stateColor = DashboardTheme.textSecondary;
                      stateBg = DashboardTheme.elevatedSurface;
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: DashboardTheme.elevatedSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: DashboardTheme.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: DashboardTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  Text(
                                    '${item.category} · ${item.frequency}',
                                    style: DashboardTheme.metadata,
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: stateBg,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      item.scheduleDisplayText,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: stateColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${formatInrCurrency(item.monthlyEquivalent)}/mo',
                              style: DashboardTheme.numericMedium.copyWith(
                                fontSize: 13.5,
                                color: DashboardTheme.deepNavy,
                              ),
                            ),
                            if (item.monthlyEquivalent != item.billedAmount)
                              Text(
                                '${formatInrCurrency(item.billedAmount)} billed',
                                style: DashboardTheme.metadata.copyWith(
                                  fontSize: 10,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
    );
  }
}

double _niceCeiling(double val) {
  if (val <= 0) return 1000.0;
  final magnitude = math
      .pow(10, (math.log(val) / math.ln10).floor())
      .toDouble();
  final residual = val / magnitude;
  if (residual <= 1.2) return 1.2 * magnitude;
  if (residual <= 2.0) return 2.0 * magnitude;
  if (residual <= 5.0) return 5.0 * magnitude;
  return 10.0 * magnitude;
}
