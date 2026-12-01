import 'dart:math' as math;

enum SimulatorPaymentMode { cash, emi }

/// Pure local calculator and validator for the Payments Financial Simulator.
///
/// Zero network calls, zero persistence, and zero side effects on real financial
/// records or account balances.
class FinancialSimulatorCalculator {
  FinancialSimulatorCalculator._();

  /// Maximum supported INR magnitude to preserve stable paise integer math
  /// (₹10,000 Crore = 1e11).
  static const double maxSupportedAmount = 100000000000.0;
  static const int maxTenureMonths = 120;

  /// Parses user-entered INR strings (supports Indian commas e.g. 1,20,000).
  /// Rejects negative signs, alphabetic chars, multiple dots, or invalid syntax.
  static double? parseStrictNonNegativeNumber(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final noCommas = trimmed.replaceAll(',', '').replaceAll('₹', '').trim();
    if (noCommas.isEmpty || noCommas.startsWith('-')) return null;
    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(noCommas)) return null;
    final parsed = double.tryParse(noCommas);
    if (parsed == null || parsed.isNaN || parsed.isInfinite) return null;
    return parsed;
  }

  /// Parses strictly positive integer tenure in months.
  static int? parseStrictPositiveInt(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) return null;
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  /// Formats INR figures using Indian comma grouping, preserving minus signs.
  static String formatInr(double amount, {bool showPositiveSign = false}) {
    if (amount.isNaN || amount.isInfinite) return '₹0';
    final isNegative = amount < -0.005;
    final absVal = amount.abs();
    final roundedInt = absVal.round();

    String prefix = '';
    if (isNegative) {
      prefix = '-';
    } else if (showPositiveSign && roundedInt > 0) {
      prefix = '+';
    }

    final intStr = roundedInt.toString();
    if (intStr.length <= 3) return '$prefix₹$intStr';

    final last3 = intStr.substring(intStr.length - 3);
    final rest = intStr.substring(0, intStr.length - 3);
    final formattedRest = rest.replaceAllMapped(
      RegExp(r'(\d+?)(?=(\d{2})+$)'),
      (m) => '${m[1]},',
    );
    return '$prefix₹$formattedRest,$last3';
  }

  /// Validates all raw text fields and returns either field-level errors or
  /// normalized typed input ready for local evaluation.
  static FinancialSimulatorValidationOutcome validateRawInputs({
    required String purchaseNameRaw,
    required String purchaseAmountRaw,
    required SimulatorPaymentMode paymentMode,
    required String downPaymentRaw,
    required String annualInterestRateRaw,
    required String emiTenureRaw,
    required String availableLiquidBalanceRaw,
    required String expectedIncomeRaw,
    required String upcomingBillsRaw,
    required String existingEmiRaw,
    required String plannedSavingsRaw,
    required String emergencyReserveRaw,
  }) {
    final errors = <String, String>{};

    final purchaseName = purchaseNameRaw.trim();
    if (purchaseName.isEmpty) {
      errors['purchaseName'] = 'Please enter a purchase name.';
    } else if (purchaseName.length > 80) {
      errors['purchaseName'] = 'Maximum 80 characters allowed.';
    }

    final purchaseAmount = _validateMoneyField(
      raw: purchaseAmountRaw,
      fieldKey: 'purchaseAmount',
      label: 'Purchase amount',
      mustBePositive: true,
      errors: errors,
    );

    final liquidBalance = _validateMoneyField(
      raw: availableLiquidBalanceRaw,
      fieldKey: 'availableLiquidBalance',
      label: 'Available liquid balance',
      mustBePositive: false,
      errors: errors,
    );

    final expectedIncome = _validateMoneyField(
      raw: expectedIncomeRaw,
      fieldKey: 'expectedIncome',
      label: 'Expected confirmed income',
      mustBePositive: false,
      errors: errors,
    );

    final upcomingBills = _validateMoneyField(
      raw: upcomingBillsRaw,
      fieldKey: 'upcomingBills',
      label: 'Upcoming bills',
      mustBePositive: false,
      errors: errors,
    );

    final existingEmi = _validateMoneyField(
      raw: existingEmiRaw,
      fieldKey: 'existingEmi',
      label: 'Existing EMI payments',
      mustBePositive: false,
      errors: errors,
    );

    final plannedSavings = _validateMoneyField(
      raw: plannedSavingsRaw,
      fieldKey: 'plannedSavings',
      label: 'Planned savings',
      mustBePositive: false,
      errors: errors,
    );

    final emergencyReserve = _validateMoneyField(
      raw: emergencyReserveRaw,
      fieldKey: 'emergencyReserve',
      label: 'Emergency reserve',
      mustBePositive: false,
      errors: errors,
    );

    double downPayment = 0.0;
    double annualInterestRate = 0.0;
    int emiTenureMonths = 12;

    if (paymentMode == SimulatorPaymentMode.emi) {
      final parsedDown = _validateMoneyField(
        raw: downPaymentRaw.trim().isEmpty ? '0' : downPaymentRaw,
        fieldKey: 'downPayment',
        label: 'Down payment',
        mustBePositive: false,
        errors: errors,
      );
      if (parsedDown != null) {
        downPayment = parsedDown;
        if (purchaseAmount != null && downPayment > purchaseAmount) {
          errors['downPayment'] = 'Down payment cannot exceed purchase amount.';
        }
      }

      final parsedRate = parseStrictNonNegativeNumber(annualInterestRateRaw);
      if (parsedRate == null) {
        errors['annualInterestRate'] =
            'Enter a valid interest rate (0 or higher).';
      } else if (parsedRate > 100.0) {
        errors['annualInterestRate'] = 'Interest rate must be 100% or lower.';
      } else {
        annualInterestRate = parsedRate;
      }

      final parsedTenure = parseStrictPositiveInt(emiTenureRaw);
      if (parsedTenure == null) {
        errors['emiTenure'] = 'Enter a positive whole number of months.';
      } else if (parsedTenure > maxTenureMonths) {
        errors['emiTenure'] =
            'Maximum supported tenure is $maxTenureMonths months.';
      } else {
        emiTenureMonths = parsedTenure;
      }
    }

    if (errors.isNotEmpty) {
      return FinancialSimulatorValidationOutcome(
        isValid: false,
        fieldErrors: errors,
      );
    }

    return FinancialSimulatorValidationOutcome(
      isValid: true,
      fieldErrors: const {},
      validatedInput: FinancialSimulatorInput(
        purchaseName: purchaseName,
        purchaseAmount: purchaseAmount!,
        paymentMode: paymentMode,
        downPayment: downPayment,
        annualInterestRate: annualInterestRate,
        emiTenureMonths: emiTenureMonths,
        availableLiquidBalance: liquidBalance!,
        expectedConfirmedIncome: expectedIncome!,
        upcomingBills: upcomingBills!,
        existingEmiPayments: existingEmi!,
        plannedSavings: plannedSavings!,
        emergencyReserve: emergencyReserve!,
      ),
    );
  }

  static double? _validateMoneyField({
    required String raw,
    required String fieldKey,
    required String label,
    required bool mustBePositive,
    required Map<String, String> errors,
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      errors[fieldKey] = '$label is required (enter 0 if none).';
      if (mustBePositive) {
        errors[fieldKey] = '$label is required and must be greater than 0.';
      }
      return null;
    }

    final parsed = parseStrictNonNegativeNumber(trimmed);
    if (parsed == null) {
      errors[fieldKey] = '$label must be a valid non-negative number.';
      return null;
    }

    if (mustBePositive && parsed <= 0) {
      errors[fieldKey] = '$label must be greater than 0.';
      return null;
    }

    if (parsed > maxSupportedAmount) {
      errors[fieldKey] = 'Amount exceeds supported calculation precision.';
      return null;
    }

    return parsed;
  }

  /// Pure deterministic calculation engine using exact integer paise for sums
  /// and unrounded intermediate EMI values for repayment accuracy.
  static FinancialSimulatorResult evaluate(FinancialSimulatorInput input) {
    final liquidPaise = _toPaise(input.availableLiquidBalance);
    final incomePaise = _toPaise(input.expectedConfirmedIncome);
    final billsPaise = _toPaise(input.upcomingBills);
    final existingEmiPaise = _toPaise(input.existingEmiPayments);
    final savingsPaise = _toPaise(input.plannedSavings);
    final reservePaise = _toPaise(input.emergencyReserve);
    final purchasePaise = _toPaise(input.purchaseAmount);

    // 10.1 Funds Before Purchase
    final fundsBeforePaise =
        liquidPaise +
        incomePaise -
        billsPaise -
        existingEmiPaise -
        savingsPaise;

    // 10.2 Safe Spending Capacity
    final rawSafePaise = fundsBeforePaise - reservePaise;
    final safeSpendingPaise = math.max(0, rawSafePaise);

    // 10.4 Baseline Monthly Cash Flow
    final monthlyFlowBeforePaise =
        incomePaise - billsPaise - existingEmiPaise - savingsPaise;

    final double fundsBeforePurchase = _fromPaise(fundsBeforePaise);
    final double rawSafeSpendingCapacity = _fromPaise(rawSafePaise);
    final double safeSpendingCapacity = _fromPaise(safeSpendingPaise);
    final double monthlyFlowBefore = _fromPaise(monthlyFlowBeforePaise);
    final double emergencyReserve = _fromPaise(reservePaise);

    if (input.paymentMode == SimulatorPaymentMode.cash) {
      final projectedBalancePaise = fundsBeforePaise - purchasePaise;
      final remainingSafePaise = safeSpendingPaise - purchasePaise;

      final projectedBalance = _fromPaise(projectedBalancePaise);
      final remainingSafe = _fromPaise(remainingSafePaise);
      final exceedsSafe = input.purchaseAmount > safeSpendingCapacity;
      final breachesReserve = projectedBalance < emergencyReserve;
      final negativeBalance = projectedBalance < -0.005;

      final tradeOff = _buildCashTradeOff(
        purchaseName: input.purchaseName,
        purchaseAmount: input.purchaseAmount,
        safeSpendingCapacity: safeSpendingCapacity,
        rawSafeSpendingCapacity: rawSafeSpendingCapacity,
        projectedBalance: projectedBalance,
        emergencyReserve: emergencyReserve,
        monthlyFlowBefore: monthlyFlowBefore,
        exceedsSafe: exceedsSafe,
        breachesReserve: breachesReserve,
        negativeBalance: negativeBalance,
      );

      return FinancialSimulatorResult(
        input: input,
        fundsBeforePurchase: fundsBeforePurchase,
        rawSafeSpendingCapacity: rawSafeSpendingCapacity,
        safeSpendingCapacity: safeSpendingCapacity,
        projectedBalanceAfterUpfront: projectedBalance,
        remainingSafeSpendingCapacity: remainingSafe,
        monthlyCashFlowBeforeNewEmi: monthlyFlowBefore,
        monthlyCashFlowAfterNewEmi: monthlyFlowBefore,
        exceedsSafeSpendingCapacity: exceedsSafe,
        breachesEmergencyReserve: breachesReserve,
        producesNegativeProjectedBalance: negativeBalance,
        producesNegativeMonthlyCashFlow: monthlyFlowBefore < -0.005,
        financedPrincipal: null,
        monthlyEmi: null,
        totalInstalments: null,
        estimatedInterest: null,
        totalPurchaseCost: input.purchaseAmount,
        tradeOffTitle: tradeOff.title,
        tradeOffSummary: tradeOff.summary,
        tradeOffDetails: tradeOff.details,
      );
    }

    // EMI Scenario
    final downPaise = _toPaise(input.downPayment);
    final downPayment = _fromPaise(downPaise);
    final financedPrincipal = math.max(0.0, input.purchaseAmount - downPayment);
    final tenure = math.max(1, input.emiTenureMonths);
    final monthlyRate = math.max(0.0, input.annualInterestRate) / 1200.0;

    final double monthlyEmi;
    if (financedPrincipal <= 0.0) {
      monthlyEmi = 0.0;
    } else if (monthlyRate == 0.0) {
      monthlyEmi = financedPrincipal / tenure;
    } else {
      final compound = math.pow(1.0 + monthlyRate, tenure).toDouble();
      monthlyEmi =
          (financedPrincipal * monthlyRate * compound) / (compound - 1.0);
    }

    final double totalInstalments = monthlyEmi * tenure;
    final double estimatedInterest = math.max(
      0.0,
      totalInstalments - financedPrincipal,
    );
    final double totalPurchaseCost = downPayment + totalInstalments;

    final projectedBalancePaise = fundsBeforePaise - downPaise;
    final remainingSafePaise = safeSpendingPaise - downPaise;
    final projectedBalance = _fromPaise(projectedBalancePaise);
    final remainingSafe = _fromPaise(remainingSafePaise);
    final monthlyFlowAfterEmi = monthlyFlowBefore - monthlyEmi;

    final exceedsSafe = downPayment > safeSpendingCapacity;
    final breachesReserve = projectedBalance < emergencyReserve;
    final negativeBalance = projectedBalance < -0.005;
    final negativeMonthlyFlow = monthlyFlowAfterEmi < -0.005;

    final tradeOff = _buildEmiTradeOff(
      purchaseName: input.purchaseName,
      downPayment: downPayment,
      financedPrincipal: financedPrincipal,
      monthlyEmi: monthlyEmi,
      estimatedInterest: estimatedInterest,
      tenure: tenure,
      safeSpendingCapacity: safeSpendingCapacity,
      projectedBalance: projectedBalance,
      emergencyReserve: emergencyReserve,
      monthlyFlowBefore: monthlyFlowBefore,
      monthlyFlowAfterEmi: monthlyFlowAfterEmi,
      exceedsSafe: exceedsSafe,
      breachesReserve: breachesReserve,
      negativeBalance: negativeBalance,
      negativeMonthlyFlow: negativeMonthlyFlow,
    );

    return FinancialSimulatorResult(
      input: input,
      fundsBeforePurchase: fundsBeforePurchase,
      rawSafeSpendingCapacity: rawSafeSpendingCapacity,
      safeSpendingCapacity: safeSpendingCapacity,
      projectedBalanceAfterUpfront: projectedBalance,
      remainingSafeSpendingCapacity: remainingSafe,
      monthlyCashFlowBeforeNewEmi: monthlyFlowBefore,
      monthlyCashFlowAfterNewEmi: monthlyFlowAfterEmi,
      exceedsSafeSpendingCapacity: exceedsSafe,
      breachesEmergencyReserve: breachesReserve,
      producesNegativeProjectedBalance: negativeBalance,
      producesNegativeMonthlyCashFlow: negativeMonthlyFlow,
      financedPrincipal: financedPrincipal,
      monthlyEmi: monthlyEmi,
      totalInstalments: totalInstalments,
      estimatedInterest: estimatedInterest,
      totalPurchaseCost: totalPurchaseCost,
      tradeOffTitle: tradeOff.title,
      tradeOffSummary: tradeOff.summary,
      tradeOffDetails: tradeOff.details,
    );
  }

  static int _toPaise(double val) => (val * 100.0).round();
  static double _fromPaise(int paise) => paise / 100.0;

  static _TradeOffCopy _buildCashTradeOff({
    required String purchaseName,
    required double purchaseAmount,
    required double safeSpendingCapacity,
    required double rawSafeSpendingCapacity,
    required double projectedBalance,
    required double emergencyReserve,
    required double monthlyFlowBefore,
    required bool exceedsSafe,
    required bool breachesReserve,
    required bool negativeBalance,
  }) {
    if (negativeBalance) {
      return _TradeOffCopy(
        title: 'Projected Balance Deficit Under Cash Payment',
        summary:
            'Paying ${formatInr(purchaseAmount)} upfront for "$purchaseName" would leave a projected liquid deficit of ${formatInr(projectedBalance)} after your entered bills, EMIs, and planned savings.',
        details: [
          'Safe spending capacity before purchase: ${formatInr(safeSpendingCapacity)} (raw buffer: ${formatInr(rawSafeSpendingCapacity)}).',
          'Emergency reserve of ${formatInr(emergencyReserve)} would be exhausted under the entered commitments.',
          'Consider lowering upfront cash outflow, revising purchase timing, or testing an EMI split for comparison.',
        ],
      );
    }

    if (exceedsSafe || breachesReserve) {
      final overAmount = math.max(0.0, purchaseAmount - safeSpendingCapacity);
      return _TradeOffCopy(
        title: 'Purchase Exceeds Protected Safe Spending Capacity',
        summary:
            'Your purchase would exceed the safe spending capacity calculated from the inputs you supplied (${formatInr(overAmount)} over capacity). The emergency reserve would be affected by this purchase.',
        details: [
          'Projected balance after purchase (${formatInr(projectedBalance)}) dips below your ${formatInr(emergencyReserve)} emergency reserve.',
          'Upfront cash payment avoids interest costs, but reduces your financial safety buffer.',
          if (monthlyFlowBefore < 0)
            'Estimated 30-day cash flow (${formatInr(monthlyFlowBefore)}) is negative before adding this purchase.',
        ],
      );
    }

    return _TradeOffCopy(
      title: 'Within Entered Spending Limits',
      summary:
          'Based on the information entered, the scenario remains within your specified spending and monthly cash-flow limits.',
      details: [
        'Projected balance remains ${formatInr(projectedBalance)}, keeping your ${formatInr(emergencyReserve)} emergency reserve protected.',
        'Remaining safe spending capacity: ${formatInr(safeSpendingCapacity - purchaseAmount)}.',
        'No ongoing monthly EMI obligation is created by paying in full.',
      ],
    );
  }

  static _TradeOffCopy _buildEmiTradeOff({
    required String purchaseName,
    required double downPayment,
    required double financedPrincipal,
    required double monthlyEmi,
    required double estimatedInterest,
    required int tenure,
    required double safeSpendingCapacity,
    required double projectedBalance,
    required double emergencyReserve,
    required double monthlyFlowBefore,
    required double monthlyFlowAfterEmi,
    required bool exceedsSafe,
    required bool breachesReserve,
    required bool negativeBalance,
    required bool negativeMonthlyFlow,
  }) {
    if (negativeBalance || exceedsSafe || breachesReserve) {
      return _TradeOffCopy(
        title: 'Upfront Down Payment Strains Liquidity Reserve',
        summary:
            'The ${formatInr(downPayment)} down payment for "$purchaseName" exceeds your safe spending capacity (${formatInr(safeSpendingCapacity)}) or dips into your ${formatInr(emergencyReserve)} emergency reserve.',
        details: [
          'Financed principal of ${formatInr(financedPrincipal)} over $tenure months adds an estimated ${formatInr(monthlyEmi)}/mo.',
          'Estimated interest cost across the full tenure: ${formatInr(estimatedInterest)}.',
          'Projected 30-day cash flow after new EMI: ${formatInr(monthlyFlowAfterEmi)}.',
        ],
      );
    }

    if (negativeMonthlyFlow) {
      return _TradeOffCopy(
        title: 'Monthly Surplus Turns Negative With New EMI',
        summary:
            'Your upfront payment is within the entered spending capacity, but the additional EMI of ${formatInr(monthlyEmi)}/mo changes your estimated monthly surplus from ${formatInr(monthlyFlowBefore)} to ${formatInr(monthlyFlowAfterEmi)}.',
        details: [
          'Emergency reserve (${formatInr(emergencyReserve)}) remains untouched at T=0 with ${formatInr(projectedBalance)} balance after down payment.',
          'Sustaining negative monthly cash flow would draw down liquid reserves over the $tenure-month tenure.',
          'Estimated total interest: ${formatInr(estimatedInterest)} (excluding lender fees/taxes).',
        ],
      );
    }

    if (monthlyEmi > 0) {
      return _TradeOffCopy(
        title: 'Upfront Safe, Ongoing Monthly Commitment Added',
        summary:
            'Your upfront payment is within the entered spending capacity, while the ${formatInr(monthlyEmi)}/mo EMI reduces your estimated monthly surplus from ${formatInr(monthlyFlowBefore)} to ${formatInr(monthlyFlowAfterEmi)}.',
        details: [
          'Financed principal: ${formatInr(financedPrincipal)} over $tenure months with ${formatInr(estimatedInterest)} estimated interest.',
          'Remaining safe spending capacity after down payment: ${formatInr(safeSpendingCapacity - downPayment)}.',
          'Results are mathematical estimates only and do not represent financial advice or lender approval.',
        ],
      );
    }

    return _TradeOffCopy(
      title: 'Zero-Financed-Principal Scenario',
      summary:
          'Based on the information entered, the full amount is covered upfront with ₹0 financed balance.',
      details: [
        'Projected liquid balance after payment: ${formatInr(projectedBalance)}.',
        'Estimated monthly surplus remains ${formatInr(monthlyFlowAfterEmi)}.',
      ],
    );
  }
}

class _TradeOffCopy {
  final String title;
  final String summary;
  final List<String> details;

  const _TradeOffCopy({
    required this.title,
    required this.summary,
    required this.details,
  });
}

class FinancialSimulatorInput {
  final String purchaseName;
  final double purchaseAmount;
  final SimulatorPaymentMode paymentMode;
  final double downPayment;
  final double annualInterestRate;
  final int emiTenureMonths;
  final double availableLiquidBalance;
  final double expectedConfirmedIncome;
  final double upcomingBills;
  final double existingEmiPayments;
  final double plannedSavings;
  final double emergencyReserve;

  const FinancialSimulatorInput({
    required this.purchaseName,
    required this.purchaseAmount,
    required this.paymentMode,
    required this.downPayment,
    required this.annualInterestRate,
    required this.emiTenureMonths,
    required this.availableLiquidBalance,
    required this.expectedConfirmedIncome,
    required this.upcomingBills,
    required this.existingEmiPayments,
    required this.plannedSavings,
    required this.emergencyReserve,
  });
}

class FinancialSimulatorValidationOutcome {
  final bool isValid;
  final Map<String, String> fieldErrors;
  final FinancialSimulatorInput? validatedInput;

  const FinancialSimulatorValidationOutcome({
    required this.isValid,
    required this.fieldErrors,
    this.validatedInput,
  });
}

class FinancialSimulatorResult {
  final FinancialSimulatorInput input;
  final double fundsBeforePurchase;
  final double rawSafeSpendingCapacity;
  final double safeSpendingCapacity;
  final double projectedBalanceAfterUpfront;
  final double remainingSafeSpendingCapacity;
  final double monthlyCashFlowBeforeNewEmi;
  final double monthlyCashFlowAfterNewEmi;

  final bool exceedsSafeSpendingCapacity;
  final bool breachesEmergencyReserve;
  final bool producesNegativeProjectedBalance;
  final bool producesNegativeMonthlyCashFlow;

  // EMI-specific fields (null in Cash mode)
  final double? financedPrincipal;
  final double? monthlyEmi;
  final double? totalInstalments;
  final double? estimatedInterest;
  final double totalPurchaseCost;

  final String tradeOffTitle;
  final String tradeOffSummary;
  final List<String> tradeOffDetails;

  const FinancialSimulatorResult({
    required this.input,
    required this.fundsBeforePurchase,
    required this.rawSafeSpendingCapacity,
    required this.safeSpendingCapacity,
    required this.projectedBalanceAfterUpfront,
    required this.remainingSafeSpendingCapacity,
    required this.monthlyCashFlowBeforeNewEmi,
    required this.monthlyCashFlowAfterNewEmi,
    required this.exceedsSafeSpendingCapacity,
    required this.breachesEmergencyReserve,
    required this.producesNegativeProjectedBalance,
    required this.producesNegativeMonthlyCashFlow,
    required this.financedPrincipal,
    required this.monthlyEmi,
    required this.totalInstalments,
    required this.estimatedInterest,
    required this.totalPurchaseCost,
    required this.tradeOffTitle,
    required this.tradeOffSummary,
    required this.tradeOffDetails,
  });
}
