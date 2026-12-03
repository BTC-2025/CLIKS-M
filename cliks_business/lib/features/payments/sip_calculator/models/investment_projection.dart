class InvestmentYearProjection {
  final int year;
  final String yearLabel;
  final double monthlySip;
  final double annualContribution;
  final double initialInvestment;
  final double cumulativeInvested;
  final double estimatedPortfolioValue;
  final double estimatedReturns;

  const InvestmentYearProjection({
    required this.year,
    required this.yearLabel,
    required this.monthlySip,
    required this.annualContribution,
    required this.initialInvestment,
    required this.cumulativeInvested,
    required this.estimatedPortfolioValue,
    required this.estimatedReturns,
  });
}

class ReturnScenarioResult {
  final String name;
  final double annualReturnPercent;
  final double maturityAmount;
  final double totalInvested;
  final double estimatedReturns;

  const ReturnScenarioResult({
    required this.name,
    required this.annualReturnPercent,
    required this.maturityAmount,
    required this.totalInvested,
    required this.estimatedReturns,
  });
}
