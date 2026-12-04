import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../widgets/app_ui_kit.dart';
import '../theme/dashboard_theme.dart';

/// Shared spending-boundary cap (INR) preserved across Dashboard **Cash Flow Insights**.
final cashFlowSpendingBoundaryProvider = StateProvider<int>((ref) => 2500);

/// Migrated **Cash Flow Heatmap & Peak Days** feature rendered inside the
/// main Dashboard's **Cash Flow Insights** tab.
///
/// Preserves the exact existing data series, summary calculations, heatmap
/// intensity progression, weekday outflow breakdown, and spending boundary dialog.
class CashFlowInsightsView extends ConsumerStatefulWidget {
  final List<int>? dailySpendingOverride;
  final List<Map<String, dynamic>>? weekdayAveragesOverride;

  const CashFlowInsightsView({
    super.key,
    this.dailySpendingOverride,
    this.weekdayAveragesOverride,
  });

  @override
  ConsumerState<CashFlowInsightsView> createState() =>
      _CashFlowInsightsViewState();
}

class _CashFlowInsightsViewState extends ConsumerState<CashFlowInsightsView> {
  int? _selectedDayIndex;
  int? _selectedWeekdayIndex;

  // Preserved 35-day (5 weeks x 7 days) spending series from CashFlowHeatmapPage
  static const List<int> _defaultDailySpending = [
    250,
    400,
    150,
    600,
    2200,
    4500,
    3800,
    180,
    320,
    110,
    480,
    1800,
    3900,
    4100,
    0,
    280,
    410,
    520,
    2600,
    5100,
    3600,
    300,
    150,
    220,
    710,
    1900,
    4200,
    4900,
    210,
    390,
    180,
    640,
    2100,
    0,
    0,
  ];

  static const List<Map<String, dynamic>> _defaultWeekdayAverages = [
    {'day': 'Mon', 'avg': 230},
    {'day': 'Tue', 'avg': 340},
    {'day': 'Wed', 'avg': 210},
    {'day': 'Thu', 'avg': 580},
    {'day': 'Fri', 'avg': 2150},
    {'day': 'Sat', 'avg': 4420},
    {'day': 'Sun', 'avg': 3850},
  ];

  static const List<String> _weekdays = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  List<int> get _dailySpending =>
      widget.dailySpendingOverride ?? _defaultDailySpending;

  List<Map<String, dynamic>> get _weekdayAverages =>
      widget.weekdayAveragesOverride ?? _defaultWeekdayAverages;

  void _openCapDialog(int currentCap) {
    showDialog<void>(
      context: context,
      builder: (context) => SetSpendingCapDialog(
        currentCap: currentCap,
        onCapUpdated: (newCap) {
          ref.read(cashFlowSpendingBoundaryProvider.notifier).state = newCap;
          AppSnackbar.show(
            context,
            'Weekend/Peak Day Spending Cap updated to ₹$newCap!',
            type: SnackType.success,
          );
        },
      ),
    );
  }

  Color _getHeatmapColor(int amount) {
    if (amount == 0) return Colors.grey.shade100;
    if (amount <= 500) return AppColors.primaryGreen.withValues(alpha: 0.25);
    if (amount <= 1500) return AppColors.primaryGreen.withValues(alpha: 0.65);
    if (amount <= 3000) return Colors.amber.shade600;
    return Colors.red.shade600;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 950;
    final peakDayCap = ref.watch(cashFlowSpendingBoundaryProvider);
    final dailySpending = _dailySpending;
    final totalOutflow = dailySpending.fold<int>(0, (sum, val) => sum + val);

    if (dailySpending.isEmpty || totalOutflow == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSectionHeader(context, isMobile, peakDayCap),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 42),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: DashboardTheme.border),
            ),
            child: const Column(
              children: [
                Icon(
                  LucideIcons.activity,
                  size: 32,
                  color: AppColors.secondaryText,
                ),
                SizedBox(height: 12),
                Text(
                  'No spending data available',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkText,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Once spending transactions are recorded, your daily spending patterns will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, isMobile, peakDayCap),
        const SizedBox(height: 22),
        _buildStatCards(isMobile, totalOutflow),
        const SizedBox(height: 22),
        _buildHeatmapCard(isMobile, dailySpending, totalOutflow, peakDayCap),
        const SizedBox(height: 22),
        _buildWeekdayAnalysisCard(isMobile, peakDayCap),
      ],
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    bool isMobile,
    int peakDayCap,
  ) {
    final titleCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cash Flow Insights',
          style: TextStyle(
            fontSize: isMobile ? 18 : 22,
            fontWeight: FontWeight.bold,
            color: AppColors.darkText,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Understand your spending patterns, identify peak spending days and manage your daily spending boundaries.',
          style: TextStyle(
            fontSize: 13,
            color: AppColors.secondaryText,
            height: 1.4,
          ),
        ),
      ],
    );

    final actionBtn = ElevatedButton.icon(
      onPressed: () => _openCapDialog(peakDayCap),
      icon: const Icon(LucideIcons.sliders, size: 16),
      label: const Text(
        'Set Spending Boundary',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        elevation: 0,
      ),
    );

    return Container(
      padding: EdgeInsets.all(isMobile ? 14 : 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardTheme.border),
      ),
      child: isMobile
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.hoverBackground,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        LucideIcons.activity,
                        color: AppColors.primaryGreen,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: titleCol),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(width: double.infinity, child: actionBtn),
              ],
            )
          : Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.hoverBackground,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    LucideIcons.activity,
                    color: AppColors.primaryGreen,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: titleCol),
                const SizedBox(width: 20),
                actionBtn,
              ],
            ),
    );
  }

  Widget _buildStatCards(bool isMobile, int totalOutflow) {
    final cardsData = [
      {
        'label': 'PEAK SPENDING DAY',
        'value': 'Saturday (₹ 4.4k)',
        'caption': 'Your highest spending day',
        'icon': LucideIcons.trendingUp,
        'color': Colors.red,
      },
      {
        'label': 'LOWEST SPENDING DAY',
        'value': 'Wednesday (₹ 220)',
        'caption': 'Your lowest spending day',
        'icon': LucideIcons.trendingDown,
        'color': AppColors.primaryGreen,
      },
      {
        'label': 'WEEKEND VS WEEKDAY',
        'value': '+185% Higher',
        'caption': 'Weekend spending compared with weekdays',
        'icon': LucideIcons.barChart2,
        'color': Colors.amber,
      },
      {
        'label': 'MONTHLY TOTAL OUTFLOW',
        'value': '₹ $totalOutflow',
        'caption': 'Total spending for the selected period',
        'icon': LucideIcons.wallet,
        'color': AppColors.blue,
      },
    ];

    final cardWidgets = cardsData.map((c) {
      final iconColor = c['color'] as Color;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.01),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    c['label'] as String,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    c['icon'] as IconData,
                    color: iconColor,
                    size: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            FittedBox(
              alignment: Alignment.centerLeft,
              fit: BoxFit.scaleDown,
              child: Text(
                c['value'] as String,
                style: const TextStyle(
                  color: AppColors.darkText,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              c['caption'] as String,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.secondaryText,
              ),
            ),
          ],
        ),
      );
    }).toList();

    if (isMobile) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: cardWidgets[0]),
              const SizedBox(width: 12),
              Expanded(child: cardWidgets[1]),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: cardWidgets[2]),
              const SizedBox(width: 12),
              Expanded(child: cardWidgets[3]),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        for (int i = 0; i < cardWidgets.length; i++) ...[
          Expanded(child: cardWidgets[i]),
          if (i < cardWidgets.length - 1) const SizedBox(width: 12),
        ],
      ],
    );
  }

  Widget _buildHeatmapCard(
    bool isMobile,
    List<int> dailySpending,
    int totalOutflow,
    int peakDayCap,
  ) {
    final avgPerDay = dailySpending.isEmpty
        ? 0
        : (totalOutflow / dailySpending.length).round();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Spending Intensity Heatmap',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildHeatmapLegend(),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Spending Intensity Heatmap',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                    ),
                    _buildHeatmapLegend(),
                  ],
                ),
          const SizedBox(height: 20),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _weekdays
                      .map(
                        (w) => SizedBox(
                          height: 28,
                          child: Center(
                            child: Text(
                              w,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(width: 12),
                Row(
                  children: List.generate(5, (weekIdx) {
                    return Column(
                      children: List.generate(7, (dayIdx) {
                        final cellIndex = (weekIdx * 7) + dayIdx;
                        final amount = cellIndex < dailySpending.length
                            ? dailySpending[cellIndex]
                            : 0;
                        final isSelected = _selectedDayIndex == cellIndex;

                        return Tooltip(
                          message:
                              '${_weekdays[dayIdx]} • Day ${cellIndex + 1}: ₹$amount',
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedDayIndex = cellIndex;
                              });
                            },
                            child: Container(
                              width: isMobile ? 28 : 34,
                              height: 24,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _getHeatmapColor(amount),
                                borderRadius: BorderRadius.circular(4),
                                border: isSelected
                                    ? Border.all(
                                        color: AppColors.darkText,
                                        width: 2,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  }),
                ),
              ],
            ),
          ),
          if (_selectedDayIndex != null &&
              _selectedDayIndex! < dailySpending.length) ...[
            const SizedBox(height: 16),
            Builder(
              builder: (context) {
                final idx = _selectedDayIndex!;
                final amt = dailySpending[idx];
                final weekdayName = _weekdays[idx % 7];
                final weekNum = (idx ~/ 7) + 1;
                final diffVsAvg = amt - avgPerDay;
                final cmpLabel = diffVsAvg >= 0
                    ? '+₹$diffVsAvg above period avg'
                    : '₹${diffVsAvg.abs()} below period avg';
                final capStatus = amt > peakDayCap
                    ? 'Exceeds ₹$peakDayCap boundary'
                    : 'Within ₹$peakDayCap boundary';

                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.hoverBackground,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.info,
                        size: 16,
                        color: AppColors.primaryGreen,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Day ${idx + 1} ($weekdayName, Week $weekNum) Spending: ₹$amt • $cmpLabel • $capStatus',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkText,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeatmapLegend() {
    return Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text(
          'Low',
          style: TextStyle(fontSize: 10, color: AppColors.secondaryText),
        ),
        Container(width: 10, height: 10, color: Colors.grey.shade100),
        Container(
          width: 10,
          height: 10,
          color: AppColors.primaryGreen.withValues(alpha: 0.25),
        ),
        Container(
          width: 10,
          height: 10,
          color: AppColors.primaryGreen.withValues(alpha: 0.65),
        ),
        Container(width: 10, height: 10, color: Colors.amber.shade600),
        Container(width: 10, height: 10, color: Colors.red.shade600),
        const Text(
          'Peak',
          style: TextStyle(fontSize: 10, color: AppColors.secondaryText),
        ),
      ],
    );
  }

  Widget _buildWeekdayAnalysisCard(bool isMobile, int peakDayCap) {
    final weekdayAverages = _weekdayAverages;
    const maxAvg = 4500.0;
    final avgAll = weekdayAverages.isEmpty
        ? 0
        : (weekdayAverages.fold<int>(0, (s, item) => s + (item['avg'] as int)) /
                  weekdayAverages.length)
              .round();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          isMobile
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Weekday Outflow Breakdown',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _CapBoundaryPill(cap: peakDayCap),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Weekday Outflow Breakdown',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                    ),
                    _CapBoundaryPill(cap: peakDayCap),
                  ],
                ),
          const SizedBox(height: 24),
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(weekdayAverages.length, (i) {
                final item = weekdayAverages[i];
                final avgVal = item['avg'] as int;
                final heightRatio = (avgVal / maxAvg).clamp(0.05, 1.0);
                final isExceedingCap = avgVal > peakDayCap;
                final isSelected = _selectedWeekdayIndex == i;

                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(
                      () => _selectedWeekdayIndex = isSelected ? null : i,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '₹$avgVal',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: isExceedingCap
                                ? Colors.red.shade700
                                : AppColors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 90 * heightRatio,
                          width: isMobile ? 16 : 28,
                          decoration: BoxDecoration(
                            color: isExceedingCap
                                ? Colors.red.shade500
                                : AppColors.primaryGreen,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(6),
                            ),
                            border: isSelected
                                ? Border.all(
                                    color: AppColors.darkText,
                                    width: 2,
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item['day'] as String,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkText,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          if (_selectedWeekdayIndex != null &&
              _selectedWeekdayIndex! < weekdayAverages.length) ...[
            const SizedBox(height: 14),
            Builder(
              builder: (context) {
                final item = weekdayAverages[_selectedWeekdayIndex!];
                final day = item['day'] as String;
                final val = item['avg'] as int;
                final diff = val - avgAll;
                final vsAvg = diff >= 0
                    ? '+₹$diff vs weekday avg'
                    : '₹${diff.abs()} below weekday avg';
                final status = val > peakDayCap
                    ? 'Above ₹$peakDayCap boundary'
                    : 'Within ₹$peakDayCap boundary';
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    '$day Outflow: ₹$val • $vsAvg • $status',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.darkText,
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _CapBoundaryPill extends StatelessWidget {
  final int cap;

  const _CapBoundaryPill({required this.cap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'Cap Boundary: ₹$cap',
        style: TextStyle(
          color: Colors.red.shade700,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Preserved Spending Boundary dialog migrated from `CashFlowHeatmapPage`.
class SetSpendingCapDialog extends StatefulWidget {
  final int currentCap;
  final Function(int) onCapUpdated;

  const SetSpendingCapDialog({
    super.key,
    required this.currentCap,
    required this.onCapUpdated,
  });

  @override
  State<SetSpendingCapDialog> createState() => _SetSpendingCapDialogState();
}

class _SetSpendingCapDialogState extends State<SetSpendingCapDialog> {
  late double _capVal;

  @override
  void initState() {
    super.initState();
    _capVal = widget.currentCap.toDouble().clamp(500.0, 5000.0);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Dialog(
      backgroundColor: Colors.white,
      alignment: Alignment.bottomCenter,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      insetPadding: EdgeInsets.zero,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isMobile ? double.infinity : 500,
          maxHeight: MediaQuery.of(context).size.height * 0.65,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 10, bottom: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      LucideIcons.sliders,
                      color: AppColors.primaryGreen,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Set Peak Day Cap',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkText,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      LucideIcons.x,
                      size: 18,
                      color: AppColors.secondaryText,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.border),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Text(
                      '₹ ${_capVal.round()}',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Set a spending boundary to identify days when your outflow exceeds your preferred limit.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Slider(
                      value: _capVal,
                      min: 500,
                      max: 5000,
                      divisions: 45,
                      activeColor: AppColors.primaryGreen,
                      onChanged: (val) {
                        setState(() {
                          _capVal = val;
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          widget.onCapUpdated(_capVal.round());
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Save Boundary Cap',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
