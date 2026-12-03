import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../logic/document_expiry_calculator.dart';
import '../../logic/document_file_handler.dart';
import '../../models/document_category.dart';
import '../../models/document_file_reference.dart';
import '../../models/document_filter.dart';
import '../../models/financial_document.dart';
import 'vault_theme.dart';

/// Menu actions available on every document in Grid View and List View.
enum DocumentCardAction { preview, details, edit, changeCategory, delete }

/// Document summary card used in the Grid View collection.
class DocumentCard extends StatelessWidget {
  final FinancialDocument document;
  final DocumentCategory? category;
  final DocumentFileReference? fileReference;
  final DateTime? referenceNow;
  final VoidCallback onTap;
  final ValueChanged<DocumentCardAction> onAction;

  const DocumentCard({
    super.key,
    required this.document,
    required this.category,
    required this.fileReference,
    required this.onTap,
    required this.onAction,
    this.referenceNow,
  });

  @override
  Widget build(BuildContext context) {
    final status = DocumentExpiryCalculator.evaluateStatus(
      document.expiryDate,
      now: referenceNow,
    );
    final catColor = category?.accentColor ?? AppColors.primaryGreen;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: VaultTheme.cardDecoration(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                VaultTheme.buildFilePreviewTile(
                  document: document,
                  fileReference: fileReference,
                  size: 46,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        document.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: VaultTheme.textPrimary(context),
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        document.originalFileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: VaultTheme.textSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<DocumentCardAction>(
                  tooltip: 'More Options',
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    LucideIcons.moreVertical,
                    size: 17,
                    color: VaultTheme.textSecondary(context),
                  ),
                  onSelected: onAction,
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: DocumentCardAction.preview,
                      child: Row(
                        children: [
                          Icon(LucideIcons.eye, size: 15),
                          SizedBox(width: 8),
                          Text('Preview'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: DocumentCardAction.details,
                      child: Row(
                        children: [
                          Icon(LucideIcons.info, size: 15),
                          SizedBox(width: 8),
                          Text('View Details'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: DocumentCardAction.edit,
                      child: Row(
                        children: [
                          Icon(LucideIcons.pencil, size: 15),
                          SizedBox(width: 8),
                          Text('Edit Metadata'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: DocumentCardAction.changeCategory,
                      child: Row(
                        children: [
                          Icon(LucideIcons.folderInput, size: 15),
                          SizedBox(width: 8),
                          Text('Change Category'),
                        ],
                      ),
                    ),
                    PopupMenuDivider(),
                    PopupMenuItem(
                      value: DocumentCardAction.delete,
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.trash2,
                            size: 15,
                            color: Color(0xFFDC2626),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Delete',
                            style: TextStyle(color: Color(0xFFDC2626)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Category, Demo marker (when sample), & Expiry badge (omitted if No Expiry Date)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3.5,
                  ),
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        category?.icon ?? LucideIcons.folder,
                        size: 11.5,
                        color: catColor,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          category?.name ?? 'Other Documents',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: catColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (status != DocumentExpiryStatus.noExpiry)
                  VaultTheme.buildStatusBadge(status, omitWhenNoExpiry: true),
                if (document.isSampleDemo)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3.5,
                    ),
                    decoration: BoxDecoration(
                      color: VaultTheme.subtleBg(context),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: VaultTheme.borderColor(context),
                      ),
                    ),
                    child: Text(
                      'Sample Demo',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: VaultTheme.textSecondary(context),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Metadata footer
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                if (document.institutionName != null)
                  _metaChip(
                    context,
                    LucideIcons.building2,
                    document.institutionName!,
                  ),
                if (document.documentDate != null)
                  _metaChip(
                    context,
                    LucideIcons.calendar,
                    DocumentExpiryCalculator.formatShortDate(
                      document.documentDate,
                    ),
                  ),
                _metaChip(
                  context,
                  LucideIcons.hardDrive,
                  DocumentFileHandler.formatFileSize(document.fileSizeBytes),
                ),
              ],
            ),

            if (document.expiryDate != null) ...[
              const SizedBox(height: 8),
              Text(
                'Expiry: ${DocumentExpiryCalculator.formatShortDate(document.expiryDate)} · ${DocumentExpiryCalculator.relativeExpiryText(document.expiryDate, now: referenceNow)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: status == DocumentExpiryStatus.expired
                      ? const Color(0xFFB91C1C)
                      : (status == DocumentExpiryStatus.expiringSoon
                            ? const Color(0xFFB45309)
                            : VaultTheme.textSecondary(context)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _metaChip(BuildContext context, IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: VaultTheme.textSecondary(context)),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: VaultTheme.textSecondary(context),
            ),
          ),
        ),
      ],
    );
  }
}
