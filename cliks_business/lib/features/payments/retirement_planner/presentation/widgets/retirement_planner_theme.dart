import 'dart:math' as math;

import 'package:flutter/material.dart';

class RetirementPlannerTheme {
  RetirementPlannerTheme._();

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

  static Widget legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: textSecondary,
          ),
        ),
      ],
    );
  }
}
