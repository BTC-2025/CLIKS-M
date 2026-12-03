import 'dart:math' as math;

import '../models/portfolio_asset.dart';
import '../models/rebalancing_result.dart';

/// Pure frontend contribution-only allocation engine (no asset sales).
///
/// Uses bounded proportional water-filling across under-allocated assets so
/// new investments reduce allocation drift without ever exceeding targets or
/// generating SELL recommendations.
class ContributionAllocationCalculator {
  ContributionAllocationCalculator._();

  static ContributionAllocationResult allocateNewContribution({
    required List<PortfolioAsset> assets,
    required double newInvestmentAmount,
  }) {
    final currentTotal = assets.fold<double>(
      0.0,
      (sum, a) => sum + a.currentValue,
    );
    final contribution = math.max(0.0, newInvestmentAmount);
    final newTotal = currentTotal + contribution;

    final targets = <double>[];
    final deficits = <double>[];
    double totalPositiveDeficit = 0.0;

    for (final a in assets) {
      final tVal = newTotal * (a.targetPercent / 100.0);
      targets.add(tVal);
      final def = math.max(0.0, tVal - a.currentValue);
      deficits.add(def);
      totalPositiveDeficit += def;
    }

    final allocations = List<double>.filled(assets.length, 0.0);
    double surplus = 0.0;

    if (contribution > 0.005) {
      if (totalPositiveDeficit <= 0.005) {
        surplus = contribution;
      } else if (contribution >= totalPositiveDeficit - 0.005) {
        for (int i = 0; i < assets.length; i++) {
          allocations[i] = _roundMoney(deficits[i]);
        }
        surplus = math.max(
          0.0,
          _roundMoney(contribution - totalPositiveDeficit),
        );
      } else {
        // Bisect target fill ratio L in [0, 1] so the most under-allocated
        // asset classes catch up proportionally without overshooting any target.
        double low = 0.0;
        double high = 1.0;

        for (int iter = 0; iter < 80; iter++) {
          final mid = (low + high) / 2.0;
          double spendAtMid = 0.0;
          for (int i = 0; i < assets.length; i++) {
            if (targets[i] <= 0.0 || deficits[i] <= 0.0) continue;
            final desired = mid * targets[i];
            if (desired > assets[i].currentValue) {
              spendAtMid += desired - assets[i].currentValue;
            }
          }
          if (spendAtMid < contribution) {
            low = mid;
          } else {
            high = mid;
          }
        }

        final level = (low + high) / 2.0;
        double rawSum = 0.0;
        final rawAlloc = List<double>.filled(assets.length, 0.0);
        for (int i = 0; i < assets.length; i++) {
          if (targets[i] <= 0.0 || deficits[i] <= 0.0) continue;
          final desired = level * targets[i];
          if (desired > assets[i].currentValue) {
            rawAlloc[i] = desired - assets[i].currentValue;
            rawSum += rawAlloc[i];
          }
        }

        // Normalize for floating-point residuals so sum matches contribution
        final scale = rawSum > 0 ? (contribution / rawSum) : 0.0;
        for (int i = 0; i < assets.length; i++) {
          allocations[i] = _roundMoney(rawAlloc[i] * scale);
        }
      }
    }

    final totalAllocated = _roundMoney(
      allocations.fold<double>(0.0, (a, b) => a + b),
    );
    final rows = <ContributionAssetAllocation>[];
    for (int i = 0; i < assets.length; i++) {
      final postVal = _roundMoney(assets[i].currentValue + allocations[i]);
      final postPct = newTotal > 0.005 ? (postVal / newTotal) * 100.0 : 0.0;
      rows.add(
        ContributionAssetAllocation(
          assetId: assets[i].id,
          assetName: assets[i].name,
          currentValue: assets[i].currentValue,
          targetPercent: assets[i].targetPercent,
          targetValueAfterContribution: _roundMoney(targets[i]),
          additionalNeeded: _roundMoney(deficits[i]),
          allocatedAmount: allocations[i],
          projectedPostContributionValue: postVal,
          projectedPostContributionPercent: postPct,
        ),
      );
    }

    return ContributionAllocationResult(
      currentPortfolioTotal: currentTotal,
      newInvestmentAmount: contribution,
      newPortfolioTotal: newTotal,
      totalAllocated: totalAllocated,
      unallocatedSurplus: surplus,
      allocations: rows,
    );
  }

  static double _roundMoney(double value) => (value * 100.0).round() / 100.0;
}
