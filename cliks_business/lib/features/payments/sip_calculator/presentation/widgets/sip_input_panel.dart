import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/investment_projection_generator.dart';
import '../../models/sip_calculator_inputs.dart';
import 'sip_calculator_theme.dart';

class SipInputPanel extends StatelessWidget {
  final TextEditingController monthlySipController;
  final TextEditingController initialInvestmentController;
  final TextEditingController yearsController;
  final TextEditingController annualReturnController;
  final TextEditingController stepUpController;
  final ContributionTiming timing;
  final Map<String, String> fieldErrors;
  final void Function(String key) onFieldChanged;
  final void Function(ContributionTiming nextTiming) onTimingChanged;
  final VoidCallback onCalculate;
  final VoidCallback onReset;

  const SipInputPanel({
    super.key,
    required this.monthlySipController,
    required this.initialInvestmentController,
    required this.yearsController,
    required this.annualReturnController,
    required this.stepUpController,
    required this.timing,
    required this.fieldErrors,
    required this.onFieldChanged,
    required this.onTimingChanged,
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
          'Your SIP Investment Details',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: SipCalculatorTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 3),
        const Text(
          'Enter how much you plan to invest every month and see how your money could grow over your selected investment period.',
          style: TextStyle(
            fontSize: 12,
            color: SipCalculatorTheme.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),

        SipCalculatorTheme.buildNumberField(
          label: 'Monthly Investment Amount (₹) *',
          controller: monthlySipController,
          hint: '5000',
          prefixText: '₹ ',
          allowDecimal: true,
          errorText: fieldErrors['monthlySip'],
          helperText: 'Recurring monthly SIP (suggested min ₹100).',
          onChanged: () => onFieldChanged('monthlySip'),
        ),
        const SizedBox(height: 12),

        SipCalculatorTheme.buildNumberField(
          label: 'Initial Investment (₹, Optional Lump Sum)',
          controller: initialInvestmentController,
          hint: '0',
          prefixText: '₹ ',
          allowDecimal: true,
          errorText: fieldErrors['initialInvestment'],
          helperText:
              'Optional starting sum invested on Day 1 alongside monthly SIPs.',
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
                'Total Investment Months',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: SipCalculatorTheme.forestGreen,
                ),
              ),
              Text(
                validYears != null
                    ? '$validYears Years = ${validYears * 12} Months'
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
              'Assumed annual return (not guaranteed; supports decimals like 8.5%, 12.75%).',
          onChanged: () => onFieldChanged('annualReturn'),
        ),
        const SizedBox(height: 14),

        SipCalculatorTheme.buildSliderPercentField(
          context: context,
          label: 'Annual SIP Increase (Step-Up SIP %)',
          controller: stepUpController,
          hint: '0',
          max: 30.0,
          divisions: 300,
          errorText: fieldErrors['stepUp'],
          helperText:
              '0% keeps your monthly SIP fixed. Values > 0% step up the SIP after each completed 12-month year.',
          onChanged: () => onFieldChanged('stepUp'),
        ),
        const SizedBox(height: 16),

        const Text(
          'When is the SIP contribution made?',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: SipCalculatorTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            _timingChip(
              label: 'End of Month',
              selected: timing == ContributionTiming.endOfMonth,
              onTap: () => onTimingChanged(ContributionTiming.endOfMonth),
            ),
            const SizedBox(width: 8),
            _timingChip(
              label: 'Beginning of Month',
              selected: timing == ContributionTiming.beginningOfMonth,
              onTap: () => onTimingChanged(ContributionTiming.beginningOfMonth),
            ),
          ],
        ),
        const SizedBox(height: 5),
        const Text(
          'Beginning-of-month deposits have one extra month of compounding per instalment compared to end-of-month.',
          style: TextStyle(
            fontSize: 11,
            color: SipCalculatorTheme.textSecondary,
          ),
        ),

        const SizedBox(height: 20),
        SipCalculatorTheme.buildActionButtons(
          onCalculate: onCalculate,
          onReset: onReset,
        ),
      ],
    );
  }

  Widget _timingChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? SipCalculatorTheme.mintBg
                : SipCalculatorTheme.mainCanvas,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? SipCalculatorTheme.forestGreen
                  : SipCalculatorTheme.border,
              width: selected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? LucideIcons.checkCircle2 : LucideIcons.circle,
                size: 14,
                color: selected
                    ? SipCalculatorTheme.forestGreen
                    : SipCalculatorTheme.textSecondary,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? SipCalculatorTheme.forestGreen
                        : SipCalculatorTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
