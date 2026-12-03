import 'package:flutter/material.dart';

import '../../models/portfolio_asset.dart';

class PortfolioRebalancingTheme {
  PortfolioRebalancingTheme._();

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
  static const Color coral = Color(0xFFEF4444);

  static const List<Color> chartPalette = [
    emerald,
    infoBlue,
    violet,
    warningAmber,
    Color(0xFF0D9488),
    Color(0xFFDB2777),
    Color(0xFF6366F1),
    Color(0xFF059669),
  ];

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

  static Widget actionBadge(RebalanceAction action) {
    final (label, color, bg) = switch (action) {
      RebalanceAction.buy => ('BUY', forestGreen, mintBg),
      RebalanceAction.sell => ('SELL', coral, const Color(0xFFFEF2F2)),
      RebalanceAction.hold => ('HOLD', textSecondary, mainCanvas),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }

  static Widget toleranceStatusBadge(RebalanceToleranceStatus status) {
    final (label, color) = switch (status) {
      RebalanceToleranceStatus.aligned => ('Aligned', emerald),
      RebalanceToleranceStatus.withinTolerance => (
        'Within Tolerance',
        infoBlue,
      ),
      RebalanceToleranceStatus.rebalancingNeeded => (
        'Rebalancing Needed',
        warningAmber,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
