import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/investment_projection_generator.dart';

class SipCalculatorTheme {
  SipCalculatorTheme._();

  static const Color forestGreen = Color(0xFF07543F);
  static const Color emerald = Color(0xFF087F5B);
  static const Color brightGreen = Color(0xFF10B981);
  static const Color mintBg = Color(0xFFE7F8EF);
  static const Color deepNavy = Color(0xFF101B2C);
  static const Color mainCanvas = Color(0xFFF4F7F8);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF172033);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color border = Color(0xFFE2E8F0);
  static const Color infoBlue = Color(0xFF2563EB);
  static const Color violet = Color(0xFF7C3AED);
  static const Color warningAmber = Color(0xFFD97706);

  static BoxDecoration cardDecoration({Color? borderColor}) => BoxDecoration(
    color: cardBg,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(color: borderColor ?? border),
    boxShadow: [
      BoxShadow(
        color: textPrimary.withValues(alpha: 0.03),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ],
  );

  static double niceCeiling(double raw) {
    if (raw <= 0) return 1000.0;
    final exp = (math.log(raw) / math.ln10).floor();
    final mag = math.pow(10, exp).toDouble();
    final norm = raw / mag;
    if (norm <= 1.2) return 1.2 * mag;
    if (norm <= 1.5) return 1.5 * mag;
    if (norm <= 2.0) return 2.0 * mag;
    if (norm <= 2.5) return 2.5 * mag;
    if (norm <= 5.0) return 5.0 * mag;
    if (norm <= 7.5) return 7.5 * mag;
    return 10.0 * mag;
  }

  static Widget buildNumberField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required bool allowDecimal,
    required VoidCallback onChanged,
    String? errorText,
    String? prefixText,
    String? suffixText,
    String? helperText,
    String? tooltip,
  }) {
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
                  color: textPrimary,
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
                  color: textSecondary,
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
          onChanged: (_) => onChanged(),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12.5, color: textSecondary),
            prefixText: prefixText,
            suffixText: suffixText,
            prefixStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              color: forestGreen,
            ),
            suffixStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: textSecondary,
            ),
            isDense: true,
            filled: true,
            fillColor: mainCanvas,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 11,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: BorderSide(
                color: errorText != null ? Colors.red : border,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: BorderSide(
                color: errorText != null ? Colors.red : border,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: BorderSide(
                color: errorText != null ? Colors.red : emerald,
                width: 1.6,
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText,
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
            style: const TextStyle(fontSize: 11, color: textSecondary),
          ),
        ],
      ],
    );
  }

  static Widget buildSliderPercentField({
    required BuildContext context,
    required String label,
    required TextEditingController controller,
    required String hint,
    required double max,
    required int divisions,
    required VoidCallback onChanged,
    String? errorText,
    String? helperText,
    String? tooltip,
  }) {
    final parsed = InvestmentProjectionGenerator.parseNonNegativeNumber(
      controller.text,
    );
    final sliderValue = (parsed ?? 0.0).clamp(0.0, max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildNumberField(
          label: label,
          controller: controller,
          hint: hint,
          allowDecimal: true,
          suffixText: '% p.a.',
          errorText: errorText,
          tooltip: tooltip,
          onChanged: onChanged,
        ),
        Row(
          children: [
            const Text(
              '0%',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: textSecondary,
              ),
            ),
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: emerald,
                  inactiveTrackColor: border,
                  thumbColor: forestGreen,
                  overlayColor: brightGreen.withValues(alpha: 0.16),
                  trackHeight: 4,
                ),
                child: Slider(
                  value: sliderValue,
                  min: 0.0,
                  max: max,
                  divisions: divisions,
                  label: '${sliderValue.toStringAsFixed(1)}%',
                  onChanged: (v) {
                    controller.text = v == v.roundToDouble()
                        ? '${v.round()}'
                        : v.toStringAsFixed(1);
                    onChanged();
                  },
                ),
              ),
            ),
            Text(
              '${max.toInt()}%',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: textSecondary,
              ),
            ),
          ],
        ),
        if (helperText != null)
          Text(
            helperText,
            style: const TextStyle(fontSize: 11, color: textSecondary),
          ),
      ],
    );
  }

  static Widget buildActionButtons({
    required VoidCallback onCalculate,
    required VoidCallback onReset,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final calcBtn = DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [forestGreen, emerald]),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: forestGreen.withValues(alpha: 0.22),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ElevatedButton.icon(
            onPressed: onCalculate,
            icon: const Icon(LucideIcons.calculator, size: 17),
            label: const Text(
              'Calculate / Update',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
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
            foregroundColor: textPrimary,
            side: const BorderSide(color: border),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );

        if (constraints.maxWidth < 330) {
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
    );
  }
}
