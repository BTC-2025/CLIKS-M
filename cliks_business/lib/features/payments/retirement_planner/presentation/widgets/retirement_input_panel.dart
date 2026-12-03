import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/retirement_calculator.dart';
import 'retirement_planner_theme.dart';

class RetirementInputPanel extends StatelessWidget {
  final TextEditingController currentAgeController;
  final TextEditingController retirementAgeController;
  final TextEditingController currentSavingsController;
  final TextEditingController monthlyContributionController;
  final TextEditingController annualIncreaseController;
  final TextEditingController expectedReturnController;
  final TextEditingController inflationController;
  final TextEditingController withdrawalRateController;

  final bool advancedExpanded;
  final VoidCallback onToggleAdvanced;
  final Map<String, String> fieldErrors;
  final void Function(String clearedKey) onFieldChanged;
  final VoidCallback onCalculate;
  final VoidCallback onReset;
  final bool isMobile;

  const RetirementInputPanel({
    super.key,
    required this.currentAgeController,
    required this.retirementAgeController,
    required this.currentSavingsController,
    required this.monthlyContributionController,
    required this.annualIncreaseController,
    required this.expectedReturnController,
    required this.inflationController,
    required this.withdrawalRateController,
    required this.advancedExpanded,
    required this.onToggleAdvanced,
    required this.fieldErrors,
    required this.onFieldChanged,
    required this.onCalculate,
    required this.onReset,
    required this.isMobile,
  });

  int? get _yearsUntilRetirement {
    final c = RetirementCalculator.parsePositiveInt(currentAgeController.text);
    final r = RetirementCalculator.parsePositiveInt(
      retirementAgeController.text,
    );
    if (c == null || r == null) return null;
    if (r <= c || c < 18 || r > 100) return null;
    return r - c;
  }

  @override
  Widget build(BuildContext context) {
    final yearsRemaining = _yearsUntilRetirement;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      decoration: RetirementPlannerTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: RetirementPlannerTheme.mintBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: Icon(
                    LucideIcons.slidersHorizontal,
                    size: 16,
                    color: RetirementPlannerTheme.forestGreen,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Planning Inputs',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: RetirementPlannerTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'Customize age, contributions, returns & inflation assumptions',
                      style: TextStyle(
                        fontSize: 12,
                        color: RetirementPlannerTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // A. Personal Information
          _sectionHeading(LucideIcons.user, 'Personal Information'),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildTextField(
                  fieldKey: 'currentAge',
                  label: 'Current Age *',
                  controller: currentAgeController,
                  hint: '25',
                  suffixText: 'yrs',
                  allowDecimal: false,
                  tooltip: 'Minimum 18, maximum 100.',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildTextField(
                  fieldKey: 'retirementAge',
                  label: 'Retirement Age *',
                  controller: retirementAgeController,
                  hint: '60',
                  suffixText: 'yrs',
                  allowDecimal: false,
                  tooltip: 'Must be greater than current age (max 100).',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildAgeSlider(
            label: 'Retirement Age Slider',
            controller: retirementAgeController,
            fieldKey: 'retirementAge',
            min: 19,
            max: 100,
            divisions: 81,
            isInt: true,
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: RetirementPlannerTheme.mintBg.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: RetirementPlannerTheme.brightGreen.withValues(
                  alpha: 0.35,
                ),
              ),
            ),
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [
                  const Text(
                    'Years Until Retirement (Read-Only)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: RetirementPlannerTheme.forestGreen,
                    ),
                  ),
                  Text(
                    yearsRemaining != null
                        ? '$yearsRemaining Years (${yearsRemaining * 12} mo)'
                        : '—',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: RetirementPlannerTheme.forestGreen,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),
          const Divider(height: 1, color: RetirementPlannerTheme.border),
          const SizedBox(height: 16),

          // B. Current Financial Position
          _sectionHeading(LucideIcons.wallet, 'Current Financial Position'),
          const SizedBox(height: 10),
          _buildTextField(
            fieldKey: 'currentSavings',
            label: 'Current Retirement Savings (₹)',
            controller: currentSavingsController,
            hint: '0',
            prefixText: '₹ ',
            allowDecimal: true,
            tooltip:
                'Existing savings or investments earmarked for retirement (entered manually; not fetched from accounts).',
          ),
          const SizedBox(height: 12),
          _buildTextField(
            fieldKey: 'monthlyContribution',
            label: 'Monthly Investment Contribution (₹)',
            controller: monthlyContributionController,
            hint: '5000',
            prefixText: '₹ ',
            allowDecimal: true,
            tooltip: 'Planned monthly amount invested toward retirement.',
          ),

          const SizedBox(height: 18),
          const Divider(height: 1, color: RetirementPlannerTheme.border),
          const SizedBox(height: 16),

          // C. Investment & Inflation Assumptions
          _sectionHeading(
            LucideIcons.trendingUp,
            'Return & Inflation Assumptions',
          ),
          const SizedBox(height: 10),
          _buildSliderField(
            context: context,
            fieldKey: 'expectedReturn',
            label: 'Expected Annual Return (%)',
            controller: expectedReturnController,
            hint: '10',
            min: 0.0,
            max: 20.0,
            divisions: 200,
            helperText:
                'Assumed annual nominal investment return — not a guaranteed return.',
            tooltip: 'Supports decimal rates between 0% and 20% p.a.',
          ),
          const SizedBox(height: 12),
          _buildSliderField(
            context: context,
            fieldKey: 'inflation',
            label: 'Expected Annual Inflation (%)',
            controller: inflationController,
            hint: '6',
            min: 0.0,
            max: 20.0,
            divisions: 200,
            helperText:
                'Inflation reduces the future purchasing power of your retirement corpus.',
            tooltip: 'Supports decimal rates between 0% and 20% p.a.',
          ),

          const SizedBox(height: 18),
          const Divider(height: 1, color: RetirementPlannerTheme.border),
          const SizedBox(height: 12),

          // D. Collapsible Advanced Assumptions
          InkWell(
            onTap: onToggleAdvanced,
            borderRadius: BorderRadius.circular(10),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Advanced Assumptions',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: RetirementPlannerTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'Annual contribution step-up & illustrative retirement withdrawal rate',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: RetirementPlannerTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    advancedExpanded
                        ? LucideIcons.chevronUp
                        : LucideIcons.chevronDown,
                    size: 18,
                    color: RetirementPlannerTheme.forestGreen,
                  ),
                ],
              ),
            ),
          ),

          if (advancedExpanded) ...[
            const SizedBox(height: 12),
            _buildTextField(
              fieldKey: 'annualContributionIncrease',
              label: 'Annual Contribution Increase (%)',
              controller: annualIncreaseController,
              hint: '0',
              suffixText: '% / yr',
              allowDecimal: true,
              helperText:
                  '0% keeps your monthly contribution unchanged; increases apply after each 12-month period (0% – 30%).',
            ),
            const SizedBox(height: 12),
            _buildTextField(
              fieldKey: 'withdrawalRate',
              label: 'Annual Withdrawal Rate (%)',
              controller: withdrawalRateController,
              hint: '4',
              suffixText: '% p.a.',
              allowDecimal: true,
              helperText:
                  'Illustrative withdrawal assumption (1% – 10%) to estimate initial retirement income — not a guaranteed or recommended rate.',
            ),
          ],

          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final calcBtn = DecoratedBox(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      RetirementPlannerTheme.forestGreen,
                      RetirementPlannerTheme.emerald,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: RetirementPlannerTheme.forestGreen.withValues(
                        alpha: 0.22,
                      ),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: onCalculate,
                  icon: const Icon(LucideIcons.calculator, size: 17),
                  label: const Text(
                    'Calculate / Update Projection',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              );

              final resetBtn = OutlinedButton.icon(
                onPressed: onReset,
                icon: const Icon(LucideIcons.rotateCcw, size: 16),
                label: const Text(
                  'Reset',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: RetirementPlannerTheme.textPrimary,
                  side: const BorderSide(color: RetirementPlannerTheme.border),
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );

              if (constraints.maxWidth < 340) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [calcBtn, const SizedBox(height: 10), resetBtn],
                );
              }

              return Row(
                children: [
                  Expanded(flex: 65, child: calcBtn),
                  const SizedBox(width: 10),
                  Expanded(flex: 35, child: resetBtn),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 15, color: RetirementPlannerTheme.forestGreen),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: RetirementPlannerTheme.forestGreen,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAgeSlider({
    required String label,
    required TextEditingController controller,
    required String fieldKey,
    required double min,
    required double max,
    required int divisions,
    required bool isInt,
  }) {
    final parsed = RetirementCalculator.parseNonNegativeNumber(controller.text);
    final value = (parsed ?? 60.0).clamp(min, max);
    return SliderTheme(
      data: const SliderThemeData(
        activeTrackColor: RetirementPlannerTheme.emerald,
        inactiveTrackColor: RetirementPlannerTheme.border,
        thumbColor: RetirementPlannerTheme.forestGreen,
        trackHeight: 4,
      ),
      child: Slider(
        value: value,
        min: min,
        max: max,
        divisions: divisions,
        label: '${value.round()} yrs',
        onChanged: (v) {
          controller.text = isInt ? '${v.round()}' : v.toStringAsFixed(1);
          onFieldChanged(fieldKey);
        },
      ),
    );
  }

  Widget _buildSliderField({
    required BuildContext context,
    required String fieldKey,
    required String label,
    required TextEditingController controller,
    required String hint,
    required double min,
    required double max,
    required int divisions,
    String? helperText,
    String? tooltip,
  }) {
    final parsed = RetirementCalculator.parseNonNegativeNumber(controller.text);
    final sliderValue = (parsed ?? min).clamp(min, max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField(
          fieldKey: fieldKey,
          label: label,
          controller: controller,
          hint: hint,
          suffixText: '% p.a.',
          allowDecimal: true,
          tooltip: tooltip,
        ),
        Row(
          children: [
            Text(
              '${min.toInt()}%',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: RetirementPlannerTheme.textSecondary,
              ),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: RetirementPlannerTheme.emerald,
                  inactiveTrackColor: RetirementPlannerTheme.border,
                  thumbColor: RetirementPlannerTheme.forestGreen,
                  overlayColor: RetirementPlannerTheme.brightGreen.withValues(
                    alpha: 0.16,
                  ),
                  trackHeight: 4,
                ),
                child: Slider(
                  value: sliderValue,
                  min: min,
                  max: max,
                  divisions: divisions,
                  label: '${sliderValue.toStringAsFixed(1)}%',
                  onChanged: (val) {
                    controller.text = val.toStringAsFixed(1);
                    onFieldChanged(fieldKey);
                  },
                ),
              ),
            ),
            Text(
              '${max.toInt()}%',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: RetirementPlannerTheme.textSecondary,
              ),
            ),
          ],
        ),
        if (helperText != null)
          Text(
            helperText,
            style: const TextStyle(
              fontSize: 11,
              color: RetirementPlannerTheme.textSecondary,
            ),
          ),
      ],
    );
  }

  Widget _buildTextField({
    required String fieldKey,
    required String label,
    required TextEditingController controller,
    required String hint,
    required bool allowDecimal,
    String? prefixText,
    String? suffixText,
    String? helperText,
    String? tooltip,
  }) {
    final err = fieldErrors[fieldKey];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: RetirementPlannerTheme.textPrimary,
                ),
              ),
            ),
            if (tooltip != null) ...[
              const SizedBox(width: 4),
              Tooltip(
                message: tooltip,
                child: const Icon(
                  LucideIcons.helpCircle,
                  size: 13.5,
                  color: RetirementPlannerTheme.textSecondary,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              allowDecimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
            ),
          ],
          onChanged: (_) => onFieldChanged(fieldKey),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 12.5,
              color: RetirementPlannerTheme.textSecondary,
            ),
            prefixText: prefixText,
            suffixText: suffixText,
            prefixStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              color: RetirementPlannerTheme.forestGreen,
            ),
            suffixStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: RetirementPlannerTheme.textSecondary,
            ),
            isDense: true,
            filled: true,
            fillColor: RetirementPlannerTheme.mainCanvas,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 11,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: BorderSide(
                color: err != null ? Colors.red : RetirementPlannerTheme.border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: BorderSide(
                color: err != null ? Colors.red : RetirementPlannerTheme.border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: BorderSide(
                color: err != null
                    ? Colors.red
                    : RetirementPlannerTheme.emerald,
                width: 1.6,
              ),
            ),
          ),
        ),
        if (err != null) ...[
          const SizedBox(height: 4),
          Text(
            err,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFFDC2626),
            ),
          ),
        ] else if (helperText != null) ...[
          const SizedBox(height: 4),
          Text(
            helperText,
            style: const TextStyle(
              fontSize: 11,
              color: RetirementPlannerTheme.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}
