import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/document_expiry_calculator.dart';
import '../../logic/document_file_handler.dart';
import '../../models/document_category.dart';
import '../../models/document_file_reference.dart';
import '../../models/document_filter.dart';
import '../../models/financial_document.dart';
import 'document_card.dart';
import 'vault_theme.dart';

/// Responsive List View table displaying the same document collection as Grid View.
class DocumentListView extends StatelessWidget {
  final List<FinancialDocument> documents;
  final Map<String, DocumentCategory> categoriesById;
  final Map<String, DocumentFileReference> fileReferences;
  final DocumentSortOption currentSort;
  final DateTime? referenceNow;
  final ValueChanged<DocumentSortOption> onSortSelected;
  final ValueChanged<FinancialDocument> onTapDocument;
  final void Function(FinancialDocument doc, DocumentCardAction action)
  onDocumentAction;

  const DocumentListView({
    super.key,
    required this.documents,
    required this.categoriesById,
    required this.fileReferences,
    required this.currentSort,
    required this.onSortSelected,
    required this.onTapDocument,
    required this.onDocumentAction,
    this.referenceNow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: VaultTheme.cardDecoration(context),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 42,
          dataRowMinHeight: 54,
          dataRowMaxHeight: 62,
          columnSpacing: 20,
          headingRowColor: WidgetStatePropertyAll(VaultTheme.subtleBg(context)),
          columns: [
            _sortableColumn(
              context: context,
              label: 'Document Name',
              onTap: () => onSortSelected(
                currentSort == DocumentSortOption.nameAsc
                    ? DocumentSortOption.nameDesc
                    : DocumentSortOption.nameAsc,
              ),
            ),
            _sortableColumn(
              context: context,
              label: 'Category',
              onTap: () => onSortSelected(DocumentSortOption.categoryAsc),
            ),
            const DataColumn(
              label: Text(
                'Institution',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
            ),
            _sortableColumn(
              context: context,
              label: 'Document Date',
              onTap: () => onSortSelected(
                currentSort == DocumentSortOption.documentDateNewest
                    ? DocumentSortOption.oldestAdded
                    : DocumentSortOption.documentDateNewest,
              ),
            ),
            _sortableColumn(
              context: context,
              label: 'Expiry Date',
              onTap: () => onSortSelected(
                currentSort == DocumentSortOption.expiryNearest
                    ? DocumentSortOption.expiryLatest
                    : DocumentSortOption.expiryNearest,
              ),
            ),
            _sortableColumn(
              context: context,
              label: 'File Size',
              onTap: () => onSortSelected(
                currentSort == DocumentSortOption.largestFirst
                    ? DocumentSortOption.smallestFirst
                    : DocumentSortOption.largestFirst,
              ),
            ),
            const DataColumn(
              label: Text(
                'Status',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
            ),
            const DataColumn(
              label: Text(
                'Actions',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
              ),
            ),
          ],
          rows: documents.map((doc) {
            final category = categoriesById[doc.categoryId];
            final status = DocumentExpiryCalculator.evaluateStatus(
              doc.expiryDate,
              now: referenceNow,
            );

            return DataRow(
              cells: [
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 230),
                    child: InkWell(
                      onTap: () => onTapDocument(doc),
                      child: Row(
                        children: [
                          VaultTheme.buildFilePreviewTile(
                            document: doc,
                            fileReference: fileReferences[doc.fileReferenceId],
                            size: 32,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  doc.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: VaultTheme.textPrimary(context),
                                  ),
                                ),
                                Text(
                                  doc.originalFileName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: VaultTheme.textSecondary(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    category?.name ?? 'Other Documents',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: VaultTheme.textPrimary(context),
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    doc.institutionName ?? '—',
                    style: TextStyle(
                      fontSize: 12,
                      color: VaultTheme.textSecondary(context),
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    DocumentExpiryCalculator.formatShortDate(doc.documentDate),
                    style: TextStyle(
                      fontSize: 12,
                      color: VaultTheme.textSecondary(context),
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    doc.expiryDate == null
                        ? 'No Expiry'
                        : DocumentExpiryCalculator.formatShortDate(
                            doc.expiryDate,
                          ),
                    style: TextStyle(
                      fontSize: 12,
                      color: VaultTheme.textSecondary(context),
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    DocumentFileHandler.formatFileSize(doc.fileSizeBytes),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: VaultTheme.textSecondary(context),
                    ),
                  ),
                ),
                DataCell(
                  VaultTheme.buildStatusBadge(status, omitWhenNoExpiry: false),
                ),
                DataCell(
                  PopupMenuButton<DocumentCardAction>(
                    tooltip: 'Actions',
                    icon: const Icon(LucideIcons.moreVertical, size: 16),
                    onSelected: (action) => onDocumentAction(doc, action),
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: DocumentCardAction.preview,
                        child: Text('Preview'),
                      ),
                      PopupMenuItem(
                        value: DocumentCardAction.details,
                        child: Text('View Details'),
                      ),
                      PopupMenuItem(
                        value: DocumentCardAction.edit,
                        child: Text('Edit Metadata'),
                      ),
                      PopupMenuItem(
                        value: DocumentCardAction.changeCategory,
                        child: Text('Change Category'),
                      ),
                      PopupMenuDivider(),
                      PopupMenuItem(
                        value: DocumentCardAction.delete,
                        child: Text(
                          'Delete',
                          style: TextStyle(color: Color(0xFFDC2626)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  DataColumn _sortableColumn({
    required BuildContext context,
    required String label,
    required VoidCallback onTap,
  }) {
    return DataColumn(
      label: InkWell(
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              LucideIcons.arrowUpDown,
              size: 12,
              color: VaultTheme.textSecondary(context),
            ),
          ],
        ),
      ),
    );
  }
}
