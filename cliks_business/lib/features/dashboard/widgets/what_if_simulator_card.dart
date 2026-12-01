import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../analytics/dashboard_analytics_aggregator.dart';
import '../theme/dashboard_theme.dart';

/// Premium Midnight-Navy & Emerald Read-Only What-If Financial Simulator.
///
/// Evaluates Cash vs Amortizing EMI scenarios completely locally without
/// creating transactions, mutating accounts, or inventing affordability verdicts
/// when required baseline inputs are unavailable.
class WhatIfSimulatorCard extends StatefulWidget {
  final DashboardAnalyticsSnapshot snapshot;

  const WhatIfSimulatorCard({
    super.key,
    required this.snapshot,
  });

  @override
  State<WhatIfSimulatorCard> createState() => _WhatIfSimulatorCardState();
}

class _WhatIfSimulatorCardState extends State<WhatIfSimulatorCard> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _liquidBalanceController = TextEditingController();
  final TextEditingController _plannedSavingsController =
      TextEditingController();
  final TextEditingController _emergencyReserveController =
      TextEditingController();
  final TextEditingController _interestRateController =
      TextEditingController(text: '12.0');

  SimulationPaymentMethod _method = SimulationPaymentMethod.cash;
  int _emiTenureMonths = 12;
  double _safeSpendingPercent = 30.0;
  bool _showBaselineInputs = true;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _liquidBalanceController.dispose();
    _plannedSavingsController.dispose();
    _emergencyReserveController.dispose();
    _interestRateController.dispose();
    super.dispose();
  }

  void _resetSimulation() {
    setState(() {
      _nameController.clear();
      _amountController.clear();
      _liquidBalanceController.clear();
      _plannedSavingsController.clear();
      _emergencyReserveController.clear();
      _interestRateController.text = '12.0';
      _method = SimulationPaymentMethod.cash;
      _emiTenureMonths = 12;
      _safeSpendingPercent = 30.0;
    });
  }

  double? _parseOptionalAmount(TextEditingController c) {
    final text = c.text.replaceAll(',', '').trim();
    if (text.isEmpty) return null;
    return double.tryParse(text);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isCompact = DashboardTheme.isMobile(screenWidth);
    final isDesktop = screenWidth >= 980;

    final purchaseAmount = _parseOptionalAmount(_amountController) ?? 0.0;
    final liquidBalance = _parseOptionalAmount(_liquidBalanceController);
    final plannedSavings =
        _parseOptionalAmount(_plannedSavingsController) ?? 0.0;
    final emergencyReserve =
        _parseOptionalAmount(_emergencyReserveController) ?? 0.0;
    final interestRate =
        (_parseOptionalAmount(_interestRateController) ?? 12.0).clamp(0.0, 60.0);

    final recurringCommitments =
        widget.snapshot.recurringSummary.totalMonthlyCommitted;

    final simInput = WhatIfSimulationInput(
      purchaseName: _nameController.text.trim(),
      purchaseAmount: purchaseAmount,
      paymentMethod: _method,
      emiTenureMonths: _emiTenureMonths,
      annualInterestRate: interestRate,
      availableLiquidBalance: liquidBalance,
      currentMonthlyIncome: widget.snapshot.totalIncome,
      currentMonthlyCommitments: recurringCommitments,
      plannedMonthlySavings: plannedSavings,
      emergencyReserve: emergencyReserve,
      safeSpendingPercent: _safeSpendingPercent,
    );

    final result = WhatIfSimulatorEngine.evaluate(simInput);

    return Container(
      decoration: DashboardTheme.navyHeroDecoration(radius: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              right: -60,
              top: -60,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      DashboardTheme.brightGreen.withValues(alpha: 0.18),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(isCompact ? 16 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header + Read-only Badge + Reset Action
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final narrowHeader = constraints.maxWidth < 540;
                      final titleRow = Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  DashboardTheme.brightGreen,
                                  DashboardTheme.primaryEmerald,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(13),
                              boxShadow: [
                                BoxShadow(
                                  color: DashboardTheme.brightGreen
                                      .withValues(alpha: 0.25),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(
                                LucideIcons.calculator,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    Text(
                                      'What-If Financial Simulator',
                                      style: DashboardTheme.sectionTitle(
                                        screenWidth,
                                      ).copyWith(color: Colors.white),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8.5,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: DashboardTheme.brightGreen
                                            .withValues(alpha: 0.18),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: DashboardTheme.brightGreen
                                              .withValues(alpha: 0.4),
                                        ),
                                      ),
                                      child: const Text(
                                        'Read-Only Sandbox',
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFFA7F3D0),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Explore how a purchase or financial decision could affect your available money and savings goals.',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: Colors.white.withValues(alpha: 0.74),
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );

                      final resetBtn = OutlinedButton.icon(
                        onPressed: _resetSimulation,
                        icon: const Icon(LucideIcons.rotateCcw, size: 14),
                        label: const Text(
                          'Reset',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.white.withValues(alpha: 0.08),
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      );

                      if (narrowHeader) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            titleRow,
                            const SizedBox(height: 12),
                            resetBtn,
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: titleRow),
                          const SizedBox(width: 12),
                          resetBtn,
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  if (isDesktop)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: _buildInputsColumn(
                            context,
                            recurringCommitments,
                            isCompact,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 6,
                          child: _buildResultsColumn(
                            simInput,
                            result,
                            isCompact,
                          ),
                        ),
                      ],
                    )
                  else ...[
                    _buildInputsColumn(
                      context,
                      recurringCommitments,
                      isCompact,
                    ),
                    const SizedBox(height: 18),
                    _buildResultsColumn(simInput, result, isCompact),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputsColumn(
    BuildContext context,
    double recurringCommitments,
    bool isCompact,
  ) {
    return Container(
      padding: EdgeInsets.all(isCompact ? 14 : 18),
      decoration: DashboardTheme.slateCardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                LucideIcons.slidersHorizontal,
                size: 15,
                color: DashboardTheme.primaryEmerald,
              ),
              SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Scenario Parameters',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: DashboardTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildLabeledField(
            label: 'Purchase Name',
            controller: _nameController,
            hint: 'e.g. Workstation Laptop, Equipment Upgrade',
          ),
          const SizedBox(height: 12),
          _buildLabeledField(
            label: 'Purchase Amount (₹)',
            controller: _amountController,
            hint: 'e.g. 65000',
            numeric: true,
          ),
          const SizedBox(height: 14),

          const Text(
            'Payment Method',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: DashboardTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: DashboardTheme.elevatedSurface,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: DashboardTheme.border),
            ),
            child: Row(
              children: [
                _buildMethodTab(
                  label: 'Cash Upfront',
                  icon: LucideIcons.banknote,
                  selected: _method == SimulationPaymentMethod.cash,
                  onTap: () =>
                      setState(() => _method = SimulationPaymentMethod.cash),
                ),
                _buildMethodTab(
                  label: 'EMI Plan',
                  icon: LucideIcons.calendarClock,
                  selected: _method == SimulationPaymentMethod.emi,
                  onTap: () =>
                      setState(() => _method = SimulationPaymentMethod.emi),
                ),
              ],
            ),
          ),

          if (_method == SimulationPaymentMethod.emi) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'EMI Tenure (Months)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: DashboardTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: DashboardTheme.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            value: _emiTenureMonths,
                            isExpanded: true,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: DashboardTheme.textPrimary,
                            ),
                            items: const [3, 6, 9, 12, 18, 24, 36]
                                .map(
                                  (m) => DropdownMenuItem<int>(
                                    value: m,
                                    child: Text('$m months'),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _emiTenureMonths = val);
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildLabeledField(
                    label: 'Interest Rate (% p.a.)',
                    controller: _interestRateController,
                    hint: '12.0',
                    numeric: true,
                    allowDecimal: true,
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 16),
          const Divider(height: 1, color: DashboardTheme.border),
          const SizedBox(height: 12),

          InkWell(
            onTap: () =>
                setState(() => _showBaselineInputs = !_showBaselineInputs),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Financial Baseline Inputs (Local Only)',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: DashboardTheme.primaryEmerald,
                      ),
                    ),
                  ),
                  Icon(
                    _showBaselineInputs
                        ? LucideIcons.chevronUp
                        : LucideIcons.chevronDown,
                    size: 16,
                    color: DashboardTheme.primaryEmerald,
                  ),
                ],
              ),
            ),
          ),

          if (_showBaselineInputs) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: DashboardTheme.elevatedSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: DashboardTheme.border),
              ),
              child: Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  _BaselineTag(
                    label: 'Recorded Inflow',
                    value: formatInrCurrency(widget.snapshot.totalIncome),
                  ),
                  _BaselineTag(
                    label: 'Recurring Commitments',
                    value: '${formatInrCurrency(recurringCommitments)}/mo',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            _buildLabeledField(
              label: 'Available Liquid Balance (₹) *',
              controller: _liquidBalanceController,
              hint: 'Required for cash impact — enter spendable balance',
              numeric: true,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildLabeledField(
                    label: 'Planned Monthly Savings (₹)',
                    controller: _plannedSavingsController,
                    hint: '0',
                    numeric: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildLabeledField(
                    label: 'Emergency Reserve (₹)',
                    controller: _emergencyReserveController,
                    hint: '0',
                    numeric: true,
                  ),
                ),
              ],
            ),
            if (_method == SimulationPaymentMethod.cash) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 2,
                  children: [
                    const Text(
                      'Safe-Spending Threshold (assumed)',
                      style: DashboardTheme.metadata,
                    ),
                    Text(
                      '${_safeSpendingPercent.toStringAsFixed(0)}% of liquid balance',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: DashboardTheme.primaryEmerald,
                      ),
                    ),
                  ],
                ),
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 4,
                  thumbShape:
                      const RoundSliderThumbShape(enabledThumbRadius: 7),
                ),
                child: Slider(
                  value: _safeSpendingPercent,
                  min: 10,
                  max: 60,
                  divisions: 10,
                  activeColor: DashboardTheme.primaryEmerald,
                  inactiveColor: DashboardTheme.mint,
                  onChanged: (v) => setState(() => _safeSpendingPercent = v),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildMethodTab({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
          decoration: BoxDecoration(
            color: selected ? DashboardTheme.deepNavy : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? Colors.white : DashboardTheme.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color:
                        selected ? Colors.white : DashboardTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabeledField({
    required String label,
    required TextEditingController controller,
    required String hint,
    bool numeric = false,
    bool allowDecimal = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: DashboardTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 40,
          child: TextField(
            controller: controller,
            onChanged: (_) => setState(() {}),
            keyboardType: numeric
                ? TextInputType.numberWithOptions(decimal: allowDecimal)
                : TextInputType.text,
            inputFormatters: numeric
                ? [
                    FilteringTextInputFormatter.allow(
                      RegExp(allowDecimal ? r'[0-9.]' : r'[0-9]'),
                    ),
                  ]
                : null,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: DashboardTheme.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontSize: 12,
                color: DashboardTheme.textMuted,
                fontWeight: FontWeight.w400,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              filled: true,
              fillColor: DashboardTheme.elevatedSurface,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: DashboardTheme.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: DashboardTheme.primaryEmerald,
                  width: 1.4,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultsColumn(
    WhatIfSimulationInput input,
    WhatIfSimulationResult result,
    bool isCompact,
  ) {
    final beforeBalText = result.beforeAvailableBalance != null
        ? formatInrCurrency(result.beforeAvailableBalance!)
        : 'Input required';
    final afterBalText = !result.hasLiquidBalanceInput
        ? 'Input required'
        : (input.purchaseAmount <= 0
            ? formatInrCurrency(result.beforeAvailableBalance!)
            : formatInrCurrency(result.afterAvailableBalance!));

    final beforeCapText = result.beforeMonthlySavingsCapacity != null
        ? formatInrCurrency(result.beforeMonthlySavingsCapacity!)
        : 'No inflow baseline';
    final afterCapText = result.afterMonthlySavingsCapacity != null
        ? formatInrCurrency(result.afterMonthlySavingsCapacity!)
        : 'No inflow baseline';

    final isAfterWarning =
        (result.hasRequiredInputs && (result.afterAvailableBalance ?? 0) < 0) ||
            (result.dipsIntoEmergencyReserve ?? false) ||
            (result.monthlyCashFlowAfterEmi ?? 0) < 0;

    return Container(
      padding: EdgeInsets.all(isCompact ? 14 : 18),
      decoration: DashboardTheme.slateCardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.gitCompare,
                      size: 15,
                      color: DashboardTheme.primaryEmerald,
                    ),
                    SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'Projected Impact Comparison',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: DashboardTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (input.purchaseName.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: DashboardTheme.mint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    input.purchaseName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: DashboardTheme.primaryEmerald,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          if (input.paymentMethod == SimulationPaymentMethod.emi)
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _SimMetricChip(
                  label: 'Monthly EMI',
                  value: result.hasRequiredInputs
                      ? formatInrCurrency(result.monthlyEmi ?? 0)
                      : 'Enter amount',
                  accent: DashboardTheme.deepNavy,
                ),
                _SimMetricChip(
                  label: 'Total Repayment',
                  value: result.hasRequiredInputs
                      ? formatInrCurrency(result.totalRepayment ?? 0)
                      : 'Enter amount',
                  accent: DashboardTheme.textPrimary,
                ),
                _SimMetricChip(
                  label: 'Estimated Interest',
                  value: result.hasRequiredInputs
                      ? formatInrCurrency(result.estimatedInterest ?? 0)
                      : 'Enter amount',
                  accent: DashboardTheme.warning,
                ),
                _SimMetricChip(
                  label: 'Cash Flow After EMI',
                  value: result.monthlyCashFlowAfterEmi != null
                      ? formatInrCurrency(result.monthlyCashFlowAfterEmi!)
                      : 'No inflow baseline',
                  accent: (result.monthlyCashFlowAfterEmi ?? 0) < 0
                      ? DashboardTheme.danger
                      : DashboardTheme.primaryEmerald,
                ),
              ],
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _SimMetricChip(
                  label: 'Projected Balance',
                  value: result.hasRequiredInputs
                      ? formatInrCurrency(result.afterAvailableBalance!)
                      : 'Input required',
                  accent: !result.hasRequiredInputs
                      ? DashboardTheme.textSecondary
                      : ((result.afterAvailableBalance ?? 0) < 0
                          ? DashboardTheme.danger
                          : DashboardTheme.primaryEmerald),
                ),
                _SimMetricChip(
                  label: 'Remaining Spend Capacity',
                  value: result.remainingSpendingCapacity != null
                      ? formatInrCurrency(result.remainingSpendingCapacity!)
                      : 'Input required',
                  accent: (result.remainingSpendingCapacity ?? 0) < 0
                      ? DashboardTheme.danger
                      : DashboardTheme.primaryEmerald,
                ),
                _SimMetricChip(
                  label: 'Safe-Spending Check',
                  value: result.exceedsSafeSpendingThreshold == null
                      ? 'Pending inputs'
                      : (result.exceedsSafeSpendingThreshold!
                          ? 'Exceeds ${input.safeSpendingPercent.toStringAsFixed(0)}%'
                          : 'Within Threshold'),
                  accent: result.exceedsSafeSpendingThreshold == null
                      ? DashboardTheme.textSecondary
                      : (result.exceedsSafeSpendingThreshold!
                          ? DashboardTheme.warning
                          : DashboardTheme.primaryEmerald),
                ),
              ],
            ),

          const SizedBox(height: 14),

          // Comparison Table
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: DashboardTheme.border),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: const BoxDecoration(
                    color: DashboardTheme.elevatedSurface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(11),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: Text(
                          'Metric',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: DashboardTheme.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          'Before Purchase',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: DashboardTheme.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          'After Scenario',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: DashboardTheme.deepNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                _ComparisonRow(
                  metric: 'Available balance',
                  before: beforeBalText,
                  after: afterBalText,
                  highlightDanger: result.hasRequiredInputs &&
                      (result.afterAvailableBalance ?? 0) < 0,
                ),
                _ComparisonRow(
                  metric: 'Monthly commitments',
                  before: formatInrCurrency(result.beforeMonthlyCommitments),
                  after: formatInrCurrency(result.afterMonthlyCommitments),
                ),
                _ComparisonRow(
                  metric: 'Savings capacity',
                  before: beforeCapText,
                  after: afterCapText,
                  highlightDanger:
                      (result.afterMonthlySavingsCapacity ?? 0) < 0,
                ),
                _ComparisonRow(
                  metric: 'Goal impact',
                  before: result.goalImpactSummaryBefore,
                  after: result.goalImpactSummaryAfter,
                  isLast: true,
                  highlightDanger: isAfterWarning,
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isAfterWarning
                  ? const Color(0xFFFFFBEB)
                  : DashboardTheme.elevatedSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isAfterWarning
                    ? const Color(0xFFFDE68A)
                    : DashboardTheme.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isAfterWarning
                          ? LucideIcons.alertTriangle
                          : LucideIcons.info,
                      size: 15,
                      color: isAfterWarning
                          ? DashboardTheme.warning
                          : DashboardTheme.deepNavy,
                    ),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        'Scenario Summary & Assumptions',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isAfterWarning
                              ? DashboardTheme.warning
                              : DashboardTheme.deepNavy,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  result.tradeoffExplanation,
                  style: const TextStyle(
                    fontSize: 12,
                    color: DashboardTheme.textPrimary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  input.paymentMethod == SimulationPaymentMethod.emi
                      ? 'Assumptions: Standard reducing-balance amortizing EMI; excludes processing fees/taxes unless added to purchase amount; local read-only estimate.'
                      : 'Assumptions: Liquid balance uses only your entered spendable cash (never net worth or identity profiles); safe-spend threshold = ${input.safeSpendingPercent.toStringAsFixed(0)}%.',
                  style: DashboardTheme.metadata.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BaselineTag extends StatelessWidget {
  final String label;
  final String value;

  const _BaselineTag({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            '$label: ',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              color: DashboardTheme.textSecondary,
            ),
          ),
        ),
        Flexible(
          flex: 0,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: DashboardTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _SimMetricChip extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;

  const _SimMetricChip({
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 120),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: DashboardTheme.elevatedSurface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: DashboardTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: DashboardTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: DashboardTheme.numericMedium.copyWith(
              fontSize: 13.5,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  final String metric;
  final String before;
  final String after;
  final bool isLast;
  final bool highlightDanger;

  const _ComparisonRow({
    required this.metric,
    required this.before,
    required this.after,
    this.isLast = false,
    this.highlightDanger = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: DashboardTheme.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              metric,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: DashboardTheme.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              before,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: DashboardTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              after,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: highlightDanger
                    ? DashboardTheme.danger
                    : DashboardTheme.primaryEmerald,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
