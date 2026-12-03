import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/investment_projection_generator.dart';
import '../../models/sip_calculation_result.dart';
import 'sip_calculator_theme.dart';

class InflationAdjustedView extends StatelessWidget {
  final bool enabled;
  final TextEditingController inflationController;
  final String? errorText;
  final SipCalculationResult? result;
  final void Function(bool nextEnabled) onToggle;
  final VoidCallback onInflationChanged;
  final bool isMobile;

  const InflationAdjustedView({
    super.key,
    required this.enabled,
    required this.inflationController,
    required this.errorText,
    required this.result,
    required this.onToggle,
    required this.onInflationChanged,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    final res = result;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: SipCalculatorTheme.cardDecoration(
        borderColor: enabled
            ? SipCalculatorTheme.violet.withValues(alpha: 0.35)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: SipCalculatorTheme.violet.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Center(
                  child: Icon(
                    LucideIcons.wallet,
                    size: 16,
                    color: SipCalculatorTheme.violet,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Value in Today's Money",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: SipCalculatorTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'Optional inflation adjustment to estimate real purchasing power',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: SipCalculatorTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: enabled,
                activeThumbColor: SipCalculatorTheme.forestGreen,
                onChanged: onToggle,
              ),
            ],
          ),
          if (enabled) ...[
            const SizedBox(height: 12),
            SipCalculatorTheme.buildNumberField(
              label: 'Assumed Annual Inflation (%)',
              controller: inflationController,
              hint: '6',
              suffixText: '% p.a.',
              allowDecimal: true,
              errorText: errorText,
              helperText:
                  'User-entered assumption (not an official inflation index).',
              onChanged: onInflationChanged,
            ),
            if (res != null && res.inflationAdjustedMaturityAmount != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F3FF),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: SipCalculatorTheme.violet.withValues(alpha: 0.25),
                  ),
                ),
                child: Wrap(
                  spacing: 20,
                  runSpacing: 8,
                  children: [
                    _metric(
                      'Future Maturity Amount',
                      InvestmentProjectionGenerator.formatInr(
                        res.maturityAmount,
                      ),
                      SipCalculatorTheme.emerald,
                    ),
                    _metric(
                      "Equivalent Value in Today's Money",
                      InvestmentProjectionGenerator.formatInr(
                        res.inflationAdjustedMaturityAmount!,
                      ),
                      SipCalculatorTheme.violet,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'At an assumed ${res.inputs.assumedInflationPercent.toStringAsFixed(1)}% annual inflation, this figure estimates purchasing power rather than the nominal balance in your investment account.',
                style: const TextStyle(
                  fontSize: 11,
                  color: SipCalculatorTheme.textSecondary,
                  height: 1.35,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _metric(String label, String val, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: SipCalculatorTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          val,
          style: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}
