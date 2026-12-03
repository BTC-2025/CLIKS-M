import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/contribution_allocation_calculator.dart';
import '../../logic/portfolio_rebalancing_calculator.dart';
import '../../models/rebalancing_inputs.dart';
import '../../models/rebalancing_result.dart';
import '../widgets/allocation_summary_cards.dart';
import '../widgets/contribution_allocator.dart';
import '../widgets/current_portfolio_panel.dart';
import '../widgets/current_target_chart.dart';
import '../widgets/portfolio_distribution_chart.dart';
import '../widgets/portfolio_insights.dart';
import '../widgets/portfolio_rebalancing_theme.dart';
import '../widgets/rebalancing_action_table.dart';
import '../widgets/target_allocation_panel.dart';

/// Dedicated UI-only Portfolio Rebalancing Calculator under Payments.
///
/// Zero network requests, zero connection to Investments/Accounts modules,
/// zero real buy/sell execution, and zero persistence.
class PortfolioRebalancingPage extends StatefulWidget {
  const PortfolioRebalancingPage({super.key});

  @override
  State<PortfolioRebalancingPage> createState() =>
      _PortfolioRebalancingPageState();
}

class _PortfolioRebalancingPageState extends State<PortfolioRebalancingPage> {
  final GlobalKey _resultsAnchorKey = GlobalKey();
  final List<AssetRowControllers> _rows = [];
  late final TextEditingController _toleranceController;
  late final TextEditingController _newInvestmentController;

  int _customAssetSeq = 1;
  bool _advancedExpanded = false;

  late RebalancingValidationOutcome _validation;
  RebalancingResult? _result;
  ContributionAllocationResult? _contributionResult;

  @override
  void initState() {
    super.initState();
    _toleranceController = TextEditingController();
    _newInvestmentController = TextEditingController();
    _resetToDefault(notify: false);
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    _toleranceController.dispose();
    _newInvestmentController.dispose();
    super.dispose();
  }

  void _resetToDefault({bool notify = true}) {
    for (final r in _rows) {
      r.dispose();
    }
    _rows.clear();

    for (final asset in PortfolioRebalancingCalculator.defaultSampleAssets()) {
      _rows.add(
        AssetRowControllers(
          id: asset.id,
          name: asset.name,
          value: '${asset.currentValue.round()}',
          target: '${asset.targetPercent.round()}',
        ),
      );
    }

    _toleranceController.text = '0';
    _newInvestmentController.text = '';
    _recomputeSnapshot(notify: notify);
  }

  List<RawPortfolioAssetEntry> _collectRawEntries() {
    return _rows
        .map(
          (r) => RawPortfolioAssetEntry(
            id: r.id,
            nameRaw: r.nameController.text,
            currentValueRaw: r.valueController.text,
            targetPercentRaw: r.targetController.text,
          ),
        )
        .toList();
  }

  double _liveTotalPortfolioValue() {
    double sum = 0.0;
    for (final r in _rows) {
      sum +=
          PortfolioRebalancingCalculator.parseNonNegativeNumber(
            r.valueController.text,
          ) ??
          0.0;
    }
    return sum;
  }

  void _recomputeSnapshot({bool notify = true, bool scrollToResults = false}) {
    final outcome = PortfolioRebalancingCalculator.validateRawInputs(
      entries: _collectRawEntries(),
      toleranceRaw: _toleranceController.text,
      newInvestmentRaw: _newInvestmentController.text.trim().isEmpty
          ? '0'
          : _newInvestmentController.text,
    );

    RebalancingResult? nextResult;
    ContributionAllocationResult? nextContrib;

    if (outcome.isValid && outcome.validatedInputs != null) {
      final validInputs = outcome.validatedInputs!;
      nextResult = PortfolioRebalancingCalculator.evaluate(validInputs);
      nextContrib = ContributionAllocationCalculator.allocateNewContribution(
        assets: validInputs.assets,
        newInvestmentAmount: validInputs.newInvestmentAmount,
      );
    }

    if (!notify) {
      _validation = outcome;
      _result = nextResult;
      _contributionResult = nextContrib;
      return;
    }

    setState(() {
      _validation = outcome;
      _result = nextResult;
      _contributionResult = nextContrib;
    });

    if (scrollToResults && outcome.isValid) {
      final ctx = _resultsAnchorKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    }
  }

  void _addAssetRow() {
    final newId = 'custom_asset_${_customAssetSeq++}';
    setState(() {
      _rows.add(
        AssetRowControllers(
          id: newId,
          name: 'Custom Asset $_customAssetSeq',
          value: '0',
          target: '0',
        ),
      );
    });
    _recomputeSnapshot();
  }

  void _removeAssetRow(String assetId) {
    final idx = _rows.indexWhere((r) => r.id == assetId);
    if (idx == -1) return;
    final removed = _rows.removeAt(idx);
    removed.dispose();
    _recomputeSnapshot();
  }

  void _distributeRemainingAllocation() {
    final zeroRows = _rows.where((r) {
      final val =
          PortfolioRebalancingCalculator.parseNonNegativeNumber(
            r.targetController.text,
          ) ??
          0.0;
      return val <= 0.0001;
    }).toList();

    final summary = _validation.targetSummary;
    if (summary.statusKind != TargetAllocationStatusKind.belowTarget ||
        zeroRows.isEmpty) {
      return;
    }

    final remaining = summary.remainingOrExcessPercent;
    final baseShare = ((remaining / zeroRows.length) * 100.0).floor() / 100.0;
    double distributedSoFar = 0.0;

    for (int i = 0; i < zeroRows.length; i++) {
      final double share = i == zeroRows.length - 1
          ? ((remaining - distributedSoFar) * 100.0).round() / 100.0
          : baseShare;
      distributedSoFar += share;
      zeroRows[i].targetController.text = share == share.roundToDouble()
          ? '${share.round()}'
          : share.toStringAsFixed(2);
    }
    _recomputeSnapshot();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 720;
    final isDesktopSplit = screenWidth >= 1040;
    final pad = isMobile ? 16.0 : 28.0;

    final liveTotal = _liveTotalPortfolioValue();
    final res = _result;

    return Scaffold(
      backgroundColor: PortfolioRebalancingTheme.mainCanvas,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(pad, 22, pad, isMobile ? 110 : 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(isMobile),
            const SizedBox(height: 18),
            if (isDesktopSplit)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 46,
                    child: _buildLeftSetupPanel(liveTotal, isMobile),
                  ),
                  const SizedBox(width: 20),
                  Expanded(flex: 54, child: _buildRightAnalysisPanel(isMobile)),
                ],
              )
            else ...[
              _buildLeftSetupPanel(liveTotal, isMobile),
              const SizedBox(height: 18),
              _buildRightAnalysisPanel(isMobile),
            ],
            if (res != null) ...[
              const SizedBox(height: 18),
              CurrentTargetChart(result: res, isMobile: isMobile),
              const SizedBox(height: 14),
              PortfolioDistributionChart(result: res, isMobile: isMobile),
              const SizedBox(height: 14),
              RebalancingActionTable(result: res, isMobile: isMobile),
              const SizedBox(height: 14),
              PortfolioInsightsCard(insights: res.insights, isMobile: isMobile),
              const SizedBox(height: 14),
              ContributionAllocatorCard(
                contributionController: _newInvestmentController,
                errorText: _validation.newInvestmentError,
                contributionResult: _contributionResult,
                onChanged: () => _recomputeSnapshot(),
                isMobile: isMobile,
              ),
            ],
            const SizedBox(height: 18),
            _buildDisclaimer(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 18 : 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [PortfolioRebalancingTheme.deepNavy, Color(0xFF143832)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: PortfolioRebalancingTheme.deepNavy.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stackActions = constraints.maxWidth < 760;
          final titleBlock = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: PortfolioRebalancingTheme.brightGreen.withValues(
                    alpha: 0.16,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: PortfolioRebalancingTheme.brightGreen.withValues(
                      alpha: 0.4,
                    ),
                  ),
                ),
                child: const Center(
                  child: Icon(
                    LucideIcons.scale,
                    size: 22,
                    color: PortfolioRebalancingTheme.brightGreen,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 3.5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.pieChart,
                            size: 12,
                            color: PortfolioRebalancingTheme.brightGreen,
                          ),
                          SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              'INDICATIVE ALLOCATION TOOL · NO LIVE TRADES',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                color: PortfolioRebalancingTheme.brightGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Portfolio Rebalancing Calculator',
                      style: TextStyle(
                        fontSize: isMobile ? 21 : 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Compare your current portfolio with your target allocation and calculate the adjustments needed to bring your investments back into balance.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFFE2E8F0),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Manually enter asset values, customize target weights & tolerance bands, and inspect BUY/SELL adjustments locally.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final actions = Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _resetToDefault(),
                icon: const Icon(LucideIcons.rotateCcw, size: 15),
                label: const Text('Reset'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _recomputeSnapshot(scrollToResults: true),
                icon: const Icon(LucideIcons.refreshCw, size: 15),
                label: const Text(
                  'Calculate Rebalancing',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: PortfolioRebalancingTheme.brightGreen,
                  foregroundColor: PortfolioRebalancingTheme.deepNavy,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
            ],
          );

          if (stackActions) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [titleBlock, const SizedBox(height: 14), actions],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: titleBlock),
              const SizedBox(width: 16),
              actions,
            ],
          );
        },
      ),
    );
  }

  Widget _buildLeftSetupPanel(double liveTotal, bool isMobile) {
    return Column(
      children: [
        CurrentPortfolioPanel(
          rows: _rows,
          liveTotalValue: liveTotal,
          nameErrors: _validation.assetNameErrors,
          valueErrors: _validation.assetValueErrors,
          onChanged: () => _recomputeSnapshot(),
          onAddAsset: _addAssetRow,
          onRemoveAsset: _removeAssetRow,
          isMobile: isMobile,
        ),
        const SizedBox(height: 14),
        TargetAllocationPanel(
          rows: _rows,
          targetErrors: _validation.assetTargetErrors,
          targetSummary: _validation.targetSummary,
          portfolioLevelError: _validation.portfolioLevelError,
          toleranceController: _toleranceController,
          toleranceError: _validation.toleranceError,
          advancedExpanded: _advancedExpanded,
          onToggleAdvanced: () =>
              setState(() => _advancedExpanded = !_advancedExpanded),
          onChanged: () => _recomputeSnapshot(),
          onDistributeRemaining: _distributeRemainingAllocation,
          onCalculate: () => _recomputeSnapshot(scrollToResults: true),
          onReset: () => _resetToDefault(),
          isMobile: isMobile,
        ),
      ],
    );
  }

  Widget _buildRightAnalysisPanel(bool isMobile) {
    final res = _result;
    return Column(
      key: _resultsAnchorKey,
      children: [
        if (res == null)
          _buildInvalidStateCard(isMobile)
        else ...[
          AllocationSummaryCards(result: res),
          if (!res.hasPositivePortfolio) ...[
            const SizedBox(height: 14),
            _buildZeroPortfolioNotice(isMobile),
          ] else ...[
            const SizedBox(height: 14),
            _buildQuickDriftOverviewCard(res, isMobile),
          ],
        ],
      ],
    );
  }

  Widget _buildInvalidStateCard(bool isMobile) {
    final msg =
        _validation.portfolioLevelError ??
        _validation.toleranceError ??
        'Please resolve the highlighted portfolio values or target percentages (must equal 100%).';
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 18 : 24),
      decoration: PortfolioRebalancingTheme.cardDecoration(
        borderColor: PortfolioRebalancingTheme.coral.withValues(alpha: 0.4),
      ),
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: Icon(
                LucideIcons.alertTriangle,
                size: 24,
                color: PortfolioRebalancingTheme.coral,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Target allocation or portfolio inputs require attention',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: PortfolioRebalancingTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            msg,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: PortfolioRebalancingTheme.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZeroPortfolioNotice(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 18),
      decoration: PortfolioRebalancingTheme.cardDecoration(),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            LucideIcons.info,
            size: 18,
            color: PortfolioRebalancingTheme.infoBlue,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Current portfolio value is ₹0. Main BUY/SELL rebalancing requires a positive current portfolio value. You can still allocate fresh capital using Allocate New Investment below.',
              style: TextStyle(
                fontSize: 12.5,
                color: PortfolioRebalancingTheme.textPrimary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickDriftOverviewCard(RebalancingResult res, bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: PortfolioRebalancingTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rebalancing Action Preview',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: PortfolioRebalancingTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Exact target adjustments and tolerance-band status per asset class',
            style: TextStyle(
              fontSize: 12,
              color: PortfolioRebalancingTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          ...res.assetResults.map((r) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: PortfolioRebalancingTheme.mainCanvas,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: PortfolioRebalancingTheme.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.assetName,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: PortfolioRebalancingTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Curr ${r.currentAllocationPercent.toStringAsFixed(1)}% · Target ${r.targetPercent.toStringAsFixed(1)}% (${PortfolioRebalancingCalculator.formatPp(r.allocationDifferencePp)})',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: PortfolioRebalancingTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      PortfolioRebalancingTheme.actionBadge(r.toleranceAction),
                      const SizedBox(height: 3),
                      Text(
                        PortfolioRebalancingCalculator.formatInr(
                          r.requiredAdjustment,
                          showPositiveSign: true,
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: r.requiredAdjustment > 0.5
                              ? PortfolioRebalancingTheme.emerald
                              : (r.requiredAdjustment < -0.5
                                    ? PortfolioRebalancingTheme.coral
                                    : PortfolioRebalancingTheme.textSecondary),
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

  Widget _buildDisclaimer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PortfolioRebalancingTheme.border),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            LucideIcons.shieldAlert,
            size: 16,
            color: PortfolioRebalancingTheme.textSecondary,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Portfolio rebalancing calculations are estimates based on the current values and target allocations entered by the user. Actual transaction amounts may differ due to price movements, taxes, fees, liquidity, and market conditions. This calculator does not execute trades or provide personalized investment advice.',
              style: TextStyle(
                fontSize: 11.5,
                color: PortfolioRebalancingTheme.textSecondary,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
