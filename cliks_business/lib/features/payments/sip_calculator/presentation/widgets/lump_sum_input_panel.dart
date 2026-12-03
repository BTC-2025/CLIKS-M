import 'package:flutter/material.dart';

import '../../logic/investment_projection_generator.dart';
import 'sip_calculator_theme.dart';

class LumpSumInputPanel extends StatelessWidget {
  final TextEditingController initialInvestmentController;
  final TextEditingController yearsController;
  final TextEditingController annualReturnController;
  final Map<String, String> fieldErrors;
  final void Function(String key) onFieldChanged;
  final VoidCallback onCalculate;
  final VoidCallback onReset;

  const LumpSumInputPanel({
    super.key,
    required this.initialInvestmentController,
    required this.yearsController,
    required this.annualReturnController,
    required this.fieldErrors,
    required this.onFieldChanged,
    required this.onCalculate,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final parsedYears = InvestmentProjectionGenerator.parsePositiveInt(
      yearsController.text,
    );
    final validYears =
        (parsedYears != null && parsedYears >= 1 && parsedYears <= 50)
        ? parsedYears
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lump-Sum Compound Investment Details',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: SipCalculatorTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          'Enter a one-time investment invested at the start of your horizon to project compound wealth growth.',
          style: TextStyle(
            fontSize: 12,
            color: SipCalculatorTheme.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),

        SipCalculatorTheme.buildNumberField(
          label: 'Initial Investment Amount (₹) *',
          controller: initialInvestmentController,
          hint: '100000',
          prefixText: '₹ ',
          allowDecimal: true,
          errorText: fieldErrors['initialInvestment'],
          helperText: 'One-time principal invested at the beginning of Year 1.',
          onChanged: () => onFieldChanged('initialInvestment'),
        ),
        const SizedBox(height: 12),

        SipCalculatorTheme.buildNumberField(
          label: 'Investment Period (Years) *',
          controller: yearsController,
          hint: '10',
          suffixText: 'Years',
          allowDecimal: false,
          errorText: fieldErrors['years'],
          onChanged: () => onFieldChanged('years'),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: SipCalculatorTheme.mintBg.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              const Text(
                'Compounding Horizon',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: SipCalculatorTheme.forestGreen,
                ),
              ),
              Text(
                validYears != null
                    ? '$validYears Years (${validYears * 12} Months)'
                    : 'Enter 1 – 50 Years',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: SipCalculatorTheme.forestGreen,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        SipCalculatorTheme.buildSliderPercentField(
          context: context,
          label: 'Expected Annual Return (%) *',
          controller: annualReturnController,
          hint: '12',
          max: 30.0,
          divisions: 300,
          errorText: fieldErrors['annualReturn'],
          helperText:
              'Compounded monthly via equivalent rate (1 + r)^(1/12) - 1; assumed return, not guaranteed.',
          onChanged: () => onFieldChanged('annualReturn'),
        ),

        const SizedBox(height: 20),
        SipCalculatorTheme.buildActionButtons(
          onCalculate: onCalculate,
          onReset: onReset,
        ),
      ],
    );
  }
}
