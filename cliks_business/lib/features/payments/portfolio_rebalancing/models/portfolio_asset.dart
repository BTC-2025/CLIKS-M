enum RebalanceAction { buy, sell, hold }

enum RebalanceToleranceStatus { aligned, withinTolerance, rebalancingNeeded }

class PortfolioAsset {
  final String id;
  final String name;
  final double currentValue;
  final double targetPercent;

  const PortfolioAsset({
    required this.id,
    required this.name,
    required this.currentValue,
    required this.targetPercent,
  });

  PortfolioAsset copyWith({
    String? id,
    String? name,
    double? currentValue,
    double? targetPercent,
  }) {
    return PortfolioAsset(
      id: id ?? this.id,
      name: name ?? this.name,
      currentValue: currentValue ?? this.currentValue,
      targetPercent: targetPercent ?? this.targetPercent,
    );
  }
}
