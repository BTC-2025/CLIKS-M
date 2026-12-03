import 'dart:math' as math;

import '../../dashboard/analytics/dashboard_analytics_aggregator.dart'
    show formatCompactInr, formatInrCurrency;
import 'financial_simulator_calculator.dart' show FinancialSimulatorCalculator;

enum InflationCalculatorMode { futureCost, purchasingPower, requiredSavings }

/// Pure local financial math engine and validator for the Inflation Impact Calculator.
///
/// Operates exclusively in memory with zero backend APIs, zero network calls,
/// zero AI/ML, and zero persistent storage.
class InflationImpactCalculator {
  InflationImpactCalculator._();

  static const double maxSupportedAmount =
      FinancialSimulatorCalculator.maxSupportedAmount;
  static const double maxInflationRate = 100.0;
  static const double maxReturnRate = 50.0;
  static const int maxYears = 100;
  static const double maxProjectedMagnitude = 1e14;

  static double? parseNonNegativeNumber(String raw) =>
      FinancialSimulatorCalculator.parseStrictNonNegativeNumber(raw);

  static int? parsePositiveInt(String raw) =>
      FinancialSimulatorCalculator.parseStrictPositiveInt(raw);

  /// Formats INR with Indian comma grouping, automatically rendering 2 decimal
  /// places when fractional paise exist (e.g. ₹1,00,000 or ₹1,33,822.56).
  static String formatInr(
    double amount, {
    bool? forceDecimals,
    bool showPositiveSign = false,
  }) {
    if (amount.isNaN || amount.isInfinite) return '₹0';
    final hasFraction = (amount - amount.roundToDouble()).abs() >= 0.005;
    final useDecimals = forceDecimals ?? hasFraction;
    return formatInrCurrency(
      amount,
      showDecimals: useDecimals,
      showPositiveSign: showPositiveSign,
    );
  }

  static String formatCompact(double amount) => formatCompactInr(amount);

  static String formatPercent(double percent, {int decimals = 1}) {
    if (percent.isNaN || percent.isInfinite) return '0.0%';
    return '${percent.toStringAsFixed(decimals)}%';
  }

  /// Validates raw text fields for the selected calculator mode.
  static InflationValidationOutcome validateRawInputs({
    required InflationCalculatorMode mode,
    required String amountRaw,
    required String inflationRateRaw,
    required String yearsRaw,
    String currentSavingsRaw = '',
    String expectedReturnRateRaw = '',
  }) {
    final errors = <String, String>{};

    final amountLabel = switch (mode) {
      InflationCalculatorMode.futureCost => 'Current price',
      InflationCalculatorMode.purchasingPower => 'Current amount',
      InflationCalculatorMode.requiredSavings => 'Current purchase goal',
    };

    final amount = _validateMoney(
      raw: amountRaw,
      key: 'amount',
      label: amountLabel,
      mustBePositive: true,
      errors: errors,
    );

    final inflationRate = _validatePercentage(
      raw: inflationRateRaw,
      key: 'inflationRate',
      label: 'Annual inflation rate',
      maxRate: maxInflationRate,
      required: true,
      errors: errors,
    );

    final yearsTrimmed = yearsRaw.trim();
    int? years;
    if (yearsTrimmed.isEmpty) {
      errors['years'] = 'Number of years is required.';
    } else {
      final parsedYears = parsePositiveInt(yearsTrimmed);
      if (parsedYears == null) {
        errors['years'] = 'Enter a whole number of years greater than 0.';
      } else if (parsedYears > maxYears) {
        errors['years'] = 'Maximum supported duration is $maxYears years.';
      } else {
        years = parsedYears;
      }
    }

    double currentSavings = 0.0;
    double? expectedReturnRate;

    if (mode == InflationCalculatorMode.requiredSavings) {
      final parsedSavings = _validateMoney(
        raw: currentSavingsRaw.trim().isEmpty ? '0' : currentSavingsRaw,
        key: 'currentSavings',
        label: 'Current savings',
        mustBePositive: false,
        errors: errors,
      );
      if (parsedSavings != null) {
        currentSavings = parsedSavings;
      }

      if (expectedReturnRateRaw.trim().isNotEmpty) {
        expectedReturnRate = _validatePercentage(
          raw: expectedReturnRateRaw,
          key: 'expectedReturnRate',
          label: 'Expected annual return rate',
          maxRate: maxReturnRate,
          required: false,
          errors: errors,
        );
      }
    }

    if (errors.isEmpty &&
        amount != null &&
        inflationRate != null &&
        years != null) {
      final growth = math.pow(1 + inflationRate / 100.0, years).toDouble();
      final projected = amount * growth;
      if (projected.isNaN ||
          projected.isInfinite ||
          projected > maxProjectedMagnitude) {
        errors['years'] =
            'Combined amount, inflation rate, and duration exceed supported range.';
      }
    }

    if (errors.isNotEmpty) {
      return InflationValidationOutcome(isValid: false, fieldErrors: errors);
    }

    return InflationValidationOutcome(
      isValid: true,
      fieldErrors: const {},
      validatedInput: InflationCalculationInput(
        mode: mode,
        currentAmount: amount!,
        annualInflationRate: inflationRate!,
        years: years!,
        currentSavings: currentSavings,
        expectedReturnRate: expectedReturnRate,
      ),
    );
  }

  /// Evaluates all metrics and year-by-year projections deterministically.
  static InflationCalculationResult evaluate(InflationCalculationInput input) {
    final r = input.annualInflationRate / 100.0;
    final compoundFactor = math.pow(1.0 + r, input.years).toDouble();

    final futureCost = _roundMoney(input.currentAmount * compoundFactor);
    final additionalRequired = _roundMoney(futureCost - input.currentAmount);
    final cumulativeInflationPercent = (compoundFactor - 1.0) * 100.0;
    final averageAnnualIncrease = input.years > 0
        ? _roundMoney(additionalRequired / input.years)
        : 0.0;

    final futurePurchasingPower = compoundFactor > 0
        ? _roundMoney(input.currentAmount / compoundFactor)
        : input.currentAmount;
    final purchasingPowerLost = _roundMoney(
      input.currentAmount - futurePurchasingPower,
    );
    final purchasingPowerReductionPercent = compoundFactor > 0
        ? (1.0 - (1.0 / compoundFactor)) * 100.0
        : 0.0;

    // Mode 3: Required Savings Target calculations
    final rawSavingsGap = _roundMoney(futureCost - input.currentSavings);
    final remainingSavingsRequirement = math.max(0.0, rawSavingsGap);
    final existingSavingsSurplus = math.max(0.0, -rawSavingsGap);

    final double? assumedReturn = input.expectedReturnRate;
    double? projectedSavingsAtHorizon;
    double? netGapAfterExpectedReturn;
    double? estimatedMonthlyContribution;

    if (input.mode == InflationCalculatorMode.requiredSavings &&
        assumedReturn != null) {
      final i = assumedReturn / 100.0;
      projectedSavingsAtHorizon = _roundMoney(
        input.currentSavings * math.pow(1.0 + i, input.years).toDouble(),
      );
      netGapAfterExpectedReturn = _roundMoney(
        futureCost - projectedSavingsAtHorizon,
      );

      final remainingTargetFromSip = math.max(0.0, netGapAfterExpectedReturn);
      if (remainingTargetFromSip <= 0) {
        estimatedMonthlyContribution = 0.0;
      } else {
        final totalMonths = input.years * 12;
        if (i == 0.0) {
          estimatedMonthlyContribution = _roundMoney(
            remainingTargetFromSip / totalMonths,
          );
        } else {
          // Standard Future Value of an Ordinary Annuity solved for monthly payment:
          // PMT = FutureGap * r_m / ((1 + r_m)^M - 1), where r_m = i / 12.
          final monthlyRate = i / 12.0;
          final annuityFactor =
              math.pow(1.0 + monthlyRate, totalMonths).toDouble() - 1.0;
          estimatedMonthlyContribution = annuityFactor > 0
              ? _roundMoney(
                  (remainingTargetFromSip * monthlyRate) / annuityFactor,
                )
              : _roundMoney(remainingTargetFromSip / totalMonths);
        }
      }
    }

    // Build exact year-by-year projection table from Today (Year 0) to Year N.
    final projections = <InflationYearProjection>[];
    double prevCost = input.currentAmount;
    final double returnRateDecimal = (assumedReturn ?? 0.0) / 100.0;

    for (int y = 0; y <= input.years; y++) {
      final factorY = math.pow(1.0 + r, y).toDouble();
      final costY = _roundMoney(input.currentAmount * factorY);
      final deltaY = y == 0 ? 0.0 : _roundMoney(costY - prevCost);
      prevCost = costY;

      final ppY = factorY > 0
          ? _roundMoney(input.currentAmount / factorY)
          : input.currentAmount;
      final ppLostY = _roundMoney(input.currentAmount - ppY);
      final cumInfY = (factorY - 1.0) * 100.0;
      final cumLossY = factorY > 0 ? (1.0 - (1.0 / factorY)) * 100.0 : 0.0;

      final savingsY = assumedReturn != null
          ? _roundMoney(
              input.currentSavings *
                  math.pow(1.0 + returnRateDecimal, y).toDouble(),
            )
          : _roundMoney(input.currentSavings);
      final gapY = math.max(0.0, _roundMoney(costY - savingsY));

      projections.add(
        InflationYearProjection(
          yearIndex: y,
          label: y == 0 ? 'Today' : 'Year $y',
          projectedCost: costY,
          annualCostIncrease: deltaY,
          cumulativeInflationPercent: cumInfY,
          purchasingPower: ppY,
          purchasingPowerLost: ppLostY,
          purchasingPowerReductionPercent: cumLossY,
          projectedSavings: savingsY,
          remainingTargetGap: gapY,
        ),
      );
    }

    return InflationCalculationResult(
      input: input,
      futureCost: futureCost,
      additionalAmountRequired: additionalRequired,
      cumulativeInflationPercent: cumulativeInflationPercent,
      averageAnnualIncrease: averageAnnualIncrease,
      futurePurchasingPower: futurePurchasingPower,
      purchasingPowerLost: purchasingPowerLost,
      purchasingPowerReductionPercent: purchasingPowerReductionPercent,
      rawSavingsGap: rawSavingsGap,
      remainingSavingsRequirement: remainingSavingsRequirement,
      existingSavingsSurplus: existingSavingsSurplus,
      projectedSavingsAtHorizon: projectedSavingsAtHorizon,
      netGapAfterExpectedReturn: netGapAfterExpectedReturn,
      estimatedMonthlyContribution: estimatedMonthlyContribution,
      yearlyProjections: projections,
    );
  }

  /// Validates manually entered comparison scenario rates (up to 3 scenarios).
  static InflationScenarioValidationOutcome validateAndCompareScenarios({
    required InflationCalculatorMode mode,
    required double currentAmount,
    required int years,
    required List<String> rawRates,
  }) {
    final errors = <int, String>{};
    final validEntries = <(int, double)>[];

    for (int i = 0; i < rawRates.length; i++) {
      final trimmed = rawRates[i].trim();
      if (trimmed.isEmpty) continue;
      final parsed = parseNonNegativeNumber(trimmed);
      if (parsed == null) {
        errors[i] = 'Enter a valid rate (0% – ${maxInflationRate.toInt()}%).';
      } else if (parsed > maxInflationRate) {
        errors[i] = 'Rate must be ${maxInflationRate.toInt()}% or less.';
      } else {
        final growth = math.pow(1.0 + parsed / 100.0, years).toDouble();
        if (growth.isNaN ||
            growth.isInfinite ||
            currentAmount * growth > maxProjectedMagnitude) {
          errors[i] = 'Rate overflows supported projection range.';
        } else {
          validEntries.add((i, parsed));
        }
      }
    }

    if (errors.isNotEmpty) {
      return InflationScenarioValidationOutcome(
        isValid: false,
        scenarioErrors: errors,
      );
    }

    if (validEntries.isEmpty) {
      return const InflationScenarioValidationOutcome(
        isValid: false,
        scenarioErrors: {0: 'Enter at least one scenario rate to compare.'},
      );
    }

    final names = ['Scenario A', 'Scenario B', 'Scenario C'];
    final rawResults = <InflationScenarioResult>[];

    for (final entry in validEntries) {
      final idx = entry.$1;
      final rate = entry.$2;
      final r = rate / 100.0;
      final futureVal = _roundMoney(
        currentAmount * math.pow(1.0 + r, years).toDouble(),
      );
      final ppVal = _roundMoney(
        currentAmount / math.pow(1.0 + r, years).toDouble(),
      );
      final series = <double>[];
      for (int y = 0; y <= years; y++) {
        final f = math.pow(1.0 + r, y).toDouble();
        final pt = mode == InflationCalculatorMode.purchasingPower
            ? _roundMoney(currentAmount / f)
            : _roundMoney(currentAmount * f);
        series.add(pt);
      }
      rawResults.add(
        InflationScenarioResult(
          slotIndex: idx,
          scenarioName: idx < names.length ? names[idx] : 'Scenario ${idx + 1}',
          annualRatePercent: rate,
          projectedFutureCost: futureVal,
          futurePurchasingPower: ppVal,
          differenceFromLowest: 0.0,
          yearlySeries: series,
        ),
      );
    }

    final double lowestHeadline = rawResults
        .map(
          (s) => mode == InflationCalculatorMode.purchasingPower
              ? s.futurePurchasingPower
              : s.projectedFutureCost,
        )
        .reduce(math.min);

    final enriched = rawResults
        .map(
          (s) => InflationScenarioResult(
            slotIndex: s.slotIndex,
            scenarioName: s.scenarioName,
            annualRatePercent: s.annualRatePercent,
            projectedFutureCost: s.projectedFutureCost,
            futurePurchasingPower: s.futurePurchasingPower,
            differenceFromLowest: _roundMoney(
              (mode == InflationCalculatorMode.purchasingPower
                      ? s.futurePurchasingPower
                      : s.projectedFutureCost) -
                  lowestHeadline,
            ),
            yearlySeries: s.yearlySeries,
          ),
        )
        .toList();

    return InflationScenarioValidationOutcome(
      isValid: true,
      scenarioErrors: const {},
      scenarios: enriched,
    );
  }

  static double? _validateMoney({
    required String raw,
    required String key,
    required String label,
    required bool mustBePositive,
    required Map<String, String> errors,
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      errors[key] = mustBePositive
          ? '$label is required and must be greater than 0.'
          : '$label is required (enter 0 if none).';
      return null;
    }
    final parsed = parseNonNegativeNumber(trimmed);
    if (parsed == null) {
      errors[key] = '$label must be a valid non-negative number.';
      return null;
    }
    if (mustBePositive && parsed <= 0) {
      errors[key] = '$label must be greater than 0.';
      return null;
    }
    if (parsed > maxSupportedAmount) {
      errors[key] = '$label exceeds supported calculation precision.';
      return null;
    }
    return parsed;
  }

  static double? _validatePercentage({
    required String raw,
    required String key,
    required String label,
    required double maxRate,
    required bool required,
    required Map<String, String> errors,
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      if (required) {
        errors[key] = '$label is required (enter 0 or higher).';
      }
      return null;
    }
    final parsed = parseNonNegativeNumber(trimmed);
    if (parsed == null) {
      errors[key] = 'Enter a valid non-negative percentage.';
      return null;
    }
    if (parsed > maxRate) {
      errors[key] = '$label must be ${maxRate.toStringAsFixed(0)}% or less.';
      return null;
    }
    return parsed;
  }

  static double _roundMoney(double value) => (value * 100.0).round() / 100.0;
}

class InflationCalculationInput {
  final InflationCalculatorMode mode;
  final double currentAmount;
  final double annualInflationRate;
  final int years;
  final double currentSavings;
  final double? expectedReturnRate;

  const InflationCalculationInput({
    required this.mode,
    required this.currentAmount,
    required this.annualInflationRate,
    required this.years,
    this.currentSavings = 0.0,
    this.expectedReturnRate,
  });
}

class InflationYearProjection {
  final int yearIndex;
  final String label;
  final double projectedCost;
  final double annualCostIncrease;
  final double cumulativeInflationPercent;
  final double purchasingPower;
  final double purchasingPowerLost;
  final double purchasingPowerReductionPercent;
  final double projectedSavings;
  final double remainingTargetGap;

  const InflationYearProjection({
    required this.yearIndex,
    required this.label,
    required this.projectedCost,
    required this.annualCostIncrease,
    required this.cumulativeInflationPercent,
    required this.purchasingPower,
    required this.purchasingPowerLost,
    required this.purchasingPowerReductionPercent,
    required this.projectedSavings,
    required this.remainingTargetGap,
  });
}

class InflationCalculationResult {
  final InflationCalculationInput input;
  final double futureCost;
  final double additionalAmountRequired;
  final double cumulativeInflationPercent;
  final double averageAnnualIncrease;

  final double futurePurchasingPower;
  final double purchasingPowerLost;
  final double purchasingPowerReductionPercent;

  final double rawSavingsGap;
  final double remainingSavingsRequirement;
  final double existingSavingsSurplus;
  final double? projectedSavingsAtHorizon;
  final double? netGapAfterExpectedReturn;
  final double? estimatedMonthlyContribution;

  final List<InflationYearProjection> yearlyProjections;

  const InflationCalculationResult({
    required this.input,
    required this.futureCost,
    required this.additionalAmountRequired,
    required this.cumulativeInflationPercent,
    required this.averageAnnualIncrease,
    required this.futurePurchasingPower,
    required this.purchasingPowerLost,
    required this.purchasingPowerReductionPercent,
    required this.rawSavingsGap,
    required this.remainingSavingsRequirement,
    required this.existingSavingsSurplus,
    required this.projectedSavingsAtHorizon,
    required this.netGapAfterExpectedReturn,
    required this.estimatedMonthlyContribution,
    required this.yearlyProjections,
  });
}

class InflationValidationOutcome {
  final bool isValid;
  final Map<String, String> fieldErrors;
  final InflationCalculationInput? validatedInput;

  const InflationValidationOutcome({
    required this.isValid,
    required this.fieldErrors,
    this.validatedInput,
  });
}

class InflationScenarioResult {
  final int slotIndex;
  final String scenarioName;
  final double annualRatePercent;
  final double projectedFutureCost;
  final double futurePurchasingPower;
  final double differenceFromLowest;
  final List<double> yearlySeries;

  const InflationScenarioResult({
    required this.slotIndex,
    required this.scenarioName,
    required this.annualRatePercent,
    required this.projectedFutureCost,
    required this.futurePurchasingPower,
    required this.differenceFromLowest,
    required this.yearlySeries,
  });
}

class InflationScenarioValidationOutcome {
  final bool isValid;
  final Map<int, String> scenarioErrors;
  final List<InflationScenarioResult> scenarios;

  const InflationScenarioValidationOutcome({
    required this.isValid,
    required this.scenarioErrors,
    this.scenarios = const [],
  });
}
