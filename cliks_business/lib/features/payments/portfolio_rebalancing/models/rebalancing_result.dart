import 'portfolio_asset.dart';

class AssetRebalancingResult {
  final String assetId;
  final String assetName;
  final double currentValue;
  final double currentAllocationPercent;
  final double targetPercent;
  final double targetValue;
  final double allocationDifferencePp;
  final double valueDifference;
  final double requiredAdjustment;
  final double rebalancingPercentOfPortfolio;
  final double projectedValueAfterRebalancing;
  final RebalanceAction exactMathAction;
  final RebalanceAction toleranceAction;
  final RebalanceToleranceStatus toleranceStatus;

  const AssetRebalancingResult({
    required this.assetId,
    required this.assetName,
    required this.currentValue,
    required this.currentAllocationPercent,
    required this.targetPercent,
    required this.targetValue,
    required this.allocationDifferencePp,
    required this.valueDifference,
    required this.requiredAdjustment,
    required this.rebalancingPercentOfPortfolio,
    required this.projectedValueAfterRebalancing,
    required this.exactMathAction,
    required this.toleranceAction,
    required this.toleranceStatus,
  });
}

class RebalancingResult {
  final double totalPortfolioValue;
  final double toleranceBandPp;
  final double totalBuyAmount;
  final double totalSellAmount;
  final double netRebalancingDifference;
  final int assetsOutsideTargetCount;
  final int assetsOutsideToleranceCount;
  final AssetRebalancingResult? largestDriftAsset;
  final List<AssetRebalancingResult> assetResults;
  final List<String> insights;

  bool get hasPositivePortfolio => totalPortfolioValue > 0.005;
  bool get isPortfolioBalanced =>
      hasPositivePortfolio && assetsOutsideTargetCount == 0;

  const RebalancingResult({
    required this.totalPortfolioValue,
    required this.toleranceBandPp,
    required this.totalBuyAmount,
    required this.totalSellAmount,
    required this.netRebalancingDifference,
    required this.assetsOutsideTargetCount,
    required this.assetsOutsideToleranceCount,
    required this.largestDriftAsset,
    required this.assetResults,
    required this.insights,
  });
}

class ContributionAssetAllocation {
  final String assetId;
  final String assetName;
  final double currentValue;
  final double targetPercent;
  final double targetValueAfterContribution;
  final double additionalNeeded;
  final double allocatedAmount;
  final double projectedPostContributionValue;
  final double projectedPostContributionPercent;

  const ContributionAssetAllocation({
    required this.assetId,
    required this.assetName,
    required this.currentValue,
    required this.targetPercent,
    required this.targetValueAfterContribution,
    required this.additionalNeeded,
    required this.allocatedAmount,
    required this.projectedPostContributionValue,
    required this.projectedPostContributionPercent,
  });
}

class ContributionAllocationResult {
  final double currentPortfolioTotal;
  final double newInvestmentAmount;
  final double newPortfolioTotal;
  final double totalAllocated;
  final double unallocatedSurplus;
  final List<ContributionAssetAllocation> allocations;

  const ContributionAllocationResult({
    required this.currentPortfolioTotal,
    required this.newInvestmentAmount,
    required this.newPortfolioTotal,
    required this.totalAllocated,
    required this.unallocatedSurplus,
    required this.allocations,
  });
}
