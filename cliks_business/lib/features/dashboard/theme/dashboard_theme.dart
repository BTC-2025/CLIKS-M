import 'package:flutter/material.dart';

/// Premium Fintech design tokens scoped exclusively to the Cliks Books Console Dashboard.
class DashboardTheme {
  DashboardTheme._();

  // ---------------------------------------------------------------------------
  // Premium Fintech Color Palette (Midnight Navy + Emerald + Semantic Accents)
  // ---------------------------------------------------------------------------
  static const Color mainCanvas = Color(0xFFF4F6FA);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color elevatedSurface = Color(0xFFF8FAFC);

  static const Color deepNavy = Color(0xFF101B2C);
  static const Color secondaryNavy = Color(0xFF172A42);

  static const Color primaryEmerald = Color(0xFF087F5B);
  static const Color brightGreen = Color(0xFF10B981);
  static const Color deepForest = Color(0xFF064E3B);
  static const Color mint = Color(0xFFE7F8EF);
  static const Color softEmeraldBorder = Color(0xFFB7EBD1);

  static const Color teal = Color(0xFF0D9488);
  static const Color blue = Color(0xFF3B82F6);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color amber = Color(0xFFF59E0B);
  static const Color coral = Color(0xFFEF5350);

  static const Color textPrimary = Color(0xFF172033);
  static const Color textSecondary = Color(0xFF66758A);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color border = Color(0xFFE2E8F0);

  // Semantic aliases
  static const Color success = primaryEmerald;
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);
  static const Color information = blue;

  /// Distinct, accessible category palette for Doughnut & Recurring visualizations.
  static const List<Color> chartPalette = [
    Color(0xFF087F5B), // Emerald
    Color(0xFF3B82F6), // Blue
    Color(0xFF8B5CF6), // Violet
    Color(0xFF0D9488), // Teal
    Color(0xFFF59E0B), // Amber
    Color(0xFFEF5350), // Coral
    Color(0xFF172A42), // Secondary Navy
    Color(0xFF06B6D4), // Cyan
  ];

  // ---------------------------------------------------------------------------
  // Responsive Breakpoints
  // ---------------------------------------------------------------------------
  static bool isMobile(double width) => width < 680;
  static bool isTablet(double width) => width >= 680 && width < 1020;
  static bool isDesktop(double width) => width >= 1020;

  // ---------------------------------------------------------------------------
  // Typography Hierarchy (Geometric sans inherited from AppTheme + Tabular Numerals)
  // ---------------------------------------------------------------------------
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static TextStyle dashboardTitle(double width) => TextStyle(
        fontSize: isMobile(width) ? 26 : 34,
        fontWeight: FontWeight.w800,
        color: deepNavy,
        letterSpacing: -0.8,
        height: 1.15,
      );

  static TextStyle heroFinancialFigure(double width) => TextStyle(
        fontSize: isMobile(width) ? 32 : 42,
        fontWeight: FontWeight.w800,
        color: Colors.white,
        letterSpacing: -1.1,
        height: 1.08,
        fontFeatures: _tabular,
      );

  static TextStyle sectionTitle(double width) => TextStyle(
        fontSize: isMobile(width) ? 19 : 22,
        fontWeight: FontWeight.w700,
        color: textPrimary,
        letterSpacing: -0.4,
        height: 1.25,
      );

  static TextStyle chartTitle(double width) => TextStyle(
        fontSize: isMobile(width) ? 16 : 17.5,
        fontWeight: FontWeight.w700,
        color: textPrimary,
        letterSpacing: -0.25,
        height: 1.3,
      );

  static TextStyle kpiFigure(bool compact) => TextStyle(
        fontSize: compact ? 22 : 28,
        fontWeight: FontWeight.w800,
        color: textPrimary,
        letterSpacing: -0.6,
        height: 1.1,
        fontFeatures: _tabular,
      );

  static TextStyle heroSubFigure(bool compact) => TextStyle(
        fontSize: compact ? 20 : 25,
        fontWeight: FontWeight.w800,
        color: Colors.white,
        letterSpacing: -0.5,
        height: 1.12,
        fontFeatures: _tabular,
      );

  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: textSecondary,
    height: 1.45,
  );

  static const TextStyle subtitle = TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    color: textSecondary,
    height: 1.38,
  );

  static const TextStyle numericMedium = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    fontFeatures: _tabular,
  );

  static const TextStyle axisLabel = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    color: textSecondary,
    fontFeatures: _tabular,
  );

  static const TextStyle metadata = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    color: textMuted,
    height: 1.3,
  );

  // ---------------------------------------------------------------------------
  // Surface Decorations
  // ---------------------------------------------------------------------------
  static BoxDecoration navyHeroDecoration({double radius = 24}) {
    return BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          deepNavy,
          secondaryNavy,
          deepForest,
        ],
        stops: [0.0, 0.58, 1.0],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: brightGreen.withValues(alpha: 0.28),
        width: 1.1,
      ),
      boxShadow: [
        BoxShadow(
          color: deepNavy.withValues(alpha: 0.22),
          blurRadius: 24,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  static BoxDecoration navyInsetGlassDecoration({double radius = 16}) {
    return BoxDecoration(
      color: Colors.white.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.14),
        width: 1.0,
      ),
    );
  }

  static BoxDecoration slateCardDecoration({
    bool isHovered = false,
    double radius = 20,
    Color? borderColor,
    Color? backgroundColor,
  }) {
    return BoxDecoration(
      color: backgroundColor ?? cardBackground,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ??
            (isHovered ? primaryEmerald.withValues(alpha: 0.45) : border),
        width: isHovered ? 1.25 : 1.0,
      ),
      boxShadow: [
        BoxShadow(
          color: isHovered
              ? deepNavy.withValues(alpha: 0.09)
              : deepNavy.withValues(alpha: 0.035),
          blurRadius: isHovered ? 18 : 12,
          offset: Offset(0, isHovered ? 6 : 3),
        ),
      ],
    );
  }

  static BoxDecoration forestPromoDecoration({double radius = 20}) {
    return BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          deepForest,
          Color(0xFF0A3A2E),
          deepNavy,
        ],
      ),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: brightGreen.withValues(alpha: 0.35),
        width: 1.1,
      ),
      boxShadow: [
        BoxShadow(
          color: deepNavy.withValues(alpha: 0.22),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}
