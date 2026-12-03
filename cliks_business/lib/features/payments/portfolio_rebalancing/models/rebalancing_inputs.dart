import 'portfolio_asset.dart';

class RawPortfolioAssetEntry {
  final String id;
  final String nameRaw;
  final String currentValueRaw;
  final String targetPercentRaw;

  const RawPortfolioAssetEntry({
    required this.id,
    required this.nameRaw,
    required this.currentValueRaw,
    required this.targetPercentRaw,
  });
}

class RebalancingInputs {
  static const double defaultToleranceBandPp = 0.0;

  final List<PortfolioAsset> assets;
  final double toleranceBandPp;
  final double newInvestmentAmount;

  const RebalancingInputs({
    required this.assets,
    this.toleranceBandPp = defaultToleranceBandPp,
    this.newInvestmentAmount = 0.0,
  });
}

enum TargetAllocationStatusKind { complete, belowTarget, aboveTarget }

class TargetAllocationSummary {
  final double totalTargetPercent;
  final TargetAllocationStatusKind statusKind;
  final double remainingOrExcessPercent;

  const TargetAllocationSummary({
    required this.totalTargetPercent,
    required this.statusKind,
    required this.remainingOrExcessPercent,
  });

  bool get isValidTotal => statusKind == TargetAllocationStatusKind.complete;
}

class RebalancingValidationOutcome {
  final bool isValid;
  final Map<String, String> assetNameErrors;
  final Map<String, String> assetValueErrors;
  final Map<String, String> assetTargetErrors;
  final String? portfolioLevelError;
  final String? toleranceError;
  final String? newInvestmentError;
  final TargetAllocationSummary targetSummary;
  final RebalancingInputs? validatedInputs;

  const RebalancingValidationOutcome({
    required this.isValid,
    required this.assetNameErrors,
    required this.assetValueErrors,
    required this.assetTargetErrors,
    this.portfolioLevelError,
    this.toleranceError,
    this.newInvestmentError,
    required this.targetSummary,
    this.validatedInputs,
  });
}
