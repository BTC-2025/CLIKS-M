import 'dart:math' as math;

import '../models/investment_projection.dart';
import '../models/sip_calculation_result.dart';
import '../models/sip_calculator_inputs.dart';

/// Pure frontend calculation engine for SIP investments (fixed & step-up).
///
/// Effective annual return convention:
/// `Monthly Return = (1 + Annual Return)^(1/12) - 1`.
class SipCalculationEngine {
  SipCalculationEngine._();

  static double effectiveMonthlyReturn(double annualReturnPercent) {
    if (annualReturnPercent <= 0.0) return 0.0;
    return math.pow(1.0 + annualReturnPercent / 100.0, 1.0 / 12.0).toDouble() -
        1.0;
  }

  /// Calculates full SIP projection identically across summary cards,
  /// charts, and yearly breakdown rows.
  static SipCalculationResult evaluate(
    SipCalculatorInputs inputs, {
    List<ReturnScenarioResult> scenarios = const [],
  }) {
    final years = math.max(1, inputs.investmentYears);
    final totalMonths = years * 12;
    final monthlyRate = effectiveMonthlyReturn(
      inputs.expectedAnnualReturnPercent,
    );
    final stepUpRate = inputs.annualStepUpPercent / 100.0;
    final isBeginning =
        inputs.contributionTiming == ContributionTiming.beginningOfMonth;

    double initialBalance = inputs.initialInvestment;
    double sipBalance = 0.0;
    double sipContribsTotal = 0.0;
    double cumulativeInvested = inputs.initialInvestment;
    double currentMonthlySip = inputs.monthlySip;
    double finalYearMonthlySip = inputs.monthlySip;

    final rows = <InvestmentYearProjection>[
      InvestmentYearProjection(
        year: 0,
        yearLabel: 'Start',
        monthlySip: inputs.monthlySip,
        annualContribution: 0.0,
        initialInvestment: inputs.initialInvestment,
        cumulativeInvested: inputs.initialInvestment,
        estimatedPortfolioValue: inputs.initialInvestment,
        estimatedReturns: 0.0,
      ),
    ];

    double annualContrib = 0.0;

    for (int m = 1; m <= totalMonths; m++) {
      if (isBeginning) {
        // Contribution made at beginning of month compounds through month m.
        if (monthlyRate != 0.0) {
          initialBalance = initialBalance * (1.0 + monthlyRate);
          sipBalance = (sipBalance + currentMonthlySip) * (1.0 + monthlyRate);
        } else {
          sipBalance += currentMonthlySip;
        }
      } else {
        // End of month: prior balance compounds, then month m deposit enters.
        if (monthlyRate != 0.0) {
          initialBalance = initialBalance * (1.0 + monthlyRate);
          sipBalance = sipBalance * (1.0 + monthlyRate) + currentMonthlySip;
        } else {
          sipBalance += currentMonthlySip;
        }
      }

      sipContribsTotal += currentMonthlySip;
      cumulativeInvested += currentMonthlySip;
      annualContrib += currentMonthlySip;
      finalYearMonthlySip = currentMonthlySip;

      if (m % 12 == 0) {
        final yearNum = m ~/ 12;
        final totalVal = initialBalance + sipBalance;
        rows.add(
          InvestmentYearProjection(
            year: yearNum,
            yearLabel: 'Yr $yearNum',
            monthlySip: currentMonthlySip,
            annualContribution: annualContrib,
            initialInvestment: inputs.initialInvestment,
            cumulativeInvested: cumulativeInvested,
            estimatedPortfolioValue: totalVal,
            estimatedReturns: totalVal - cumulativeInvested,
          ),
        );
        annualContrib = 0.0;

        if (stepUpRate > 0.0 && m < totalMonths) {
          currentMonthlySip = currentMonthlySip * (1.0 + stepUpRate);
        }
      }
    }

    final maturityAmount = initialBalance + sipBalance;
    final estimatedReturns = maturityAmount - cumulativeInvested;

    double? inflationAdjusted;
    if (inputs.showInflationAdjusted) {
      final infFactor = math
          .pow(1.0 + inputs.assumedInflationPercent / 100.0, years)
          .toDouble();
      inflationAdjusted = infFactor > 0
          ? maturityAmount / infFactor
          : maturityAmount;
    }

    return SipCalculationResult(
      inputs: inputs,
      totalMonths: totalMonths,
      effectiveMonthlyReturn: monthlyRate,
      startingMonthlySip: inputs.monthlySip,
      finalYearMonthlySip: finalYearMonthlySip,
      sipContributionsTotal: sipContribsTotal,
      totalInvestedAmount: cumulativeInvested,
      sipFutureValue: sipBalance,
      initialInvestmentFutureValue: initialBalance,
      maturityAmount: maturityAmount,
      estimatedReturns: estimatedReturns,
      inflationAdjustedMaturityAmount: inflationAdjusted,
      yearProjections: rows,
      scenarios: scenarios,
    );
  }
}
