/// Validated local planning assumptions for the Retirement & Future Wealth Planner.
class RetirementPlannerInputs {
  static const int defaultCurrentAge = 25;
  static const int defaultRetirementAge = 60;
  static const double defaultCurrentSavings = 0.0;
  static const double defaultMonthlyContribution = 5000.0;
  static const double defaultAnnualContributionIncreasePercent = 0.0;
  static const double defaultExpectedAnnualReturnPercent = 10.0;
  static const double defaultExpectedAnnualInflationPercent = 6.0;
  static const double defaultAnnualWithdrawalRatePercent = 4.0;

  static const double defaultConservativeReturn = 6.0;
  static const double defaultModerateReturn = 10.0;
  static const double defaultOptimisticReturn = 12.0;

  final int currentAge;
  final int retirementAge;
  final double currentSavings;
  final double monthlyContribution;
  final double annualContributionIncreasePercent;
  final double expectedAnnualReturnPercent;
  final double expectedAnnualInflationPercent;
  final double annualWithdrawalRatePercent;

  const RetirementPlannerInputs({
    this.currentAge = defaultCurrentAge,
    this.retirementAge = defaultRetirementAge,
    this.currentSavings = defaultCurrentSavings,
    this.monthlyContribution = defaultMonthlyContribution,
    this.annualContributionIncreasePercent =
        defaultAnnualContributionIncreasePercent,
    this.expectedAnnualReturnPercent = defaultExpectedAnnualReturnPercent,
    this.expectedAnnualInflationPercent = defaultExpectedAnnualInflationPercent,
    this.annualWithdrawalRatePercent = defaultAnnualWithdrawalRatePercent,
  });

  int get yearsUntilRetirement => retirementAge - currentAge;

  RetirementPlannerInputs copyWith({
    int? currentAge,
    int? retirementAge,
    double? currentSavings,
    double? monthlyContribution,
    double? annualContributionIncreasePercent,
    double? expectedAnnualReturnPercent,
    double? expectedAnnualInflationPercent,
    double? annualWithdrawalRatePercent,
  }) {
    return RetirementPlannerInputs(
      currentAge: currentAge ?? this.currentAge,
      retirementAge: retirementAge ?? this.retirementAge,
      currentSavings: currentSavings ?? this.currentSavings,
      monthlyContribution: monthlyContribution ?? this.monthlyContribution,
      annualContributionIncreasePercent:
          annualContributionIncreasePercent ??
          this.annualContributionIncreasePercent,
      expectedAnnualReturnPercent:
          expectedAnnualReturnPercent ?? this.expectedAnnualReturnPercent,
      expectedAnnualInflationPercent:
          expectedAnnualInflationPercent ?? this.expectedAnnualInflationPercent,
      annualWithdrawalRatePercent:
          annualWithdrawalRatePercent ?? this.annualWithdrawalRatePercent,
    );
  }
}

class RetirementValidationOutcome {
  final bool isValid;
  final Map<String, String> fieldErrors;
  final RetirementPlannerInputs? validatedInputs;

  const RetirementValidationOutcome({
    required this.isValid,
    required this.fieldErrors,
    this.validatedInputs,
  });
}

class RetirementScenarioValidationOutcome {
  final bool isValid;
  final Map<int, String> errors;
  final List<double> validatedRates;

  const RetirementScenarioValidationOutcome({
    required this.isValid,
    required this.errors,
    this.validatedRates = const [],
  });
}
