import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../navigation/financial_tools_route.dart';

/// Lightweight **Explore Your Financial Toolkit** illustrative visual previews.
///
/// Clearly communicates hypothetical examples rather than live user balances.
class FinancialToolsPreviewCharts extends StatelessWidget {
  final ValueChanged<FinancialToolId> onOpenTool;

  const FinancialToolsPreviewCharts({super.key, required this.onOpenTool});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : AppColors.cardBackground;
    final border = isDark ? const Color(0xFF334155) : AppColors.border;
    final textPrimary = isDark ? const Color(0xFFF1F5F9) : AppColors.darkText;
    final textSecondary = isDark
        ? const Color(0xFF94A3B8)
        : AppColors.secondaryText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    LucideIcons.sparkles,
                    size: 17,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Explore Your Financial Toolkit',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 3.5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text(
                  'Illustrative Examples Only',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryGreen,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Sample visual previews demonstrating what each tool calculates. Select any preview to open its full interactive workspace.',
            style: TextStyle(fontSize: 12.5, color: textSecondary),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final int cols;
              if (w >= 960) {
                cols = 3;
              } else if (w >= 580) {
                cols = 2;
              } else {
                cols = 1;
              }
              const spacing = 12.0;
              final itemW = (w - spacing * (cols - 1)) / cols;

              final items = [
                _PreviewCard(
                  title: 'Investment Growth Preview',
                  subtitle: 'Example: SIP vs Retirement compounding over 15Y',
                  accent: const Color(0xFF059669),
                  graphic: SizedBox(
                    height: 76,
                    width: double.infinity,
                    child: CustomPaint(painter: _GrowthCurvePreviewPainter()),
                  ),
                  onTap: () => onOpenTool(FinancialToolId.sipCalculator),
                ),
                _PreviewCard(
                  title: 'Inflation Impact Preview',
                  subtitle: 'Example: ₹1,00,000 item at 4%, 6%, 8% inflation',
                  accent: const Color(0xFF0D5BD7),
                  graphic: SizedBox(
                    height: 76,
                    width: double.infinity,
                    child: CustomPaint(painter: _InflationBarsPreviewPainter()),
                  ),
                  onTap: () => onOpenTool(FinancialToolId.inflationCalculator),
                ),
                _PreviewCard(
                  title: 'Portfolio Allocation Preview',
                  subtitle: 'Example: Current vs target equity & debt weights',
                  accent: const Color(0xFF7B61FF),
                  graphic: SizedBox(
                    height: 76,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _AllocationDonutPreviewPainter(),
                    ),
                  ),
                  onTap: () => onOpenTool(FinancialToolId.portfolioRebalancing),
                ),
                _PreviewCard(
                  title: 'Financial Simulation Preview',
                  subtitle: 'Example: Liquid cash before vs after a purchase',
                  accent: AppColors.primaryGreen,
                  graphic: _SimulationBarsPreview(textPrimary: textPrimary),
                  onTap: () => onOpenTool(FinancialToolId.simulator),
                ),
                _PreviewCard(
                  title: 'Document Organization Preview',
                  subtitle: 'Example: Organized personal financial folders',
                  accent: const Color(0xFFD97706),
                  graphic: _DocumentCategoriesPreview(textPrimary: textPrimary),
                  onTap: () => onOpenTool(FinancialToolId.documentVault),
                ),
              ];

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: items
                    .map((item) => SizedBox(width: itemW, child: item))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color accent;
  final Widget graphic;
  final VoidCallback onTap;

  const _PreviewCard({
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.graphic,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF273449) : const Color(0xFFF8FAFC);
    final border = isDark ? const Color(0xFF334155) : AppColors.border;
    final textPrimary = isDark ? const Color(0xFFF1F5F9) : AppColors.darkText;
    final textSecondary = isDark
        ? const Color(0xFF94A3B8)
        : AppColors.secondaryText;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: textPrimary,
                    ),
                  ),
                ),
                Icon(LucideIcons.arrowUpRight, size: 15, color: accent),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: textSecondary),
            ),
            const SizedBox(height: 12),
            graphic,
          ],
        ),
      ),
    );
  }
}

class _GrowthCurvePreviewPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final baseLine = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height - 4),
      Offset(size.width, size.height - 4),
      baseLine,
    );

    final investedPath = Path()
      ..moveTo(4, size.height - 6)
      ..lineTo(size.width - 4, size.height * 0.56);
    canvas.drawPath(
      investedPath,
      Paint()
        ..color = const Color(0xFF0F172A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final growthPath = Path()
      ..moveTo(4, size.height - 6)
      ..quadraticBezierTo(
        size.width * 0.52,
        size.height * 0.65,
        size.width - 4,
        8,
      );
    final area = Path.from(growthPath)
      ..lineTo(size.width - 4, size.height - 4)
      ..lineTo(4, size.height - 4)
      ..close();
    canvas.drawPath(
      area,
      Paint()..color = const Color(0xFF059669).withValues(alpha: 0.16),
    );
    canvas.drawPath(
      growthPath,
      Paint()
        ..color = const Color(0xFF059669)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _InflationBarsPreviewPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const colors = [
      Color(0xFF94A3B8),
      Color(0xFF3B82F6),
      Color(0xFF0D5BD7),
      Color(0xFFD97706),
    ];
    const heights = [0.42, 0.58, 0.74, 0.92];
    final barW = (size.width - 44) / 4;
    for (int i = 0; i < 4; i++) {
      final h = (size.height - 10) * heights[i];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(8 + i * (barW + 10), size.height - h - 4, barW, h),
          const Radius.circular(5),
        ),
        Paint()..color = colors[i],
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AllocationDonutPreviewPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final rect = Rect.fromCircle(center: center, radius: 26);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    canvas.drawArc(
      rect,
      -1.5,
      2.7,
      false,
      stroke..color = const Color(0xFF7B61FF),
    );
    canvas.drawArc(
      rect,
      1.3,
      1.9,
      false,
      stroke..color = const Color(0xFF059669),
    );
    canvas.drawArc(
      rect,
      3.3,
      1.4,
      false,
      stroke..color = const Color(0xFFF59E0B),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SimulationBarsPreview extends StatelessWidget {
  final Color textPrimary;

  const _SimulationBarsPreview({required this.textPrimary});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _bar('Cash Before (Example)', 0.88, const Color(0xFF059669)),
        const SizedBox(height: 10),
        _bar('Cash After (Example)', 0.52, const Color(0xFFD97706)),
      ],
    );
  }

  Widget _bar(String label, double ratio, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
        ),
        const SizedBox(height: 3),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: color.withValues(alpha: 0.14),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _DocumentCategoriesPreview extends StatelessWidget {
  final Color textPrimary;

  const _DocumentCategoriesPreview({required this.textPrimary});

  @override
  Widget build(BuildContext context) {
    const items = [
      (LucideIcons.landmark, 'Bank', Color(0xFF0D5BD7)),
      (LucideIcons.shieldCheck, 'Insurance', Color(0xFF059669)),
      (LucideIcons.fileSignature, 'Loans', Color(0xFF7B61FF)),
      (LucideIcons.fileSpreadsheet, 'Taxes', Color(0xFFD97706)),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: item.$3.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.$1, size: 12.5, color: item.$3),
              const SizedBox(width: 5),
              Text(
                item.$2,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: textPrimary,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
