import 'retirement_planner_inputs.dart';

class RetirementYearRow {
  final int age;
  final int yearNumber;
  final String yearLabel;
  final double monthlyContribution;
  final double annualContribution;
  final double totalInvested;
  final double existingSavingsValue;
  final double contributionsValue;
  final double estimatedWealth;
  final double inflationAdjustedWealth;

  const RetirementYearRow({
    required this.age,
    required this.yearNumber,
    required this.yearLabel,
    required this.monthlyContribution,
    required this.annualContribution,
    required this.totalInvested,
    required this.existingSavingsValue,
    required this.contributionsValue,
    required this.estimatedWealth,
    required this.inflationAdjustedWealth,
  });
}

class RetirementScenarioResult {
  final String name;
  final double annualReturnPercent;
  final double projectedCorpus;
  final double inflationAdjustedCorpus;
  final double estimatedGrowth;
  final double monthlyRetirementIncome;
  final double monthlyIncomeTodayMoney;

  const RetirementScenarioResult({
    required this.name,
    required this.annualReturnPercent,
    required this.projectedCorpus,
    required this.inflationAdjustedCorpus,
    required this.estimatedGrowth,
    required this.monthlyRetirementIncome,
    required this.monthlyIncomeTodayMoney,
  });
}

class RetirementProjectionResult {
  final RetirementPlannerInputs inputs;
  final int yearsUntilRetirement;
  final int totalInvestmentMonths;
  final double effectiveMonthlyReturn;

  final double futureValueOfExistingSavings;
  final double futureValueOfMonthlyContributions;
  final double projectedCorpus;
  final double totalAmountInvested;
  final double futureMonthlyContributionsTotal;
  final double estimatedInvestmentGrowth;
  final double inflationAdjustedCorpus;
  final double realAnnualReturnPercent;

  final double estimatedAnnualRetirementIncome;
  final double estimatedMonthlyRetirementIncome;
  final double monthlyIncomeInTodayMoney;

  final List<RetirementYearRow> yearRows;
  final List<RetirementScenarioResult> scenarios;

  const RetirementProjectionResult({
    required this.inputs,
    required this.yearsUntilRetirement,
    required this.totalInvestmentMonths,
    required this.effectiveMonthlyReturn,
    required this.futureValueOfExistingSavings,
    required this.futureValueOfMonthlyContributions,
    required this.projectedCorpus,
    required this.totalAmountInvested,
    required this.futureMonthlyContributionsTotal,
    required this.estimatedInvestmentGrowth,
    required this.inflationAdjustedCorpus,
    required this.realAnnualReturnPercent,
    required this.estimatedAnnualRetirementIncome,
    required this.estimatedMonthlyRetirementIncome,
    required this.monthlyIncomeInTodayMoney,
    required this.yearRows,
    required this.scenarios,
  });
}
