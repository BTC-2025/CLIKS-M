import 'investment_projection.dart';
import 'sip_calculator_inputs.dart';

class SipCalculationResult {
  final SipCalculatorInputs inputs;
  final int totalMonths;
  final double effectiveMonthlyReturn;

  final double startingMonthlySip;
  final double finalYearMonthlySip;
  final double sipContributionsTotal;
  final double totalInvestedAmount;

  final double sipFutureValue;
  final double initialInvestmentFutureValue;
  final double maturityAmount;
  final double estimatedReturns;

  final double? inflationAdjustedMaturityAmount;

  final List<InvestmentYearProjection> yearProjections;
  final List<ReturnScenarioResult> scenarios;

  const SipCalculationResult({
    required this.inputs,
    required this.totalMonths,
    required this.effectiveMonthlyReturn,
    required this.startingMonthlySip,
    required this.finalYearMonthlySip,
    required this.sipContributionsTotal,
    required this.totalInvestedAmount,
    required this.sipFutureValue,
    required this.initialInvestmentFutureValue,
    required this.maturityAmount,
    required this.estimatedReturns,
    required this.inflationAdjustedMaturityAmount,
    required this.yearProjections,
    required this.scenarios,
  });
}
