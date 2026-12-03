import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../logic/document_expiry_calculator.dart';
import '../../logic/document_file_handler.dart';
import '../../models/document_category.dart';
import '../../models/document_file_reference.dart';
import '../../models/financial_document.dart';
import '../widgets/vault_theme.dart';

/// Opens a responsive Document Preview modal displaying image previews when bytes
/// exist and honest prototype messaging + metadata for PDF/Word/Spreadsheet files.
Future<void> showDocumentPreviewPage(
  BuildContext context, {
  required FinancialDocument document,
  required DocumentCategory? category,
  required DocumentFileReference? fileReference,
  required VoidCallback onOpenDetails,
  required VoidCallback onEditMetadata,
  DateTime? referenceNow,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => DocumentPreviewPage(
      document: document,
      category: category,
      fileReference: fileReference,
      onOpenDetails: onOpenDetails,
      onEditMetadata: onEditMetadata,
      referenceNow: referenceNow,
    ),
  );
}

/// Standalone responsive preview view for Personal Financial Document Vault entries.
class DocumentPreviewPage extends StatelessWidget {
  final FinancialDocument document;
  final DocumentCategory? category;
  final DocumentFileReference? fileReference;
  final VoidCallback onOpenDetails;
  final VoidCallback onEditMetadata;
  final DateTime? referenceNow;

  const DocumentPreviewPage({
    super.key,
    required this.document,
    required this.category,
    required this.fileReference,
    required this.onOpenDetails,
    required this.onEditMetadata,
    this.referenceNow,
  });

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).size;
    final maxWidth = media.width < 820 ? media.width - 20 : 780.0;
    final visual = VaultTheme.fileVisual(
      document.fileKind,
      document.fileExtension,
    );
    final status = DocumentExpiryCalculator.evaluateStatus(
      document.expiryDate,
      now: referenceNow,
    );

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: media.height * 0.9,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Preview Header (Title, Category, File Type, Actions, Close; NO full path)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: visual.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(visual.icon, size: 20, color: visual.color),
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
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Text(
                              category?.name ?? 'Other Documents',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryGreen,
                              ),
                            ),
                            Text(
                              '· ${visual.shortLabel} · ${DocumentFileHandler.formatFileSize(document.fileSizeBytes)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: VaultTheme.textSecondary(context),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close Preview',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x, size: 19),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              Expanded(child: _buildPreviewContent(context, visual, status)),

              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onOpenDetails();
                    },
                    icon: const Icon(LucideIcons.info, size: 15),
                    label: const Text('View Details'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onEditMetadata();
                    },
                    icon: const Icon(LucideIcons.pencil, size: 15),
                    label: const Text('Edit Metadata'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewContent(
    BuildContext context,
    ({IconData icon, Color color, String shortLabel}) visual,
    dynamic status,
  ) {
    final kind = document.fileKind;
    final hasImageBytes =
        kind == DocumentFileKind.image &&
        fileReference != null &&
        fileReference!.hasBytes;

    if (hasImageBytes) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: VaultTheme.subtleBg(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: VaultTheme.borderColor(context)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Center(
                  child: Image.memory(
                    fileReference!.bytes!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => _buildFallbackNotice(
                      context,
                      visual: visual,
                      heading: 'Unable to render image preview',
                      message:
                          'The selected image bytes could not be decoded in this browser or device view.',
                    ),
                  ),
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              color: VaultTheme.cardBg(context),
              child: Text(
                'Pinch or scroll to zoom · ${document.originalFileName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: VaultTheme.textSecondary(context),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final String heading;
    final String message;
    if (document.isSampleDemo || fileReference == null) {
      heading = 'Sample Demo Metadata Entry';
      message =
          'No physical file is attached to this sample demonstration record. Select an image via Upload Document to preview an actual file.';
    } else if (kind == DocumentFileKind.pdf) {
      heading = 'PDF Preview Not Available in Prototype';
      message =
          'PDF rendering is not available in this UI-only prototype. The selected PDF (${document.originalFileName}) is held temporarily in session memory; review its metadata below.';
    } else {
      heading = 'In-App Preview Unavailable for ${visual.shortLabel}';
      message =
          'In-app preview is unavailable for ${visual.shortLabel} (${document.fileKind.name}) spreadsheets and Word documents in this prototype. Review the metadata below.';
    }

    return SingleChildScrollView(
      child: _buildFallbackNotice(
        context,
        visual: visual,
        heading: heading,
        message: message,
      ),
    );
  }

  Widget _buildFallbackNotice(
    BuildContext context, {
    required ({IconData icon, Color color, String shortLabel}) visual,
    required String heading,
    required String message,
  }) {
    final status = DocumentExpiryCalculator.evaluateStatus(
      document.expiryDate,
      now: referenceNow,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: VaultTheme.subtleBg(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: VaultTheme.borderColor(context)),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: visual.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(visual.icon, size: 30, color: visual.color),
          ),
          const SizedBox(height: 12),
          Text(
            heading,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: VaultTheme.textPrimary(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: VaultTheme.textSecondary(context),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: VaultTheme.cardDecoration(context, radius: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _metaLine(context, 'File Name', document.originalFileName),
                _metaLine(
                  context,
                  'Category',
                  category?.name ?? 'Other Documents',
                ),
                _metaLine(
                  context,
                  'Institution',
                  document.institutionName ?? 'Not specified',
                ),
                _metaLine(
                  context,
                  'Document Date',
                  document.documentDate != null
                      ? DocumentExpiryCalculator.formatShortDate(
                          document.documentDate,
                        )
                      : 'Not specified',
                ),
                _metaLine(
                  context,
                  'Expiry Date',
                  document.expiryDate != null
                      ? '${DocumentExpiryCalculator.formatShortDate(document.expiryDate)} (${DocumentExpiryCalculator.statusLabel(status)})'
                      : 'No Expiry Date',
                ),
                _metaLine(
                  context,
                  'File Size',
                  DocumentFileHandler.formatFileSize(document.fileSizeBytes),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaLine(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: VaultTheme.textSecondary(context),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
