import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../logic/document_expiry_calculator.dart';
import '../../logic/document_file_handler.dart';
import '../../models/document_category.dart';
import '../../models/document_file_reference.dart';
import '../../models/financial_document.dart';
import 'vault_theme.dart';

/// Opens the View Document Details dialog with masked sensitive reference numbers.
Future<void> showDocumentDetailsDialog(
  BuildContext context, {
  required FinancialDocument document,
  required DocumentCategory? category,
  required DocumentFileReference? fileReference,
  required VoidCallback onPreview,
  required VoidCallback onEditDetails,
  DateTime? referenceNow,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _DocumentDetailsDialog(
      document: document,
      category: category,
      fileReference: fileReference,
      onPreview: onPreview,
      onEditDetails: onEditDetails,
      referenceNow: referenceNow,
    ),
  );
}

class _DocumentDetailsDialog extends StatefulWidget {
  final FinancialDocument document;
  final DocumentCategory? category;
  final DocumentFileReference? fileReference;
  final VoidCallback onPreview;
  final VoidCallback onEditDetails;
  final DateTime? referenceNow;

  const _DocumentDetailsDialog({
    required this.document,
    required this.category,
    required this.fileReference,
    required this.onPreview,
    required this.onEditDetails,
    this.referenceNow,
  });

  @override
  State<_DocumentDetailsDialog> createState() => _DocumentDetailsDialogState();
}

class _DocumentDetailsDialogState extends State<_DocumentDetailsDialog> {
  bool _revealReference = false;

  @override
  Widget build(BuildContext context) {
    final doc = widget.document;
    final status = DocumentExpiryCalculator.evaluateStatus(
      doc.expiryDate,
      now: widget.referenceNow,
    );
    final refMasked = doc.maskedReferenceNumber;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 560,
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  VaultTheme.buildFilePreviewTile(
                    document: doc,
                    fileReference: widget.fileReference,
                    size: 48,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doc.title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          doc.originalFileName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: VaultTheme.textSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  VaultTheme.buildStatusBadge(status),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: VaultTheme.subtleBg(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: VaultTheme.borderColor(context),
                      ),
                    ),
                    child: Text(
                      doc.isSampleDemo
                          ? 'Sample Demo (No Attached File)'
                          : 'Temporary Session File',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: VaultTheme.textSecondary(context),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _row(
                        context,
                        'Category',
                        widget.category?.name ?? 'Other Documents',
                      ),
                      _row(
                        context,
                        'Institution',
                        doc.institutionName ?? 'Not specified',
                      ),
                      _row(
                        context,
                        'File Type',
                        '${doc.fileExtension.toUpperCase()}${doc.mimeType != null ? ' (${doc.mimeType})' : ''}',
                      ),
                      _row(
                        context,
                        'File Size',
                        DocumentFileHandler.formatFileSize(doc.fileSizeBytes),
                      ),
                      _row(
                        context,
                        'Document Date',
                        doc.documentDate != null
                            ? DocumentExpiryCalculator.formatShortDate(
                                doc.documentDate,
                              )
                            : 'Not set',
                      ),
                      _row(
                        context,
                        'Expiry Date',
                        doc.expiryDate != null
                            ? '${DocumentExpiryCalculator.formatShortDate(doc.expiryDate)} (${DocumentExpiryCalculator.relativeExpiryText(doc.expiryDate, now: widget.referenceNow)})'
                            : 'No Expiry Date',
                      ),
                      if (refMasked != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 132,
                                child: Text(
                                  'Reference Number',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: VaultTheme.textSecondary(context),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  _revealReference
                                      ? doc.referenceNumber!
                                      : refMasked,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => setState(
                                  () => _revealReference = !_revealReference,
                                ),
                                icon: Icon(
                                  _revealReference
                                      ? LucideIcons.eyeOff
                                      : LucideIcons.eye,
                                  size: 14,
                                ),
                                label: Text(
                                  _revealReference ? 'Hide' : 'Reveal',
                                  style: const TextStyle(fontSize: 11.5),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        _row(context, 'Reference Number', 'Not specified'),
                      _row(
                        context,
                        'Added Date',
                        DocumentExpiryCalculator.formatReadableDate(
                          doc.createdAt,
                        ),
                      ),
                      _row(
                        context,
                        'Last Updated',
                        DocumentExpiryCalculator.formatReadableDate(
                          doc.updatedAt,
                        ),
                      ),
                      if (doc.tags.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Tags',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: VaultTheme.textSecondary(context),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: doc.tags
                              .map(
                                (tag) => Chip(
                                  label: Text(
                                    tag,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      if (doc.notes != null && doc.notes!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          'Notes',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: VaultTheme.textSecondary(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: VaultTheme.subtleBg(context),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: VaultTheme.borderColor(context),
                            ),
                          ),
                          child: Text(
                            doc.notes!,
                            style: const TextStyle(fontSize: 12.5, height: 1.4),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onEditDetails();
                    },
                    icon: const Icon(LucideIcons.pencil, size: 15),
                    label: const Text('Edit Details'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onPreview();
                    },
                    icon: const Icon(LucideIcons.eye, size: 15),
                    label: const Text('Preview'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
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
