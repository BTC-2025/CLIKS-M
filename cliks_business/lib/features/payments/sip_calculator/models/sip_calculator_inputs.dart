enum SipCalculatorMode { sip, lumpSum }

enum ContributionTiming { endOfMonth, beginningOfMonth }

class SipCalculatorInputs {
  static const double defaultMonthlySip = 5000.0;
  static const double defaultSipInitialInvestment = 0.0;
  static const double defaultLumpSumInitialInvestment = 100000.0;
  static const int defaultInvestmentYears = 10;
  static const double defaultAnnualReturnPercent = 12.0;
  static const double defaultStepUpPercent = 0.0;
  static const ContributionTiming defaultTiming = ContributionTiming.endOfMonth;
  static const double defaultAssumedInflationPercent = 6.0;

  static const double defaultConservativeReturn = 8.0;
  static const double defaultModerateReturn = 12.0;
  static const double defaultOptimisticReturn = 15.0;

  final SipCalculatorMode mode;
  final double monthlySip;
  final double initialInvestment;
  final int investmentYears;
  final double expectedAnnualReturnPercent;
  final double annualStepUpPercent;
  final ContributionTiming contributionTiming;
  final bool showInflationAdjusted;
  final double assumedInflationPercent;

  const SipCalculatorInputs({
    this.mode = SipCalculatorMode.sip,
    this.monthlySip = defaultMonthlySip,
    this.initialInvestment = defaultSipInitialInvestment,
    this.investmentYears = defaultInvestmentYears,
    this.expectedAnnualReturnPercent = defaultAnnualReturnPercent,
    this.annualStepUpPercent = defaultStepUpPercent,
    this.contributionTiming = defaultTiming,
    this.showInflationAdjusted = false,
    this.assumedInflationPercent = defaultAssumedInflationPercent,
  });

  int get totalInvestmentMonths => investmentYears * 12;

  SipCalculatorInputs copyWith({
    SipCalculatorMode? mode,
    double? monthlySip,
    double? initialInvestment,
    int? investmentYears,
    double? expectedAnnualReturnPercent,
    double? annualStepUpPercent,
    ContributionTiming? contributionTiming,
    bool? showInflationAdjusted,
    double? assumedInflationPercent,
  }) {
    return SipCalculatorInputs(
      mode: mode ?? this.mode,
      monthlySip: monthlySip ?? this.monthlySip,
      initialInvestment: initialInvestment ?? this.initialInvestment,
      investmentYears: investmentYears ?? this.investmentYears,
      expectedAnnualReturnPercent:
          expectedAnnualReturnPercent ?? this.expectedAnnualReturnPercent,
      annualStepUpPercent: annualStepUpPercent ?? this.annualStepUpPercent,
      contributionTiming: contributionTiming ?? this.contributionTiming,
      showInflationAdjusted:
          showInflationAdjusted ?? this.showInflationAdjusted,
      assumedInflationPercent:
          assumedInflationPercent ?? this.assumedInflationPercent,
    );
  }
}

class SipValidationOutcome {
  final bool isValid;
  final Map<String, String> fieldErrors;
  final SipCalculatorInputs? validatedInputs;

  const SipValidationOutcome({
    required this.isValid,
    required this.fieldErrors,
    this.validatedInputs,
  });
}

class SipScenarioValidationOutcome {
  final bool isValid;
  final Map<int, String> errors;
  final List<double> validatedRates;

  const SipScenarioValidationOutcome({
    required this.isValid,
    required this.errors,
    this.validatedRates = const [],
  });
}
