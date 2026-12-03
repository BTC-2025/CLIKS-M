import '../../../dashboard/analytics/dashboard_analytics_aggregator.dart'
    show formatCompactInr, formatInrCurrency;
import '../../logic/financial_simulator_calculator.dart'
    show FinancialSimulatorCalculator;
import '../../retirement_planner/logic/retirement_calculator.dart'
    show RetirementCalculator;
import '../models/investment_projection.dart';
import '../models/sip_calculation_result.dart';
import '../models/sip_calculator_inputs.dart';
import 'lump_sum_calculation_engine.dart';
import 'sip_calculation_engine.dart';

/// Unified validation, scenario comparison, and projection generator for
/// the SIP & Compound Interest Calculator.
class InvestmentProjectionGenerator {
  InvestmentProjectionGenerator._();

  static const int minYears = 1;
  static const int maxYears = 50;
  static const double maxMoneyInput = 100000000000.0; // ₹10,000 Cr
  static const double maxReturnPercent = 30.0;
  static const double maxStepUpPercent = 30.0;
  static const double maxInflationPercent = 30.0;
  static const double maxSupportedMaturity = 1e15;

  static double? parseNonNegativeNumber(String raw) =>
      FinancialSimulatorCalculator.parseStrictNonNegativeNumber(raw);

  static int? parsePositiveInt(String raw) =>
      FinancialSimulatorCalculator.parseStrictPositiveInt(raw);

  static String formatInr(double amount) => formatInrCurrency(amount);

  static String formatCompact(double amount) => formatCompactInr(amount);

  static String formatHeadline(double amount) =>
      RetirementCalculator.formatCorpusHeadline(amount);

  static SipValidationOutcome validateRawInputs({
    required SipCalculatorMode mode,
    required String monthlySipRaw,
    required String initialInvestmentRaw,
    required String yearsRaw,
    required String annualReturnRaw,
    required String stepUpRaw,
    required ContributionTiming timing,
    required bool showInflationAdjusted,
    required String inflationRaw,
  }) {
    final errors = <String, String>{};

    double monthlySip = 0.0;
    if (mode == SipCalculatorMode.sip) {
      final sipTrim = monthlySipRaw.trim();
      if (sipTrim.isEmpty) {
        errors['monthlySip'] = 'Monthly SIP amount is required.';
      } else {
        final parsed = parseNonNegativeNumber(sipTrim);
        if (parsed == null || parsed <= 0) {
          errors['monthlySip'] = 'Monthly SIP amount must be greater than ₹0.';
        } else if (parsed > maxMoneyInput) {
          errors['monthlySip'] = 'Amount exceeds supported calculation limit.';
        } else {
          monthlySip = parsed;
        }
      }
    }

    final initTrim = initialInvestmentRaw.trim();
    double initialInvestment = 0.0;
    if (initTrim.isEmpty) {
      if (mode == SipCalculatorMode.lumpSum) {
        errors['initialInvestment'] = 'Initial investment amount is required.';
      }
    } else {
      final parsed = parseNonNegativeNumber(initTrim);
      if (parsed == null) {
        errors['initialInvestment'] = 'Enter a valid amount (₹0 or greater).';
      } else if (parsed > maxMoneyInput) {
        errors['initialInvestment'] =
            'Amount exceeds supported calculation limit.';
      } else {
        initialInvestment = parsed;
      }
    }

    int? years;
    final yearsTrim = yearsRaw.trim();
    if (yearsTrim.isEmpty) {
      errors['years'] = 'Investment period is required.';
    } else {
      final parsed = parsePositiveInt(yearsTrim);
      if (parsed == null || parsed < minYears || parsed > maxYears) {
        errors['years'] =
            'Investment duration must be between $minYears and $maxYears years.';
      } else {
        years = parsed;
      }
    }

    final annualReturn = _validatePercent(
      raw: annualReturnRaw,
      key: 'annualReturn',
      label: 'Expected annual return',
      max: maxReturnPercent,
      errors: errors,
    );

    double stepUp = 0.0;
    if (mode == SipCalculatorMode.sip) {
      final parsedStepUp = _validatePercent(
        raw: stepUpRaw.trim().isEmpty ? '0' : stepUpRaw,
        key: 'stepUp',
        label: 'Annual SIP increase',
        max: maxStepUpPercent,
        errors: errors,
      );
      if (parsedStepUp != null) {
        stepUp = parsedStepUp;
      }
    }

    double inflation = SipCalculatorInputs.defaultAssumedInflationPercent;
    if (showInflationAdjusted) {
      final parsedInf = _validatePercent(
        raw: inflationRaw,
        key: 'inflation',
        label: 'Assumed annual inflation',
        max: maxInflationPercent,
        errors: errors,
      );
      if (parsedInf != null) {
        inflation = parsedInf;
      }
    }

    if (errors.isNotEmpty) {
      return SipValidationOutcome(isValid: false, fieldErrors: errors);
    }

    final candidate = SipCalculatorInputs(
      mode: mode,
      monthlySip: monthlySip,
      initialInvestment: initialInvestment,
      investmentYears: years!,
      expectedAnnualReturnPercent: annualReturn!,
      annualStepUpPercent: stepUp,
      contributionTiming: timing,
      showInflationAdjusted: showInflationAdjusted,
      assumedInflationPercent: inflation,
    );

    // Overflow & finiteness guard
    final probe = evaluate(candidate, scenarioRates: const []);
    if (probe.maturityAmount.isNaN ||
        probe.maturityAmount.isInfinite ||
        probe.maturityAmount > maxSupportedMaturity) {
      return SipValidationOutcome(
        isValid: false,
        fieldErrors: {
          mode == SipCalculatorMode.sip ? 'monthlySip' : 'initialInvestment':
              'Projected value exceeds supported display range. Reduce amount, return, or duration.',
        },
      );
    }

    return SipValidationOutcome(
      isValid: true,
      fieldErrors: const {},
      validatedInputs: candidate,
    );
  }

  static SipScenarioValidationOutcome validateScenarioRates(
    List<String> rawRates,
  ) {
    final errors = <int, String>{};
    final rates = <double>[];
    for (int i = 0; i < rawRates.length; i++) {
      final t = rawRates[i].trim();
      if (t.isEmpty) {
        errors[i] = 'Required (0% – 30%)';
        rates.add(0.0);
        continue;
      }
      final parsed = parseNonNegativeNumber(t);
      if (parsed == null) {
        errors[i] = 'Invalid %';
        rates.add(0.0);
      } else if (parsed > maxReturnPercent) {
        errors[i] = 'Max 30%';
        rates.add(0.0);
      } else {
        rates.add(parsed);
      }
    }
    if (errors.isNotEmpty) {
      return SipScenarioValidationOutcome(isValid: false, errors: errors);
    }
    return SipScenarioValidationOutcome(
      isValid: true,
      errors: const {},
      validatedRates: rates,
    );
  }

  /// Evaluates primary projection and matching scenario comparison using
  /// identical input assumptions.
  static SipCalculationResult evaluate(
    SipCalculatorInputs inputs, {
    List<double> scenarioRates = const [
      SipCalculatorInputs.defaultConservativeReturn,
      SipCalculatorInputs.defaultModerateReturn,
      SipCalculatorInputs.defaultOptimisticReturn,
    ],
  }) {
    final scenarioNames = ['Conservative', 'Moderate', 'Optimistic'];
    final scenarios = <ReturnScenarioResult>[];

    for (int i = 0; i < scenarioRates.length; i++) {
      final rate = scenarioRates[i];
      final scenarioInput = inputs.copyWith(expectedAnnualReturnPercent: rate);
      final single = _evaluateSingle(scenarioInput);
      scenarios.add(
        ReturnScenarioResult(
          name: i < scenarioNames.length
              ? scenarioNames[i]
              : 'Scenario ${i + 1}',
          annualReturnPercent: rate,
          maturityAmount: single.maturityAmount,
          totalInvested: single.totalInvestedAmount,
          estimatedReturns: single.estimatedReturns,
        ),
      );
    }

    return _evaluateSingle(inputs, scenarios: scenarios);
  }

  static SipCalculationResult _evaluateSingle(
    SipCalculatorInputs inputs, {
    List<ReturnScenarioResult> scenarios = const [],
  }) {
    if (inputs.mode == SipCalculatorMode.lumpSum) {
      return LumpSumCalculationEngine.evaluate(inputs, scenarios: scenarios);
    }
    return SipCalculationEngine.evaluate(inputs, scenarios: scenarios);
  }

  static double? _validatePercent({
    required String raw,
    required String key,
    required String label,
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
    if (parsed > max) {
      errors[key] = '$label must be between 0% and ${max.toStringAsFixed(0)}%.';
      return null;
    }
    return parsed;
  }
}
