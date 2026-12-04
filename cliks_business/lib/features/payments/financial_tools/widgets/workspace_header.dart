import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../navigation/financial_tools_route.dart';
import 'back_to_tools_button.dart';
import 'financial_tool_breadcrumb.dart';

/// Sticky workspace chrome bar displaying breadcrumb, Back to Financial Tools button,
/// and active tool title/description above the tool's workspace.
class WorkspaceHeader extends StatelessWidget {
  final FinancialToolDefinition tool;
  final VoidCallback onBackToDashboard;

  const WorkspaceHeader({
    super.key,
    required this.tool,
    required this.onBackToDashboard,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF1E293B) : AppColors.cardBackground;
    final border = isDark ? const Color(0xFF334155) : AppColors.border;
    final textPrimary = isDark ? const Color(0xFFF1F5F9) : AppColors.darkText;
    final textSecondary = isDark
        ? const Color(0xFF94A3B8)
        : AppColors.secondaryText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        border: Border(bottom: BorderSide(color: border)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 720;
          final backBtn = BackToToolsButton(onPressed: onBackToDashboard);

          final infoColumn = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FinancialToolBreadcrumb(
                toolTitle: tool.title,
                onTapFinancialTools: onBackToDashboard,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: tool.accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(tool.icon, size: 15, color: tool.accentColor),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      tool.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                tool.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: textSecondary,
                  height: 1.35,
                ),
              ),
            ],
          );

          if (isNarrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [backBtn, const SizedBox(height: 8), infoColumn],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: infoColumn),
              const SizedBox(width: 14),
              backBtn,
            ],
          );
        },
      ),
    );
  }
}
