import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../logic/document_expiry_calculator.dart';
import '../../logic/document_file_handler.dart';
import '../../logic/document_vault_controller.dart';
import '../../models/document_category.dart';
import '../../models/document_file_reference.dart';
import 'vault_theme.dart';

/// Polished Upload Document dialog with single/multi-file selection, validation, and review summary.
class DocumentUploadDialog extends StatefulWidget {
  final List<DocumentCategory> categories;
  final String? initialCategoryId;
  final DocumentFileHandler fileHandler;

  const DocumentUploadDialog({
    super.key,
    required this.categories,
    required this.fileHandler,
    this.initialCategoryId,
  });

  @override
  State<DocumentUploadDialog> createState() => _DocumentUploadDialogState();
}

class _QueuedUploadItem {
  final DocumentFileReference fileReference;
  final TextEditingController titleController;
  String categoryId;

  _QueuedUploadItem({
    required this.fileReference,
    required this.titleController,
    required this.categoryId,
  });
}

class _DocumentUploadDialogState extends State<DocumentUploadDialog> {
  final List<_QueuedUploadItem> _queued = [];
  final List<String> _validationErrors = [];
  bool _isPicking = false;
  bool _showReviewStep = false;
  String? _formError;

  late String _defaultCategoryId;
  final TextEditingController _institutionController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();
  final TextEditingController _tagsController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  DateTime? _documentDate;
  DateTime? _expiryDate;

  @override
  void initState() {
    super.initState();
    _defaultCategoryId =
        widget.initialCategoryId ??
        (widget.categories.isNotEmpty
            ? widget.categories.first.id
            : DocumentCategoryDefaults.otherDocumentsId);
  }

  @override
  void dispose() {
    for (final item in _queued) {
      item.titleController.dispose();
    }
    _institutionController.dispose();
    _referenceController.dispose();
    _tagsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _cancelDialog() {
    for (final item in _queued) {
      item.fileReference.dispose();
    }
    Navigator.of(context).pop(null);
  }

  Future<void> _selectFiles() async {
    setState(() {
      _isPicking = true;
      _validationErrors.clear();
      _formError = null;
    });

    final batch = await widget.fileHandler.pickAndValidateFiles(
      allowMultiple: true,
    );

    if (!mounted) return;
    setState(() {
      _isPicking = false;
      if (batch.pickerError != null) {
        _validationErrors.add(batch.pickerError!);
        return;
      }
      if (batch.cancelled) {
        return;
      }
      for (final result in batch.items) {
        if (result.isValid && result.fileReference != null) {
          _queued.add(
            _QueuedUploadItem(
              fileReference: result.fileReference!,
              titleController: TextEditingController(
                text: result.suggestedTitle ?? result.fileReference!.fileName,
              ),
              categoryId: _defaultCategoryId,
            ),
          );
        } else if (result.errorMessage != null) {
          _validationErrors.add(result.errorMessage!);
        }
      }
    });
  }

  void _removeQueued(int index) {
    setState(() {
      final item = _queued.removeAt(index);
      item.fileReference.dispose();
      item.titleController.dispose();
      if (_queued.isEmpty) {
        _showReviewStep = false;
      }
    });
  }

  void _proceedToReview() {
    if (_queued.isEmpty) {
      setState(() {
        _formError = 'Please select at least one valid document to continue.';
      });
      return;
    }
    for (final item in _queued) {
      if (item.titleController.text.trim().isEmpty) {
        setState(() {
          _formError = 'Every selected document requires a Document Title.';
        });
        return;
      }
    }
    setState(() {
      _formError = null;
      _showReviewStep = true;
    });
  }

  void _confirmAddToVault() {
    final parsedTags = _tagsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final drafts = _queued
        .map(
          (item) => NewVaultDocumentDraft(
            title: item.titleController.text.trim(),
            categoryId: item.categoryId,
            fileReference: item.fileReference,
            institutionName: _institutionController.text,
            referenceNumber: _referenceController.text,
            documentDate: _documentDate,
            expiryDate: _expiryDate,
            tags: parsedTags,
            notes: _notesController.text,
          ),
        )
        .toList();

    Navigator.of(context).pop(drafts);
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final maxDialogWidth = screenWidth < 680 ? screenWidth - 24 : 640.0;
    final catMap = {for (final c in widget.categories) c.id: c};

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxDialogWidth,
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      LucideIcons.upload,
                      size: 18,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _showReviewStep
                              ? 'Review & Confirm Upload'
                              : 'Upload Document',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Session-only prototype · Max 25 MB per file (PDF, JPG, PNG, DOC, XLS)',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: VaultTheme.textSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: _cancelDialog,
                    icon: const Icon(LucideIcons.x, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: SingleChildScrollView(
                  child: _showReviewStep
                      ? _buildReviewBody(context, catMap)
                      : _buildFormBody(context),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (_showReviewStep)
                    TextButton(
                      onPressed: () => setState(() => _showReviewStep = false),
                      child: const Text('Back to Edit'),
                    )
                  else
                    TextButton(
                      onPressed: _cancelDialog,
                      child: const Text('Cancel'),
                    ),
                  const SizedBox(width: 8),
                  if (_showReviewStep)
                    ElevatedButton.icon(
                      onPressed: _confirmAddToVault,
                      icon: const Icon(LucideIcons.check, size: 16),
                      label: const Text('Add to Vault'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    )
                  else
                    ElevatedButton(
                      onPressed: _queued.isEmpty ? null : _proceedToReview,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text('Review Summary'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFormBody(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: VaultTheme.subtleBg(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.primaryGreen.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Select Financial Document(s)',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _isPicking ? null : _selectFiles,
                    icon: _isPicking
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(LucideIcons.filePlus, size: 15),
                    label: Text(
                      _queued.isEmpty ? 'Select File' : 'Add More Files',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Supported formats: PDF, JPG, JPEG, PNG, DOC, DOCX, XLS, XLSX · Stored temporarily in memory during this session.',
                style: TextStyle(
                  fontSize: 11.5,
                  color: VaultTheme.textSecondary(context),
                ),
              ),
            ],
          ),
        ),
        if (_validationErrors.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFFEE2E2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFCA5A5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _validationErrors
                  .map(
                    (err) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            LucideIcons.alertCircle,
                            size: 14,
                            color: Color(0xFFB91C1C),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              err,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFB91C1C),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
        if (_formError != null) ...[
          const SizedBox(height: 8),
          Text(
            _formError!,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFFDC2626),
            ),
          ),
        ],
        if (_queued.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            'Selected Files (${_queued.length})',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          ...List.generate(_queued.length, (i) {
            final item = _queued[i];
            final kind = DocumentFileReference.resolveKind(
              item.fileReference.fileExtension,
            );
            final visual = VaultTheme.fileVisual(
              kind,
              item.fileReference.fileExtension,
            );
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: VaultTheme.cardDecoration(context, radius: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(visual.icon, size: 17, color: visual.color),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${item.fileReference.fileName} (${DocumentFileHandler.formatFileSize(item.fileReference.sizeBytes)})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove File',
                        onPressed: () => _removeQueued(i),
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(
                          LucideIcons.trash2,
                          size: 15,
                          color: Color(0xFFDC2626),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: item.titleController,
                    decoration: const InputDecoration(
                      labelText: 'Document Title *',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: item.categoryId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Choose Document Category',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                    items: widget.categories
                        .map(
                          (c) => DropdownMenuItem<String>(
                            value: c.id,
                            child: Text(c.name),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => item.categoryId = val);
                      }
                    },
                  ),
                ],
              ),
            );
          }),
        ],
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _defaultCategoryId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Default Category for Next Selection',
            isDense: true,
            border: OutlineInputBorder(),
          ),
          items: widget.categories
              .map(
                (c) =>
                    DropdownMenuItem<String>(value: c.id, child: Text(c.name)),
              )
              .toList(),
          onChanged: (val) {
            if (val != null) setState(() => _defaultCategoryId = val);
          },
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _institutionController,
          decoration: const InputDecoration(
            labelText: 'Institution / Organization Name (Optional)',
            hintText: 'e.g. HDFC Bank, LIC, Vanguard',
            isDense: true,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _referenceController,
          decoration: const InputDecoration(
            labelText: 'Document Reference Number (Optional)',
            hintText: 'Masked by default inside details view',
            isDense: true,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _dateButton(
              context: context,
              label: 'Document Date',
              value: _documentDate,
              onPick: () async {
                final picked = await VaultTheme.pickVaultDate(
                  context,
                  initialDate: _documentDate,
                );
                if (picked != null) setState(() => _documentDate = picked);
              },
              onClear: _documentDate == null
                  ? null
                  : () => setState(() => _documentDate = null),
            ),
            _dateButton(
              context: context,
              label: 'Expiry Date (Optional)',
              value: _expiryDate,
              onPick: () async {
                final picked = await VaultTheme.pickVaultDate(
                  context,
                  initialDate: _expiryDate,
                );
                if (picked != null) setState(() => _expiryDate = picked);
              },
              onClear: _expiryDate == null
                  ? null
                  : () => setState(() => _expiryDate = null),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _tagsController,
          decoration: const InputDecoration(
            labelText: 'Tags (Optional, comma-separated)',
            hintText: 'e.g. tax, renewal, salary',
            isDense: true,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _notesController,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Notes (Optional)',
            isDense: true,
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewBody(
    BuildContext context,
    Map<String, DocumentCategory> catMap,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Confirm the documents to add to this session\'s vault:',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        ..._queued.map((item) {
          final catName = catMap[item.categoryId]?.name ?? 'Other Documents';
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: VaultTheme.cardDecoration(context, radius: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _reviewRow('Document Title', item.titleController.text.trim()),
                _reviewRow('File Name', item.fileReference.fileName),
                _reviewRow(
                  'File Type',
                  item.fileReference.fileExtension.toUpperCase(),
                ),
                _reviewRow(
                  'File Size',
                  DocumentFileHandler.formatFileSize(
                    item.fileReference.sizeBytes,
                  ),
                ),
                _reviewRow('Selected Category', catName),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _reviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: VaultTheme.textSecondary(context),
                fontWeight: FontWeight.w600,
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

  Widget _dateButton({
    required BuildContext context,
    required String label,
    required DateTime? value,
    required VoidCallback onPick,
    VoidCallback? onClear,
  }) {
    return OutlinedButton.icon(
      onPressed: onPick,
      icon: const Icon(LucideIcons.calendar, size: 14),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value != null
                ? '$label: ${DocumentExpiryCalculator.formatShortDate(value)}'
                : label,
            style: const TextStyle(fontSize: 12),
          ),
          if (onClear != null) ...[
            const SizedBox(width: 6),
            InkWell(onTap: onClear, child: const Icon(LucideIcons.x, size: 13)),
          ],
        ],
      ),
    );
  }
}
