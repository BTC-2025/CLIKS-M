import '../../../dashboard/analytics/dashboard_analytics_aggregator.dart'
    show formatCompactInr, formatInrCurrency;
import '../../logic/financial_simulator_calculator.dart'
    show FinancialSimulatorCalculator;
import '../../retirement_planner/logic/retirement_calculator.dart'
    show RetirementCalculator;
import '../models/portfolio_asset.dart';
import '../models/rebalancing_inputs.dart';
import '../models/rebalancing_result.dart';

/// Pure frontend calculation and validation engine for the Portfolio Rebalancing
/// Calculator.
///
/// Zero backend APIs, zero network calls, zero AI/ML, zero persistence.
class PortfolioRebalancingCalculator {
  PortfolioRebalancingCalculator._();

  static const double maxMarketValue = 100000000000.0; // ₹10,000 Crore
  static const double maxTargetPercent = 100.0;
  static const double maxToleranceBandPp = 10.0;
  static const double targetSumTolerance = 0.01;

  static List<PortfolioAsset> defaultSampleAssets() => const [
    PortfolioAsset(
      id: 'asset_domestic_equity',
      name: 'Domestic Equity',
      currentValue: 400000,
      targetPercent: 40,
    ),
    PortfolioAsset(
      id: 'asset_intl_equity',
      name: 'International Equity',
      currentValue: 100000,
      targetPercent: 10,
    ),
    PortfolioAsset(
      id: 'asset_debt',
      name: 'Debt / Fixed Income',
      currentValue: 250000,
      targetPercent: 25,
    ),
    PortfolioAsset(
      id: 'asset_gold',
      name: 'Gold',
      currentValue: 100000,
      targetPercent: 10,
    ),
    PortfolioAsset(
      id: 'asset_real_estate',
      name: 'Real Estate',
      currentValue: 0,
      targetPercent: 5,
    ),
    PortfolioAsset(
      id: 'asset_cash',
      name: 'Cash / Liquid Funds',
      currentValue: 150000,
      targetPercent: 10,
    ),
    PortfolioAsset(
      id: 'asset_other',
      name: 'Other Investments',
      currentValue: 0,
      targetPercent: 0,
    ),
  ];

  static double? parseNonNegativeNumber(String raw) =>
      FinancialSimulatorCalculator.parseStrictNonNegativeNumber(raw);

  static String formatInr(double amount, {bool showPositiveSign = false}) =>
      formatInrCurrency(amount, showPositiveSign: showPositiveSign);

  static String formatCompact(double amount) => formatCompactInr(amount);

  static String formatHeadline(double amount) =>
      RetirementCalculator.formatCorpusHeadline(amount);

  static String formatPercent(double percent, {int decimals = 2}) {
    if (percent.isNaN || percent.isInfinite) return '0.00%';
    return '${percent.toStringAsFixed(decimals)}%';
  }

  static String formatPp(double pp) {
    if (pp.isNaN || pp.isInfinite) return '0.00 pp';
    final sign = pp > 0.005 ? '+' : '';
    return '$sign${pp.toStringAsFixed(2)} pp';
  }

  static TargetAllocationSummary summarizeTargetAllocations(
    List<double?> parsedTargets,
  ) {
    final total = parsedTargets.fold<double>(0.0, (acc, v) => acc + (v ?? 0.0));
    final diff = total - 100.0;
    if (diff.abs() <= targetSumTolerance) {
      return TargetAllocationSummary(
        totalTargetPercent: 100.0,
        statusKind: TargetAllocationStatusKind.complete,
        remainingOrExcessPercent: 0.0,
      );
    }
    if (diff < 0) {
      return TargetAllocationSummary(
        totalTargetPercent: total,
        statusKind: TargetAllocationStatusKind.belowTarget,
        remainingOrExcessPercent: -diff,
      );
    }
    return TargetAllocationSummary(
      totalTargetPercent: total,
      statusKind: TargetAllocationStatusKind.aboveTarget,
      remainingOrExcessPercent: diff,
    );
  }

  /// Validates all asset entries, target sum == 100%, tolerance band (0..10),
  /// and optional new investment contribution (>= 0).
  static RebalancingValidationOutcome validateRawInputs({
    required List<RawPortfolioAssetEntry> entries,
    required String toleranceRaw,
    String newInvestmentRaw = '0',
  }) {
    final nameErrors = <String, String>{};
    final valueErrors = <String, String>{};
    final targetErrors = <String, String>{};
    String? portfolioLevelError;
    String? toleranceError;
    String? newInvestmentError;

    if (entries.isEmpty) {
      return RebalancingValidationOutcome(
        isValid: false,
        assetNameErrors: const {},
        assetValueErrors: const {},
        assetTargetErrors: const {},
        portfolioLevelError: 'Add at least one asset class to calculate.',
        targetSummary: summarizeTargetAllocations(const []),
      );
    }

    final seenNames = <String, String>{};
    final parsedAssets = <PortfolioAsset>[];
    final parsedTargets = <double?>[];

    for (final entry in entries) {
      final name = entry.nameRaw.trim();
      final normName = name.toLowerCase();
      if (name.isEmpty) {
        nameErrors[entry.id] = 'Asset name is required.';
      } else if (seenNames.containsKey(normName)) {
        nameErrors[entry.id] = 'Duplicate asset class name.';
        nameErrors[seenNames[normName]!] = 'Duplicate asset class name.';
      } else {
        seenNames[normName] = entry.id;
      }

      final valTrim = entry.currentValueRaw.trim();
      double? value;
      if (valTrim.isEmpty) {
        valueErrors[entry.id] = 'Required (0 or more).';
      } else {
        value = parseNonNegativeNumber(valTrim);
        if (value == null) {
          valueErrors[entry.id] = 'Invalid non-negative value.';
        } else if (value > maxMarketValue) {
          valueErrors[entry.id] = 'Exceeds supported INR limit.';
        }
      }

      final targetTrim = entry.targetPercentRaw.trim();
      double? target;
      if (targetTrim.isEmpty) {
        targetErrors[entry.id] = 'Required (0% – 100%).';
      } else {
        target = parseNonNegativeNumber(targetTrim);
        if (target == null) {
          targetErrors[entry.id] = 'Invalid %';
        } else if (target > maxTargetPercent) {
          targetErrors[entry.id] = 'Max 100%';
        }
      }
      parsedTargets.add(target);

      if (!nameErrors.containsKey(entry.id) &&
          value != null &&
          target != null &&
          !valueErrors.containsKey(entry.id) &&
          !targetErrors.containsKey(entry.id)) {
        parsedAssets.add(
          PortfolioAsset(
            id: entry.id,
            name: name,
            currentValue: value,
            targetPercent: target,
          ),
        );
      }
    }

    final targetSummary = summarizeTargetAllocations(parsedTargets);
    if (!targetSummary.isValidTotal && targetErrors.isEmpty) {
      portfolioLevelError =
          targetSummary.statusKind == TargetAllocationStatusKind.belowTarget
          ? 'Target allocations total ${targetSummary.totalTargetPercent.toStringAsFixed(2)}%. Add ${targetSummary.remainingOrExcessPercent.toStringAsFixed(2)}% to reach 100%.'
          : 'Target allocations total ${targetSummary.totalTargetPercent.toStringAsFixed(2)}%, exceeding 100% by ${targetSummary.remainingOrExcessPercent.toStringAsFixed(2)}%.';
    }

    double tolerance = 0.0;
    final tolTrim = toleranceRaw.trim();
    if (tolTrim.isEmpty) {
      toleranceError = 'Enter tolerance between 0% and 10%.';
    } else {
      final parsedTol = parseNonNegativeNumber(tolTrim);
      if (parsedTol == null || parsedTol > maxToleranceBandPp) {
        toleranceError = 'Tolerance must be between 0% and 10% (pp).';
      } else {
        tolerance = parsedTol;
      }
    }

    double newInvestment = 0.0;
    final newInvTrim = newInvestmentRaw.trim();
    if (newInvTrim.isNotEmpty) {
      final parsedNewInv = parseNonNegativeNumber(newInvTrim);
      if (parsedNewInv == null) {
        newInvestmentError = 'Enter a valid non-negative contribution amount.';
      } else if (parsedNewInv > maxMarketValue) {
        newInvestmentError = 'Contribution exceeds supported INR limit.';
      } else {
        newInvestment = parsedNewInv;
      }
    }

    final hasErrors =
        nameErrors.isNotEmpty ||
        valueErrors.isNotEmpty ||
        targetErrors.isNotEmpty ||
        portfolioLevelError != null ||
        toleranceError != null ||
        newInvestmentError != null ||
        parsedAssets.length != entries.length;

    if (hasErrors) {
      return RebalancingValidationOutcome(
        isValid: false,
        assetNameErrors: nameErrors,
        assetValueErrors: valueErrors,
        assetTargetErrors: targetErrors,
        portfolioLevelError: portfolioLevelError,
        toleranceError: toleranceError,
        newInvestmentError: newInvestmentError,
        targetSummary: targetSummary,
      );
    }

    return RebalancingValidationOutcome(
      isValid: true,
      assetNameErrors: const {},
      assetValueErrors: const {},
      assetTargetErrors: const {},
      targetSummary: targetSummary,
      validatedInputs: RebalancingInputs(
        assets: parsedAssets,
        toleranceBandPp: tolerance,
        newInvestmentAmount: newInvestment,
      ),
    );
  }

  /// Calculates portfolio rebalancing metrics uniformly from a single snapshot
  /// of original total portfolio value.
  static RebalancingResult evaluate(RebalancingInputs inputs) {
    final totalPortfolio = inputs.assets.fold<double>(
      0.0,
      (sum, a) => sum + a.currentValue,
    );

    if (totalPortfolio <= 0.005) {
      final zeroResults = inputs.assets
          .map(
            (a) => AssetRebalancingResult(
              assetId: a.id,
              assetName: a.name,
              currentValue: 0.0,
              currentAllocationPercent: 0.0,
              targetPercent: a.targetPercent,
              targetValue: 0.0,
              allocationDifferencePp: -a.targetPercent,
              valueDifference: 0.0,
              requiredAdjustment: 0.0,
              rebalancingPercentOfPortfolio: 0.0,
              projectedValueAfterRebalancing: 0.0,
              exactMathAction: RebalanceAction.hold,
              toleranceAction: RebalanceAction.hold,
              toleranceStatus: RebalanceToleranceStatus.aligned,
            ),
          )
          .toList();
      return RebalancingResult(
        totalPortfolioValue: 0.0,
        toleranceBandPp: inputs.toleranceBandPp,
        totalBuyAmount: 0.0,
        totalSellAmount: 0.0,
        netRebalancingDifference: 0.0,
        assetsOutsideTargetCount: 0,
        assetsOutsideToleranceCount: 0,
        largestDriftAsset: null,
        assetResults: zeroResults,
        insights: const [
          'Total portfolio value is currently ₹0. Main rebalancing requires a positive current portfolio value.',
          'You can use Allocate New Investment below to distribute a fresh contribution across your target weights.',
        ],
      );
    }

    final results = <AssetRebalancingResult>[];
    double totalBuy = 0.0;
    double totalSell = 0.0;
    int outsideTargetCount = 0;
    int outsideToleranceCount = 0;
    AssetRebalancingResult? largestDrift;

    for (final asset in inputs.assets) {
      final currentPct = (asset.currentValue / totalPortfolio) * 100.0;
      final targetVal = _roundMoney(
        totalPortfolio * (asset.targetPercent / 100.0),
      );
      final driftPp = currentPct - asset.targetPercent;
      final valDiff = _roundMoney(asset.currentValue - targetVal);
      final adjustment = _roundMoney(targetVal - asset.currentValue);
      final rebalPct = (adjustment.abs() / totalPortfolio) * 100.0;
      final projected = _roundMoney(asset.currentValue + adjustment);

      final RebalanceAction exactAction;
      if (adjustment > 0.5) {
        exactAction = RebalanceAction.buy;
        totalBuy += adjustment;
      } else if (adjustment < -0.5) {
        exactAction = RebalanceAction.sell;
        totalSell += adjustment.abs();
      } else {
        exactAction = RebalanceAction.hold;
      }

      final isAlignedExact = driftPp.abs() <= 0.01 && adjustment.abs() <= 0.5;
      if (!isAlignedExact) {
        outsideTargetCount++;
      }

      final withinTolerance = driftPp.abs() <= inputs.toleranceBandPp + 1e-9;

      final RebalanceToleranceStatus tolStatus;
      final RebalanceAction tolAction;
      if (isAlignedExact) {
        tolStatus = RebalanceToleranceStatus.aligned;
        tolAction = RebalanceAction.hold;
      } else if (withinTolerance) {
        tolStatus = RebalanceToleranceStatus.withinTolerance;
        tolAction = RebalanceAction.hold;
      } else {
        tolStatus = RebalanceToleranceStatus.rebalancingNeeded;
        tolAction = exactAction;
        outsideToleranceCount++;
      }

      final item = AssetRebalancingResult(
        assetId: asset.id,
        assetName: asset.name,
        currentValue: asset.currentValue,
        currentAllocationPercent: currentPct,
        targetPercent: asset.targetPercent,
        targetValue: targetVal,
        allocationDifferencePp: driftPp,
        valueDifference: valDiff,
        requiredAdjustment: adjustment,
        rebalancingPercentOfPortfolio: rebalPct,
        projectedValueAfterRebalancing: projected,
        exactMathAction: exactAction,
        toleranceAction: tolAction,
        toleranceStatus: tolStatus,
      );
      results.add(item);

      if (largestDrift == null ||
          item.allocationDifferencePp.abs() >
              largestDrift.allocationDifferencePp.abs()) {
        largestDrift = item;
      }
    }

    final insights = _buildInsights(
      results: results,
      toleranceBandPp: inputs.toleranceBandPp,
      outsideToleranceCount: outsideToleranceCount,
      largestDrift: largestDrift,
    );

    return RebalancingResult(
      totalPortfolioValue: totalPortfolio,
      toleranceBandPp: inputs.toleranceBandPp,
      totalBuyAmount: _roundMoney(totalBuy),
      totalSellAmount: _roundMoney(totalSell),
      netRebalancingDifference: _roundMoney(totalBuy - totalSell),
      assetsOutsideTargetCount: outsideTargetCount,
      assetsOutsideToleranceCount: outsideToleranceCount,
      largestDriftAsset: largestDrift,
      assetResults: results,
      insights: insights,
    );
  }

  static List<String> _buildInsights({
    required List<AssetRebalancingResult> results,
    required double toleranceBandPp,
    required int outsideToleranceCount,
    required AssetRebalancingResult? largestDrift,
  }) {
    final out = <String>[];

    for (final r in results) {
      if (r.currentValue <= 0 && r.targetPercent <= 0) continue;
      final absDrift = r.allocationDifferencePp.abs();
      if (absDrift <= 0.05) {
        out.add(
          '${r.assetName} is currently aligned with its ${r.targetPercent.toStringAsFixed(1)}% target allocation.',
        );
      } else if (r.allocationDifferencePp > 0) {
        out.add(
          '${r.assetName} is ${absDrift.toStringAsFixed(2)} percentage points above your target allocation.',
        );
      } else {
        out.add(
          '${r.assetName} is under-allocated by ${absDrift.toStringAsFixed(2)} percentage points.',
        );
      }
    }

    if (results.isNotEmpty) {
      final largestTrade = results.reduce(
        (a, b) =>
            a.requiredAdjustment.abs() >= b.requiredAdjustment.abs() ? a : b,
      );
      if (largestTrade.requiredAdjustment.abs() > 0.5) {
        final verb = largestTrade.requiredAdjustment > 0
            ? 'purchase requirement'
            : 'reduction requirement';
        out.add(
          'Largest exact adjustment is in ${largestTrade.assetName}, with an estimated $verb of ${formatInr(largestTrade.requiredAdjustment.abs())}.',
        );
      }
    }

    if (outsideToleranceCount == 0) {
      out.add(
        toleranceBandPp > 0
            ? 'Your portfolio is currently within the selected ±${toleranceBandPp.toStringAsFixed(1)} pp rebalancing tolerance band.'
            : 'All asset classes currently match their entered target allocations.',
      );
    }

    return out;
  }

  static double _roundMoney(double value) => (value * 100.0).round() / 100.0;
}
