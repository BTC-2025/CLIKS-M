import 'dart:math' as math;

import '../models/investment_projection.dart';
import '../models/sip_calculation_result.dart';
import '../models/sip_calculator_inputs.dart';
import 'sip_calculation_engine.dart';

/// Pure frontend calculation engine for one-time lump-sum compound interest.
///
/// Uses the same effective monthly rate `(1 + Annual Return)^(1/12) - 1`
/// convention as [SipCalculationEngine] for consistency across modes.
class LumpSumCalculationEngine {
  LumpSumCalculationEngine._();

  static SipCalculationResult evaluate(
    SipCalculatorInputs inputs, {
    List<ReturnScenarioResult> scenarios = const [],
  }) {
    final years = math.max(1, inputs.investmentYears);
    final totalMonths = years * 12;
    final monthlyRate = SipCalculationEngine.effectiveMonthlyReturn(
      inputs.expectedAnnualReturnPercent,
    );
    final principal = inputs.initialInvestment;

    final rows = <InvestmentYearProjection>[
      InvestmentYearProjection(
        year: 0,
        yearLabel: 'Start',
        monthlySip: 0.0,
        annualContribution: 0.0,
        initialInvestment: principal,
        cumulativeInvested: principal,
        estimatedPortfolioValue: principal,
        estimatedReturns: 0.0,
      ),
    ];

    for (int y = 1; y <= years; y++) {
      final monthsElapsed = y * 12;
      final valueAtYear = monthlyRate == 0.0
          ? principal
          : principal * math.pow(1.0 + monthlyRate, monthsElapsed).toDouble();
      rows.add(
        InvestmentYearProjection(
          year: y,
          yearLabel: 'Yr $y',
          monthlySip: 0.0,
          annualContribution: 0.0,
          initialInvestment: principal,
          cumulativeInvested: principal,
          estimatedPortfolioValue: valueAtYear,
          estimatedReturns: valueAtYear - principal,
        ),
      );
    }

    final futureValue = rows.last.estimatedPortfolioValue;
    final estimatedReturns = futureValue - principal;

    double? inflationAdjusted;
    if (inputs.showInflationAdjusted) {
      final infFactor = math
          .pow(1.0 + inputs.assumedInflationPercent / 100.0, years)
          .toDouble();
      inflationAdjusted = infFactor > 0 ? futureValue / infFactor : futureValue;
    }

    return SipCalculationResult(
      inputs: inputs,
      totalMonths: totalMonths,
      effectiveMonthlyReturn: monthlyRate,
      startingMonthlySip: 0.0,
      finalYearMonthlySip: 0.0,
      sipContributionsTotal: 0.0,
      totalInvestedAmount: principal,
      sipFutureValue: 0.0,
      initialInvestmentFutureValue: futureValue,
      maturityAmount: futureValue,
      estimatedReturns: estimatedReturns,
      inflationAdjustedMaturityAmount: inflationAdjusted,
      yearProjections: rows,
      scenarios: scenarios,
    );
  }
}
