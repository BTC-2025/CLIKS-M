import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../logic/document_expiry_calculator.dart';
import '../../models/document_category.dart';
import '../../models/financial_document.dart';
import 'vault_theme.dart';

/// Output returned by [showEditDocumentMetadataDialog].
class EditDocumentMetadataResult {
  final String title;
  final String categoryId;
  final String? institutionName;
  final String? referenceNumber;
  final DateTime? documentDate;
  final bool clearDocumentDate;
  final DateTime? expiryDate;
  final bool clearExpiryDate;
  final List<String> tags;
  final String? notes;

  const EditDocumentMetadataResult({
    required this.title,
    required this.categoryId,
    required this.clearDocumentDate,
    required this.clearExpiryDate,
    required this.tags,
    this.institutionName,
    this.referenceNumber,
    this.documentDate,
    this.expiryDate,
    this.notes,
  });
}

/// Output returned by [showCustomCategoryDialog].
class CustomCategoryDraft {
  final String name;
  final String iconKey;
  final int accentColorValue;

  const CustomCategoryDraft({
    required this.name,
    required this.iconKey,
    required this.accentColorValue,
  });
}

/// Opens the Edit Document Metadata dialog without requiring file re-upload.
Future<EditDocumentMetadataResult?> showEditDocumentMetadataDialog(
  BuildContext context, {
  required FinancialDocument document,
  required List<DocumentCategory> categories,
}) {
  return showDialog<EditDocumentMetadataResult>(
    context: context,
    builder: (_) =>
        _EditMetadataDialog(document: document, categories: categories),
  );
}

class _EditMetadataDialog extends StatefulWidget {
  final FinancialDocument document;
  final List<DocumentCategory> categories;

  const _EditMetadataDialog({required this.document, required this.categories});

  @override
  State<_EditMetadataDialog> createState() => _EditMetadataDialogState();
}

class _EditMetadataDialogState extends State<_EditMetadataDialog> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _institutionCtrl;
  late final TextEditingController _referenceCtrl;
  late final TextEditingController _tagsCtrl;
  late final TextEditingController _notesCtrl;
  late String _categoryId;
  DateTime? _documentDate;
  DateTime? _expiryDate;
  String? _error;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.document.title);
    _institutionCtrl = TextEditingController(
      text: widget.document.institutionName ?? '',
    );
    _referenceCtrl = TextEditingController(
      text: widget.document.referenceNumber ?? '',
    );
    _tagsCtrl = TextEditingController(text: widget.document.tags.join(', '));
    _notesCtrl = TextEditingController(text: widget.document.notes ?? '');
    _categoryId = widget.document.categoryId;
    _documentDate = widget.document.documentDate;
    _expiryDate = widget.document.expiryDate;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _institutionCtrl.dispose();
    _referenceCtrl.dispose();
    _tagsCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (_titleCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Document title is required.');
      return;
    }
    final tags = _tagsCtrl.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    Navigator.of(context).pop(
      EditDocumentMetadataResult(
        title: _titleCtrl.text.trim(),
        categoryId: _categoryId,
        institutionName: _institutionCtrl.text,
        referenceNumber: _referenceCtrl.text,
        documentDate: _documentDate,
        clearDocumentDate: _documentDate == null,
        expiryDate: _expiryDate,
        clearExpiryDate: _expiryDate == null,
        tags: tags,
        notes: _notesCtrl.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 540,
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
                  const Icon(
                    LucideIcons.pencil,
                    size: 18,
                    color: AppColors.primaryGreen,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Edit Document Details',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(null),
                    icon: const Icon(LucideIcons.x, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_error != null) ...[
                        Text(
                          _error!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      TextField(
                        controller: _titleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Document Title *',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _categoryId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Category',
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
                          if (val != null) setState(() => _categoryId = val);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _institutionCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Institution',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _referenceCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Reference Number',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () async {
                              final d = await VaultTheme.pickVaultDate(
                                context,
                                initialDate: _documentDate,
                              );
                              if (d != null) setState(() => _documentDate = d);
                            },
                            icon: const Icon(LucideIcons.calendar, size: 14),
                            label: Text(
                              _documentDate == null
                                  ? 'Document Date'
                                  : 'Doc: ${DocumentExpiryCalculator.formatShortDate(_documentDate)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          if (_documentDate != null)
                            TextButton(
                              onPressed: () =>
                                  setState(() => _documentDate = null),
                              child: const Text('Clear Doc Date'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () async {
                              final d = await VaultTheme.pickVaultDate(
                                context,
                                initialDate: _expiryDate,
                              );
                              if (d != null) setState(() => _expiryDate = d);
                            },
                            icon: const Icon(
                              LucideIcons.calendarClock,
                              size: 14,
                            ),
                            label: Text(
                              _expiryDate == null
                                  ? 'Set Expiry Date'
                                  : 'Expiry: ${DocumentExpiryCalculator.formatShortDate(_expiryDate)}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          if (_expiryDate != null)
                            TextButton(
                              onPressed: () =>
                                  setState(() => _expiryDate = null),
                              child: const Text('Remove Expiry Date'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _tagsCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Tags (comma-separated)',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _notesCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Notes',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(null),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Save Changes'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Quick Change Category dialog for an existing document.
Future<String?> showChangeDocumentCategoryDialog(
  BuildContext context, {
  required FinancialDocument document,
  required List<DocumentCategory> categories,
}) async {
  String chosenId = document.categoryId;
  return showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Change Category',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: DropdownButtonFormField<String>(
          initialValue: chosenId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: 'Select Destination Category',
            isDense: true,
            border: OutlineInputBorder(),
          ),
          items: categories
              .map(
                (c) =>
                    DropdownMenuItem<String>(value: c.id, child: Text(c.name)),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) setState(() => chosenId = v);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(chosenId),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Move Document'),
          ),
        ],
      ),
    ),
  );
}

/// Dialog for creating or renaming a custom category.
Future<CustomCategoryDraft?> showCustomCategoryDialog(
  BuildContext context, {
  DocumentCategory? existing,
}) async {
  final controller = TextEditingController(text: existing?.name ?? '');
  String selectedIcon = existing?.iconKey ?? 'wallet';
  int selectedColor = existing?.accentColorValue ?? 0xFF0F766E;
  String? errorText;

  const palette = [
    0xFF0F766E,
    0xFF0D5BD7,
    0xFF7B61FF,
    0xFFD97706,
    0xFFE11D48,
    0xFF059669,
  ];

  final res = await showDialog<CustomCategoryDraft>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          existing == null ? 'Add Custom Category' : 'Rename Custom Category',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  labelText: 'Category Name *',
                  errorText: errorText,
                  isDense: true,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (existing == null) ...[
                const SizedBox(height: 14),
                const Text(
                  'Choose Icon',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: VaultCategoryIcon.options.entries.map((entry) {
                    final active = entry.key == selectedIcon;
                    return InkWell(
                      onTap: () => setState(() => selectedIcon = entry.key),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: active
                              ? Color(selectedColor).withValues(alpha: 0.16)
                              : VaultTheme.subtleBg(ctx),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: active
                                ? Color(selectedColor)
                                : VaultTheme.borderColor(ctx),
                            width: active ? 1.6 : 1.0,
                          ),
                        ),
                        child: Icon(
                          entry.value,
                          size: 16,
                          color: active
                              ? Color(selectedColor)
                              : VaultTheme.textSecondary(ctx),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Accent Color',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: palette.map((hex) {
                    final active = hex == selectedColor;
                    return InkWell(
                      onTap: () => setState(() => selectedColor = hex),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Color(hex),
                          shape: BoxShape.circle,
                          border: active
                              ? Border.all(color: Colors.black, width: 2)
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(null),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final clean = controller.text.trim();
              if (clean.isEmpty) {
                setState(() => errorText = 'Please enter a category name.');
                return;
              }
              Navigator.of(ctx).pop(
                CustomCategoryDraft(
                  name: clean,
                  iconKey: selectedIcon,
                  accentColorValue: selectedColor,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: Colors.white,
            ),
            child: Text(existing == null ? 'Create Category' : 'Save Name'),
          ),
        ],
      ),
    ),
  );
  controller.dispose();
  return res;
}

/// Handles custom category deletion, enforcing reassignment when non-empty.
Future<({bool confirmed, String? reassignToCategoryId})>
showDeleteCustomCategoryDialog(
  BuildContext context, {
  required DocumentCategory target,
  required int documentCount,
  required List<DocumentCategory> otherCategories,
}) async {
  String? reassignId = otherCategories.isNotEmpty
      ? otherCategories.first.id
      : null;
  final result = await showDialog<({bool confirmed, String? reassignToCategoryId})>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Custom Category?',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (documentCount > 0) ...[
              Text(
                '"${target.name}" currently contains $documentCount document(s). Choose a category to reassign them before deleting:',
                style: const TextStyle(fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: reassignId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Reassign Documents To',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
                items: otherCategories
                    .map(
                      (c) => DropdownMenuItem<String>(
                        value: c.id,
                        child: Text(c.name),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => reassignId = v),
              ),
            ] else
              Text(
                'Are you sure you want to delete the empty custom category "${target.name}"?',
                style: const TextStyle(fontSize: 13, height: 1.4),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(
              ctx,
            ).pop((confirmed: false, reassignToCategoryId: null)),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: (documentCount > 0 && reassignId == null)
                ? null
                : () => Navigator.of(
                    ctx,
                  ).pop((confirmed: true, reassignToCategoryId: reassignId)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: Text(
              documentCount > 0 ? 'Reassign & Delete' : 'Delete Category',
            ),
          ),
        ],
      ),
    ),
  );
  return result ?? (confirmed: false, reassignToCategoryId: null);
}
