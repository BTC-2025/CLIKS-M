import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../logic/document_expiry_calculator.dart';
import '../../models/document_file_reference.dart';
import '../../models/document_filter.dart';
import '../../models/financial_document.dart';

/// Shared theme tokens, status badges, file-type icons, and dialogs for Document Vault.
class VaultTheme {
  VaultTheme._();

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color canvasBg(BuildContext context) =>
      isDark(context) ? const Color(0xFF0F172A) : AppColors.background;

  static Color cardBg(BuildContext context) =>
      isDark(context) ? const Color(0xFF1E293B) : AppColors.cardBackground;

  static Color subtleBg(BuildContext context) =>
      isDark(context) ? const Color(0xFF273449) : const Color(0xFFF8FAFC);

  static Color borderColor(BuildContext context) =>
      isDark(context) ? const Color(0xFF334155) : AppColors.border;

  static Color textPrimary(BuildContext context) =>
      isDark(context) ? const Color(0xFFF1F5F9) : AppColors.darkText;

  static Color textSecondary(BuildContext context) =>
      isDark(context) ? const Color(0xFF94A3B8) : AppColors.secondaryText;

  static BoxDecoration cardDecoration(
    BuildContext context, {
    Color? border,
    Color? background,
    double radius = 16,
  }) {
    return BoxDecoration(
      color: background ?? cardBg(context),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border ?? borderColor(context)),
      boxShadow: isDark(context)
          ? null
          : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
    );
  }

  /// Resolves icon and accent color uniformly by [DocumentFileKind].
  static ({IconData icon, Color color, String shortLabel}) fileVisual(
    DocumentFileKind kind,
    String extension,
  ) {
    final extUpper = extension.trim().toUpperCase();
    switch (kind) {
      case DocumentFileKind.pdf:
        return (
          icon: LucideIcons.fileText,
          color: const Color(0xFFDC2626),
          shortLabel: extUpper.isEmpty ? 'PDF' : extUpper,
        );
      case DocumentFileKind.image:
        return (
          icon: LucideIcons.image,
          color: const Color(0xFF2563EB),
          shortLabel: extUpper.isEmpty ? 'IMG' : extUpper,
        );
      case DocumentFileKind.word:
        return (
          icon: LucideIcons.fileText,
          color: const Color(0xFF4F46E5),
          shortLabel: extUpper.isEmpty ? 'DOC' : extUpper,
        );
      case DocumentFileKind.spreadsheet:
        return (
          icon: LucideIcons.table,
          color: const Color(0xFF059669),
          shortLabel: extUpper.isEmpty ? 'XLS' : extUpper,
        );
      case DocumentFileKind.unknown:
        return (
          icon: LucideIcons.file,
          color: const Color(0xFF64748B),
          shortLabel: extUpper.isEmpty ? 'FILE' : extUpper,
        );
    }
  }

  /// Visual color palette for expiry status indicators.
  static ({Color fg, Color bg, IconData icon}) statusVisual(
    DocumentExpiryStatus status,
  ) {
    switch (status) {
      case DocumentExpiryStatus.active:
        return (
          fg: const Color(0xFF15803D),
          bg: const Color(0xFFDCFCE7),
          icon: LucideIcons.checkCircle2,
        );
      case DocumentExpiryStatus.expiringSoon:
        return (
          fg: const Color(0xFFB45309),
          bg: const Color(0xFFFEF3C7),
          icon: LucideIcons.clock,
        );
      case DocumentExpiryStatus.expired:
        return (
          fg: const Color(0xFFB91C1C),
          bg: const Color(0xFFFEE2E2),
          icon: LucideIcons.alertTriangle,
        );
      case DocumentExpiryStatus.noExpiry:
        return (
          fg: const Color(0xFF475569),
          bg: const Color(0xFFF1F5F9),
          icon: LucideIcons.minus,
        );
    }
  }

  /// Renders an expiry status pill badge. Returns [SizedBox.shrink] if [omitWhenNoExpiry] is true.
  static Widget buildStatusBadge(
    DocumentExpiryStatus status, {
    bool omitWhenNoExpiry = false,
  }) {
    if (omitWhenNoExpiry && status == DocumentExpiryStatus.noExpiry) {
      return const SizedBox.shrink();
    }
    final visual = statusVisual(status);
    final label = DocumentExpiryCalculator.statusLabel(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: visual.bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(visual.icon, size: 11.5, color: visual.fg),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: visual.fg,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Renders a thumbnail for attached image bytes, or a clean file-type icon tile.
  static Widget buildFilePreviewTile({
    required FinancialDocument document,
    required DocumentFileReference? fileReference,
    double size = 44,
  }) {
    final visual = fileVisual(document.fileKind, document.fileExtension);
    if (document.fileKind == DocumentFileKind.image &&
        fileReference != null &&
        fileReference.hasBytes) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(11),
        child: Container(
          width: size,
          height: size,
          color: visual.color.withValues(alpha: 0.08),
          child: Image.memory(
            fileReference.bytes!,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Center(
              child: Icon(visual.icon, color: visual.color, size: size * 0.48),
            ),
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: visual.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: visual.color.withValues(alpha: 0.22)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(visual.icon, size: size * 0.43, color: visual.color),
          if (size >= 40)
            Text(
              visual.shortLabel,
              style: TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w800,
                color: visual.color,
              ),
            ),
        ],
      ),
    );
  }

  /// Opens the standard Cliks Material date picker.
  static Future<DateTime?> pickVaultDate(
    BuildContext context, {
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
  }) {
    final now = DateTime.now();
    return showDatePicker(
      context: context,
      initialDate: initialDate ?? now,
      firstDate: firstDate ?? DateTime(1970),
      lastDate: lastDate ?? DateTime(now.year + 50),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: Theme.of(ctx).colorScheme.copyWith(
              primary: AppColors.primaryGreen,
              onPrimary: Colors.white,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }

  /// Shows the confirmation dialog required before deleting a single session document.
  static Future<bool> confirmDeleteDocument(
    BuildContext context,
    FinancialDocument document,
  ) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(LucideIcons.trash2, size: 19, color: Color(0xFFDC2626)),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Delete Document?',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Are you sure you want to remove this document from the current session's vault?",
              style: TextStyle(fontSize: 13.5, height: 1.4),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: subtleBg(ctx),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: borderColor(ctx)),
              ),
              child: Text(
                document.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
