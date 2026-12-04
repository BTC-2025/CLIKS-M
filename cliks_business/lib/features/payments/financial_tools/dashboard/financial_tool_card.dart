import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../navigation/financial_tools_route.dart';

/// Individual hub card for launching one internal Financial Tools workspace.
class FinancialToolCard extends StatelessWidget {
  final FinancialToolDefinition tool;
  final VoidCallback onOpenTool;

  const FinancialToolCard({
    super.key,
    required this.tool,
    required this.onOpenTool,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1E293B) : AppColors.cardBackground;
    final subtleBg = isDark ? const Color(0xFF273449) : const Color(0xFFF8FAFC);
    final border = isDark ? const Color(0xFF334155) : AppColors.border;
    final textPrimary = isDark ? const Color(0xFFF1F5F9) : AppColors.darkText;
    final textSecondary = isDark
        ? const Color(0xFF94A3B8)
        : AppColors.secondaryText;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: tool.accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(tool.icon, size: 20, color: tool.accentColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tool.accentColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        tool.category.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: tool.accentColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tool.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            tool.description,
            style: TextStyle(fontSize: 12.5, color: textSecondary, height: 1.4),
          ),
          const SizedBox(height: 12),

          // Small visual preview specific to each tool type (illustrative UI preview)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: subtleBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border),
            ),
            child: _MiniToolPreviewGraphic(tool: tool),
          ),
          const SizedBox(height: 12),

          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: tool.highlights
                .map(
                  (h) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: subtleBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: border),
                    ),
                    child: Text(
                      h,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: textPrimary,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          if (tool.footerNote != null) ...[
            const SizedBox(height: 8),
            Text(
              tool.footerNote!,
              style: TextStyle(
                fontSize: 11,
                fontStyle: FontStyle.italic,
                color: textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onOpenTool,
              icon: const Icon(LucideIcons.arrowRight, size: 15),
              label: Text(
                tool.buttonLabel,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniToolPreviewGraphic extends StatelessWidget {
  final FinancialToolDefinition tool;

  const _MiniToolPreviewGraphic({required this.tool});

  @override
  Widget build(BuildContext context) {
    final textSecondary = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF94A3B8)
        : AppColors.secondaryText;

    return Row(
      children: [
        SizedBox(
          width: 72,
          height: 32,
          child: CustomPaint(
            painter: _MiniSparkPainter(
              toolId: tool.id,
              accent: tool.accentColor,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            _captionFor(tool.id),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  String _captionFor(FinancialToolId id) {
    switch (id) {
      case FinancialToolId.simulator:
        return 'Illustrative preview: Cash vs EMI cash-flow buffer';
      case FinancialToolId.inflationCalculator:
        return 'Illustrative preview: Cost rise vs purchasing power';
      case FinancialToolId.retirementPlanner:
        return 'Illustrative preview: Long-horizon corpus curve';
      case FinancialToolId.portfolioRebalancing:
        return 'Illustrative preview: Current vs target weight split';
      case FinancialToolId.sipCalculator:
        return 'Illustrative preview: Compounding returns trajectory';
      case FinancialToolId.documentVault:
        return 'Illustrative preview: Category buckets & expiry tags';
    }
  }
}

class _MiniSparkPainter extends CustomPainter {
  final FinancialToolId toolId;
  final Color accent;

  const _MiniSparkPainter({required this.toolId, required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = accent.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    switch (toolId) {
      case FinancialToolId.sipCalculator:
      case FinancialToolId.retirementPlanner:
        final path = Path()
          ..moveTo(2, size.height - 4)
          ..quadraticBezierTo(
            size.width * 0.45,
            size.height * 0.72,
            size.width - 2,
            4,
          );
        final area = Path.from(path)
          ..lineTo(size.width - 2, size.height - 2)
          ..lineTo(2, size.height - 2)
          ..close();
        canvas.drawPath(area, fillPaint);
        canvas.drawPath(path, strokePaint);
        break;
      case FinancialToolId.inflationCalculator:
        final up = Path()
          ..moveTo(2, size.height - 8)
          ..lineTo(size.width * 0.5, size.height * 0.48)
          ..lineTo(size.width - 2, 4);
        final down = Path()
          ..moveTo(2, 10)
          ..lineTo(size.width * 0.5, size.height * 0.62)
          ..lineTo(size.width - 2, size.height - 4);
        canvas.drawPath(up, strokePaint);
        canvas.drawPath(
          down,
          Paint()
            ..color = const Color(0xFFD97706)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
        break;
      case FinancialToolId.portfolioRebalancing:
        final center = Offset(size.width * 0.5, size.height * 0.5);
        final rect = Rect.fromCircle(center: center, radius: 13);
        final ring = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5;
        canvas.drawArc(rect, -1.5, 2.5, false, ring..color = accent);
        canvas.drawArc(
          rect,
          1.1,
          2.1,
          false,
          ring..color = const Color(0xFF059669),
        );
        canvas.drawArc(
          rect,
          3.3,
          1.4,
          false,
          ring..color = const Color(0xFFD97706),
        );
        break;
      case FinancialToolId.simulator:
      case FinancialToolId.documentVault:
        final heights = toolId == FinancialToolId.simulator
            ? [0.9, 0.55, 0.75, 0.45]
            : [0.8, 0.65, 0.9, 0.5];
        final barW = (size.width - 18) / heights.length;
        for (int i = 0; i < heights.length; i++) {
          final h = (size.height - 4) * heights[i];
          final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(2 + i * (barW + 4), size.height - h - 2, barW, h),
            const Radius.circular(3),
          );
          canvas.drawRRect(
            rect,
            Paint()..color = i.isEven ? accent : accent.withValues(alpha: 0.45),
          );
        }
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _MiniSparkPainter oldDelegate) =>
      oldDelegate.toolId != toolId || oldDelegate.accent != accent;
}
