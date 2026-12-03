import 'dart:math' as math;

import '../../../dashboard/analytics/dashboard_analytics_aggregator.dart'
    show formatCompactInr, formatInrCurrency;
import '../../logic/financial_simulator_calculator.dart'
    show FinancialSimulatorCalculator;
import '../models/retirement_planner_inputs.dart';
import '../models/retirement_projection_result.dart';

/// Pure frontend retirement calculation engine & field validator.
///
/// Zero backend APIs, zero network calls, zero persistent state.
class RetirementCalculator {
  RetirementCalculator._();

  static const int minAge = 18;
  static const int maxAge = 100;
  static const double maxMoneyInput = 100000000000.0; // ₹10,000 Cr
  static const double maxContributionIncreasePercent = 30.0;
  static const double maxReturnPercent = 20.0;
  static const double maxInflationPercent = 20.0;
  static const double minWithdrawalRatePercent = 1.0;
  static const double maxWithdrawalRatePercent = 10.0;
  static const double maxSupportedProjectedWealth = 1e15;

  static double? parseNonNegativeNumber(String raw) =>
      FinancialSimulatorCalculator.parseStrictNonNegativeNumber(raw);

  static int? parsePositiveInt(String raw) =>
      FinancialSimulatorCalculator.parseStrictPositiveInt(raw);

  static String formatInr(double amount) => formatInrCurrency(amount);

  static String formatCompact(double amount) => formatCompactInr(amount);

  /// Formats headline corpus cleanly using Indian Crore/Lakh wording for large values
  /// while keeping smaller amounts in exact Indian rupee grouping.
  static String formatCorpusHeadline(double amount) {
    if (amount.isNaN || amount.isInfinite) return '₹0';
    final absVal = amount.abs();
    final sign = amount < -0.5 ? '-' : '';
    if (absVal >= 10000000) {
      final cr = absVal / 10000000;
      final decimals = cr >= 100 ? 0 : (cr >= 10 ? 1 : 2);
      final str = _trimTrailingZeros(cr.toStringAsFixed(decimals));
      return '$sign₹$str Crore';
    }
    if (absVal >= 100000) {
      final lk = absVal / 100000;
      final decimals = lk >= 10 ? 1 : 2;
      final str = _trimTrailingZeros(lk.toStringAsFixed(decimals));
      return '$sign₹$str Lakh';
    }
    return formatInrCurrency(amount);
  }

  static String _trimTrailingZeros(String formatted) {
    if (!formatted.contains('.')) return formatted;
    return formatted.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  /// Validates all primary inputs cleanly before calculation.
  static RetirementValidationOutcome validateRawInputs({
    required String currentAgeRaw,
    required String retirementAgeRaw,
    required String currentSavingsRaw,
    required String monthlyContributionRaw,
    required String annualIncreaseRaw,
    required String expectedReturnRaw,
    required String inflationRaw,
    required String withdrawalRateRaw,
  }) {
    final errors = <String, String>{};

    final currentAge = _validateAge(
      raw: currentAgeRaw,
      key: 'currentAge',
      label: 'Current age',
      errors: errors,
    );
    final retirementAge = _validateAge(
      raw: retirementAgeRaw,
      key: 'retirementAge',
      label: 'Retirement age',
      errors: errors,
    );

    if (currentAge != null &&
        retirementAge != null &&
        retirementAge <= currentAge) {
      errors['retirementAge'] =
          'Retirement age must be greater than current age ($currentAge).';
    }

    final currentSavings = _validateMoney(
      raw: currentSavingsRaw,
      key: 'currentSavings',
      label: 'Current retirement savings',
      errors: errors,
    );
    final monthlyContribution = _validateMoney(
      raw: monthlyContributionRaw,
      key: 'monthlyContribution',
      label: 'Monthly investment contribution',
      errors: errors,
    );

    final annualIncrease = _validatePercentRange(
      raw: annualIncreaseRaw,
      key: 'annualContributionIncrease',
      label: 'Annual contribution increase',
      min: 0.0,
      max: maxContributionIncreasePercent,
      errors: errors,
    );
    final expectedReturn = _validatePercentRange(
      raw: expectedReturnRaw,
      key: 'expectedReturn',
      label: 'Expected annual return',
      min: 0.0,
      max: maxReturnPercent,
      errors: errors,
    );
    final inflation = _validatePercentRange(
      raw: inflationRaw,
      key: 'inflation',
      label: 'Expected annual inflation',
      min: 0.0,
      max: maxInflationPercent,
      errors: errors,
    );
    final withdrawalRate = _validatePercentRange(
      raw: withdrawalRateRaw,
      key: 'withdrawalRate',
      label: 'Annual withdrawal rate',
      min: minWithdrawalRatePercent,
      max: maxWithdrawalRatePercent,
      errors: errors,
    );

    if (errors.isNotEmpty) {
      return RetirementValidationOutcome(isValid: false, fieldErrors: errors);
    }

    final candidate = RetirementPlannerInputs(
      currentAge: currentAge!,
      retirementAge: retirementAge!,
      currentSavings: currentSavings!,
      monthlyContribution: monthlyContribution!,
      annualContributionIncreasePercent: annualIncrease!,
      expectedAnnualReturnPercent: expectedReturn!,
      expectedAnnualInflationPercent: inflation!,
      annualWithdrawalRatePercent: withdrawalRate!,
    );

    // Overflow & finiteness guard on candidate inputs
    final probe = evaluate(candidate, scenarioRates: const []);
    if (probe.projectedCorpus.isNaN ||
        probe.projectedCorpus.isInfinite ||
        probe.projectedCorpus > maxSupportedProjectedWealth) {
      return const RetirementValidationOutcome(
        isValid: false,
        fieldErrors: {
          'monthlyContribution':
              'Projected wealth exceeds supported display limits. Reduce amounts or horizon.',
        },
      );
    }

    return RetirementValidationOutcome(
      isValid: true,
      fieldErrors: const {},
      validatedInputs: candidate,
    );
  }

  /// Validates the three editable scenario return assumptions (0% to 20%).
  static RetirementScenarioValidationOutcome validateScenarioRates(
    List<String> rawRates,
  ) {
    final errors = <int, String>{};
    final parsedRates = <double>[];

    for (int i = 0; i < rawRates.length; i++) {
      final trimmed = rawRates[i].trim();
      if (trimmed.isEmpty) {
        errors[i] = 'Required (0% – 20%)';
        parsedRates.add(0.0);
        continue;
      }
      final val = parseNonNegativeNumber(trimmed);
      if (val == null) {
        errors[i] = 'Invalid rate';
        parsedRates.add(0.0);
      } else if (val > maxReturnPercent) {
        errors[i] = 'Max 20%';
        parsedRates.add(0.0);
      } else {
        parsedRates.add(val);
      }
    }

    if (errors.isNotEmpty) {
      return RetirementScenarioValidationOutcome(
        isValid: false,
        errors: errors,
      );
    }
    return RetirementScenarioValidationOutcome(
      isValid: true,
      errors: const {},
      validatedRates: parsedRates,
    );
  }

  /// Converts effective annual return (%) to effective monthly return decimal:
  /// Monthly Return = (1 + Annual Return)^(1/12) - 1
  static double effectiveMonthlyReturn(double annualReturnPercent) {
    if (annualReturnPercent <= 0) return 0.0;
    final annualDecimal = annualReturnPercent / 100.0;
    return math.pow(1.0 + annualDecimal, 1.0 / 12.0).toDouble() - 1.0;
  }

  /// Core deterministic calculation using consistent month-by-month compounding
  /// and annual step-up schedule across summary cards, charts, yearly table,
  /// and scenario comparison.
  static RetirementProjectionResult evaluate(
    RetirementPlannerInputs inputs, {
    List<double> scenarioRates = const [
      RetirementPlannerInputs.defaultConservativeReturn,
      RetirementPlannerInputs.defaultModerateReturn,
      RetirementPlannerInputs.defaultOptimisticReturn,
    ],
  }) {
    final years = math.max(1, inputs.yearsUntilRetirement);
    final totalMonths = years * 12;
    final monthlyRate = effectiveMonthlyReturn(
      inputs.expectedAnnualReturnPercent,
    );
    final inflationDecimal = inputs.expectedAnnualInflationPercent / 100.0;
    final increaseDecimal = inputs.annualContributionIncreasePercent / 100.0;
    final withdrawalDecimal = inputs.annualWithdrawalRatePercent / 100.0;

    double existingValue = inputs.currentSavings;
    double contributionsValue = 0.0;
    double totalInvested = inputs.currentSavings;
    double futureContribPrincipal = 0.0;
    double currentMonthly = inputs.monthlyContribution;

    final rows = <RetirementYearRow>[
      RetirementYearRow(
        age: inputs.currentAge,
        yearNumber: 0,
        yearLabel: 'Today',
        monthlyContribution: inputs.monthlyContribution,
        annualContribution: 0.0,
        totalInvested: inputs.currentSavings,
        existingSavingsValue: inputs.currentSavings,
        contributionsValue: 0.0,
        estimatedWealth: inputs.currentSavings,
        inflationAdjustedWealth: inputs.currentSavings,
      ),
    ];

    double annualContributionThisYear = 0.0;

    for (int m = 1; m <= totalMonths; m++) {
      // 1. Compound current balances over month m
      if (monthlyRate != 0.0) {
        existingValue = existingValue * (1.0 + monthlyRate);
        contributionsValue = contributionsValue * (1.0 + monthlyRate);
      }

      // 2. Deposit end-of-month contribution
      contributionsValue += currentMonthly;
      totalInvested += currentMonthly;
      futureContribPrincipal += currentMonthly;
      annualContributionThisYear += currentMonthly;

      // Snapshot at every completed 12-month year
      if (m % 12 == 0) {
        final yearNum = m ~/ 12;
        final totalWealth = existingValue + contributionsValue;
        final inflationFactor = math
            .pow(1.0 + inflationDecimal, yearNum)
            .toDouble();
        final realWealth = inflationFactor > 0
            ? totalWealth / inflationFactor
            : totalWealth;

        rows.add(
          RetirementYearRow(
            age: inputs.currentAge + yearNum,
            yearNumber: yearNum,
            yearLabel: 'Yr $yearNum',
            monthlyContribution: currentMonthly,
            annualContribution: annualContributionThisYear,
            totalInvested: totalInvested,
            existingSavingsValue: existingValue,
            contributionsValue: contributionsValue,
            estimatedWealth: totalWealth,
            inflationAdjustedWealth: realWealth,
          ),
        );

        annualContributionThisYear = 0.0;

        // 3. Step up monthly contribution after every completed 12-month period
        if (increaseDecimal > 0.0) {
          currentMonthly = currentMonthly * (1.0 + increaseDecimal);
        }
      }
    }

    // Closed-form cross-check note: when annualContributionIncreasePercent == 0,
    // existingValue + contributionsValue matches FV_existing + FV_annuity_end
    // exactly. Using the unified month-by-month simulation guarantees identical
    // numbers across Summary Cards, Charts, and Year-by-Year Journey Table.
    final projectedCorpus = existingValue + contributionsValue;
    final estimatedGrowth = projectedCorpus - totalInvested;

    final totalInflationFactor = math
        .pow(1.0 + inflationDecimal, years)
        .toDouble();
    final inflationAdjustedCorpus = totalInflationFactor > 0
        ? projectedCorpus / totalInflationFactor
        : projectedCorpus;

    final annualReturnDecimal = inputs.expectedAnnualReturnPercent / 100.0;
    final realAnnualReturnPercent =
        (((1.0 + annualReturnDecimal) / (1.0 + inflationDecimal)) - 1.0) *
        100.0;

    final annualIncome = projectedCorpus * withdrawalDecimal;
    final monthlyIncome = annualIncome / 12.0;
    final monthlyIncomeToday = totalInflationFactor > 0
        ? monthlyIncome / totalInflationFactor
        : monthlyIncome;

    final scenarioNames = ['Conservative', 'Moderate', 'Optimistic'];
    final scenarios = <RetirementScenarioResult>[];
    for (int i = 0; i < scenarioRates.length; i++) {
      final rate = scenarioRates[i];
      final res = evaluate(
        inputs.copyWith(expectedAnnualReturnPercent: rate),
        scenarioRates: const [],
      );
      scenarios.add(
        RetirementScenarioResult(
          name: i < scenarioNames.length
              ? scenarioNames[i]
              : 'Scenario ${i + 1}',
          annualReturnPercent: rate,
          projectedCorpus: res.projectedCorpus,
          inflationAdjustedCorpus: res.inflationAdjustedCorpus,
          estimatedGrowth: res.estimatedInvestmentGrowth,
          monthlyRetirementIncome: res.estimatedMonthlyRetirementIncome,
          monthlyIncomeTodayMoney: res.monthlyIncomeInTodayMoney,
        ),
      );
    }

    return RetirementProjectionResult(
      inputs: inputs,
      yearsUntilRetirement: years,
      totalInvestmentMonths: totalMonths,
      effectiveMonthlyReturn: monthlyRate,
      futureValueOfExistingSavings: existingValue,
      futureValueOfMonthlyContributions: contributionsValue,
      projectedCorpus: projectedCorpus,
      totalAmountInvested: totalInvested,
      futureMonthlyContributionsTotal: futureContribPrincipal,
      estimatedInvestmentGrowth: estimatedGrowth,
      inflationAdjustedCorpus: inflationAdjustedCorpus,
      realAnnualReturnPercent: realAnnualReturnPercent,
      estimatedAnnualRetirementIncome: annualIncome,
      estimatedMonthlyRetirementIncome: monthlyIncome,
      monthlyIncomeInTodayMoney: monthlyIncomeToday,
      yearRows: rows,
      scenarios: scenarios,
    );
  }

  static int? _validateAge({
    required String raw,
    required String key,
    required String label,
    required Map<String, String> errors,
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      errors[key] = '$label is required.';
      return null;
    }
    final parsed = parsePositiveInt(trimmed);
    if (parsed == null) {
      errors[key] = '$label must be a whole number.';
      return null;
    }
    if (parsed < minAge || parsed > maxAge) {
      errors[key] = '$label must be between $minAge and $maxAge.';
      return null;
    }
    return parsed;
  }

  static double? _validateMoney({
    required String raw,
    required String key,
    required String label,
    required Map<String, String> errors,
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      errors[key] = '$label is required (enter 0 if none).';
      return null;
    }
    final parsed = parseNonNegativeNumber(trimmed);
    if (parsed == null) {
      errors[key] = '$label must be a valid number (0 or greater).';
      return null;
    }
    if (parsed > maxMoneyInput) {
      errors[key] = '$label exceeds supported calculation limit.';
      return null;
    }
    return parsed;
  }

  static double? _validatePercentRange({
    required String raw,
    required String key,
    required String label,
    required double min,
    required double max,
    required Map<String, String> errors,
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      errors[key] = '$label is required.';
      return null;
    }
    final parsed = parseNonNegativeNumber(trimmed);
    if (parsed == null) {
      errors[key] = 'Enter a valid percentage.';
      return null;
    }
    if (parsed < min || parsed > max) {
      errors[key] =
          '$label must be between ${min.toStringAsFixed(0)}% and ${max.toStringAsFixed(0)}%.';
      return null;
    }
    return parsed;
  }
}
