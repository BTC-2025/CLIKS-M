import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../logic/document_file_handler.dart';
import '../../logic/document_search_filter.dart';
import '../../logic/document_vault_controller.dart';
import '../../models/document_category.dart';
import '../../models/document_file_reference.dart';
import '../../models/document_filter.dart';
import '../../models/financial_document.dart';
import '../widgets/document_card.dart';
import '../widgets/document_category_sidebar.dart';
import '../widgets/document_details_dialog.dart';
import '../widgets/document_filter_panel.dart';
import '../widgets/document_list_view.dart';
import '../widgets/document_metadata_form.dart';
import '../widgets/document_search_bar.dart';
import '../widgets/document_summary_cards.dart';
import '../widgets/document_upload_dialog.dart';
import '../widgets/expiry_summary_panel.dart';
import '../widgets/vault_access_panel.dart';
import '../widgets/vault_theme.dart';
import 'document_preview_page.dart';

enum _VaultSectionTab { documents, expiryReminders, privacyAccess }

/// Dedicated UI-only Personal Financial Document Vault page under Payments.
class PersonalDocumentVaultPage extends ConsumerStatefulWidget {
  final DocumentFileHandler? fileHandler;
  final DateTime? referenceNow;

  const PersonalDocumentVaultPage({
    super.key,
    this.fileHandler,
    this.referenceNow,
  });

  @override
  ConsumerState<PersonalDocumentVaultPage> createState() =>
      _PersonalDocumentVaultPageState();
}

class _PersonalDocumentVaultPageState
    extends ConsumerState<PersonalDocumentVaultPage> {
  late final DocumentFileHandler _fileHandler;
  final TextEditingController _searchController = TextEditingController();
  _VaultSectionTab _activeTab = _VaultSectionTab.documents;

  @override
  void initState() {
    super.initState();
    _fileHandler = widget.fileHandler ?? DocumentFileHandler();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openUploadDialog(DocumentVaultState vaultState) async {
    final drafts = await showDialog<List<NewVaultDocumentDraft>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DocumentUploadDialog(
        categories: vaultState.categories,
        initialCategoryId: vaultState.filter.selectedCategoryId,
        fileHandler: _fileHandler,
      ),
    );
    if (!mounted || drafts == null || drafts.isEmpty) return;

    final addedCount = ref
        .read(documentVaultProvider.notifier)
        .addDocuments(drafts);
    if (addedCount > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            addedCount == 1
                ? "Document added to this session's vault."
                : "$addedCount documents added to this session's vault.",
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primaryGreen,
        ),
      );
    }
  }

  Future<void> _openAddCategoryDialog() async {
    final draft = await showCustomCategoryDialog(context);
    if (!mounted || draft == null) return;

    final created = ref
        .read(documentVaultProvider.notifier)
        .addCustomCategory(
          name: draft.name,
          iconKey: draft.iconKey,
          accentColorValue: draft.accentColorValue,
        );
    if (created == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A category with that name already exists.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added category "${created.name}".'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryGreen,
      ),
    );
  }

  Future<void> _openRenameCategoryDialog(DocumentCategory category) async {
    final draft = await showCustomCategoryDialog(context, existing: category);
    if (!mounted || draft == null) return;
    final ok = ref
        .read(documentVaultProvider.notifier)
        .renameCustomCategory(category.id, draft.name);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not rename category. Try a unique name.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _handleDeleteCategory(
    DocumentVaultState state,
    DocumentCategory category,
  ) async {
    if (category.isDefault) return;
    final count = state.documents
        .where((d) => d.categoryId == category.id)
        .length;
    final others = state.categories.where((c) => c.id != category.id).toList();
    final res = await showDeleteCustomCategoryDialog(
      context,
      target: category,
      documentCount: count,
      otherCategories: others,
    );
    if (!mounted || !res.confirmed) return;

    final deleted = ref
        .read(documentVaultProvider.notifier)
        .deleteCustomCategory(
          category.id,
          reassignToCategoryId: res.reassignToCategoryId,
        );
    if (deleted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            count > 0
                ? 'Reassigned documents and removed "${category.name}".'
                : 'Removed custom category "${category.name}".',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _handleDateFilterChange(DateAddedFilter option) async {
    final notifier = ref.read(documentVaultProvider.notifier);
    if (option != DateAddedFilter.custom) {
      notifier.setDateFilter(option);
      return;
    }
    final now = widget.referenceNow ?? DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 10),
      initialDateRange:
          ref.read(documentVaultProvider).filter.customDateRange ??
          DateTimeRange(
            start: now.subtract(const Duration(days: 30)),
            end: now,
          ),
    );
    if (!mounted || range == null) return;
    notifier.setDateFilter(DateAddedFilter.custom, customRange: range);
  }

  Future<void> _handleDocumentAction(
    DocumentVaultState state,
    FinancialDocument doc,
    DocumentCardAction action,
  ) async {
    final notifier = ref.read(documentVaultProvider.notifier);
    final category = state.categoriesById[doc.categoryId];
    final fileRef = state.fileReferences[doc.fileReferenceId];

    switch (action) {
      case DocumentCardAction.preview:
        await showDocumentPreviewPage(
          context,
          document: doc,
          category: category,
          fileReference: fileRef,
          referenceNow: widget.referenceNow,
          onOpenDetails: () =>
              _handleDocumentAction(state, doc, DocumentCardAction.details),
          onEditMetadata: () =>
              _handleDocumentAction(state, doc, DocumentCardAction.edit),
        );
        break;
      case DocumentCardAction.details:
        await showDocumentDetailsDialog(
          context,
          document: doc,
          category: category,
          fileReference: fileRef,
          referenceNow: widget.referenceNow,
          onPreview: () =>
              _handleDocumentAction(state, doc, DocumentCardAction.preview),
          onEditDetails: () =>
              _handleDocumentAction(state, doc, DocumentCardAction.edit),
        );
        break;
      case DocumentCardAction.edit:
        final edited = await showEditDocumentMetadataDialog(
          context,
          document: doc,
          categories: state.categories,
        );
        if (!mounted || edited == null) return;
        final saved = notifier.updateDocumentMetadata(
          documentId: doc.id,
          title: edited.title,
          categoryId: edited.categoryId,
          institutionName: edited.institutionName,
          referenceNumber: edited.referenceNumber,
          documentDate: edited.documentDate,
          clearDocumentDate: edited.clearDocumentDate,
          expiryDate: edited.expiryDate,
          clearExpiryDate: edited.clearExpiryDate,
          tags: edited.tags,
          notes: edited.notes,
        );
        if (saved && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Document metadata updated.'),
              behavior: SnackBarBehavior.floating,
              backgroundColor: AppColors.primaryGreen,
            ),
          );
        }
        break;
      case DocumentCardAction.changeCategory:
        final nextCatId = await showChangeDocumentCategoryDialog(
          context,
          document: doc,
          categories: state.categories,
        );
        if (!mounted || nextCatId == null) return;
        notifier.changeDocumentCategory(doc.id, nextCatId);
        break;
      case DocumentCardAction.delete:
        final confirmed = await VaultTheme.confirmDeleteDocument(context, doc);
        if (!mounted || !confirmed) return;
        notifier.deleteDocument(doc.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Document removed from this session's vault."),
            behavior: SnackBarBehavior.floating,
          ),
        );
        break;
    }
  }

  Future<void> _editSingleExpiryDate(FinancialDocument doc) async {
    final picked = await VaultTheme.pickVaultDate(
      context,
      initialDate: doc.expiryDate ?? (widget.referenceNow ?? DateTime.now()),
    );
    if (!mounted || picked == null) return;
    ref.read(documentVaultProvider.notifier).updateExpiryDate(doc.id, picked);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Document expiry date updated.'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(documentVaultProvider);
    final notifier = ref.read(documentVaultProvider.notifier);
    final media = MediaQuery.of(context).size;
    final isMobile = media.width < 680;
    final isDesktopSplit = media.width >= 1040;
    final pad = isMobile ? 14.0 : 22.0;

    final metrics = state.summaryMetrics(now: widget.referenceNow);
    final filteredDocs = state.filteredDocuments(now: widget.referenceNow);
    final categoryCounts = state.categoryCounts();
    final attentionCategories =
        DocumentSearchFilter.computeCategoriesRequiringAttention(
          state.documents,
          now: widget.referenceNow,
        );
    final activeCategory = state.filter.selectedCategoryId == null
        ? null
        : state.categoriesById[state.filter.selectedCategoryId!];

    return Scaffold(
      backgroundColor: VaultTheme.canvasBg(context),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(pad, 20, pad, isMobile ? 110 : 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPreviewModeBanner(context),
            const SizedBox(height: 14),
            _buildPageHeader(context, state, activeCategory, isMobile),
            const SizedBox(height: 16),

            // 5 Dynamic Summary Cards
            DocumentSummaryCards(
              metrics: metrics,
              onTapTotal: () {
                notifier.clearAllFilters();
                _searchController.clear();
                setState(() => _activeTab = _VaultSectionTab.documents);
              },
              onTapExpiringSoon: () {
                notifier.setExpiryFilter(ExpiryFilterOption.expiringSoon);
                setState(() => _activeTab = _VaultSectionTab.documents);
              },
              onTapExpired: () {
                notifier.setExpiryFilter(ExpiryFilterOption.expired);
                setState(() => _activeTab = _VaultSectionTab.documents);
              },
              onTapRecentlyAdded: () {
                notifier.setDateFilter(DateAddedFilter.recentlyAdded);
                setState(() => _activeTab = _VaultSectionTab.documents);
              },
            ),
            const SizedBox(height: 16),

            // Section Tabs (Documents / Expiry & Document Reminders / Vault Privacy & Access)
            _buildSectionTabs(context, state, metrics),
            const SizedBox(height: 16),

            if (state.isVaultLocked)
              LockedVaultScreenPanel(onUnlock: notifier.toggleVaultLock)
            else if (_activeTab == _VaultSectionTab.expiryReminders)
              ExpirySummaryPanel(
                documents: state.documents,
                categoriesById: state.categoriesById,
                reminderLeadDays: state.reminderLeadDays,
                referenceNow: widget.referenceNow,
                onViewDocument: (doc) => _handleDocumentAction(
                  state,
                  doc,
                  DocumentCardAction.details,
                ),
                onEditExpiryDate: _editSingleExpiryDate,
                onRemoveExpiryDate: (doc) =>
                    notifier.updateExpiryDate(doc.id, null),
                onFilterByExpiry: (opt) {
                  notifier.setExpiryFilter(opt);
                  setState(() => _activeTab = _VaultSectionTab.documents);
                },
                onToggleReminderDay: notifier.toggleReminderLeadDay,
              )
            else if (_activeTab == _VaultSectionTab.privacyAccess)
              VaultAccessPanel(
                isVaultLocked: state.isVaultLocked,
                autoLockMinutes: state.autoLockMinutes,
                biometricPreference: state.biometricPreference,
                onToggleLock: notifier.toggleVaultLock,
                onAutoLockChanged: notifier.setAutoLockMinutes,
                onBiometricChanged: notifier.setBiometricPreference,
              )
            else if (isDesktopSplit)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 280,
                    child: DocumentCategorySidebar(
                      categories: state.categories,
                      categoryCounts: categoryCounts,
                      attentionCategoryIds: attentionCategories,
                      totalDocumentsCount: state.documents.length,
                      selectedCategoryId: state.filter.selectedCategoryId,
                      isDesktopRail: true,
                      onSelectCategory: notifier.selectCategory,
                      onAddCategory: _openAddCategoryDialog,
                      onRenameCategory: _openRenameCategoryDialog,
                      onDeleteCategory: (c) => _handleDeleteCategory(state, c),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: _buildMainCollectionArea(
                      context,
                      state,
                      filteredDocs,
                      activeCategory,
                    ),
                  ),
                ],
              )
            else ...[
              DocumentCategorySidebar(
                categories: state.categories,
                categoryCounts: categoryCounts,
                attentionCategoryIds: attentionCategories,
                totalDocumentsCount: state.documents.length,
                selectedCategoryId: state.filter.selectedCategoryId,
                isDesktopRail: false,
                onSelectCategory: notifier.selectCategory,
                onAddCategory: _openAddCategoryDialog,
                onRenameCategory: _openRenameCategoryDialog,
                onDeleteCategory: (c) => _handleDeleteCategory(state, c),
              ),
              const SizedBox(height: 14),
              _buildMainCollectionArea(
                context,
                state,
                filteredDocs,
                activeCategory,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewModeBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: VaultTheme.isDark(context)
            ? const Color(0xFF1E293B)
            : const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primaryGreen.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(LucideIcons.info, size: 16, color: AppColors.primaryGreen),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              'UI Preview Mode: Documents are available temporarily during this session. Persistent encrypted storage and production security will require a secure storage implementation.',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: VaultTheme.textPrimary(context),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageHeader(
    BuildContext context,
    DocumentVaultState state,
    DocumentCategory? activeCategory,
    bool isMobile,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      decoration: VaultTheme.cardDecoration(context),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stackActions = constraints.maxWidth < 740;

          final titleWidget = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  LucideIcons.folderLock,
                  size: 22,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activeCategory != null
                          ? 'Personal Financial Document Vault · ${activeCategory.name}'
                          : 'Personal Financial Document Vault',
                      style: TextStyle(
                        fontSize: isMobile ? 19 : 23,
                        fontWeight: FontWeight.w800,
                        color: VaultTheme.textPrimary(context),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Keep your important financial documents organized, searchable, and easy to manage in one place.',
                      style: TextStyle(
                        fontSize: 13,
                        color: VaultTheme.textSecondary(context),
                        height: 1.4,
                      ),
                    ),
                    if (activeCategory != null) ...[
                      const SizedBox(height: 8),
                      ActionChip(
                        avatar: const Icon(
                          LucideIcons.arrowLeft,
                          size: 13,
                          color: AppColors.primaryGreen,
                        ),
                        label: const Text(
                          'All Documents',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: () => ref
                            .read(documentVaultProvider.notifier)
                            .selectCategory(null),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );

          final actionButtons = Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: () =>
                    ref.read(documentVaultProvider.notifier).toggleVaultLock(),
                icon: Icon(
                  state.isVaultLocked ? LucideIcons.unlock : LucideIcons.lock,
                  size: 15,
                ),
                label: Text(
                  state.isVaultLocked ? 'Unlock Vault' : 'Lock Vault',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: VaultTheme.textPrimary(context),
                  side: BorderSide(color: VaultTheme.borderColor(context)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: state.isVaultLocked
                    ? null
                    : () => _openUploadDialog(state),
                icon: const Icon(LucideIcons.plus, size: 16),
                label: const Text(
                  '+ Upload Document',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          );

          if (stackActions) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleWidget,
                const SizedBox(height: 14),
                actionButtons,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: titleWidget),
              const SizedBox(width: 16),
              actionButtons,
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTabs(
    BuildContext context,
    DocumentVaultState state,
    VaultSummaryMetrics metrics,
  ) {
    final attentionCount = metrics.expiringSoonCount + metrics.expiredCount;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _tabChip(
            context: context,
            icon: LucideIcons.folderOpen,
            label: 'Document Vault (${state.documents.length})',
            selected: _activeTab == _VaultSectionTab.documents,
            onTap: () =>
                setState(() => _activeTab = _VaultSectionTab.documents),
          ),
          const SizedBox(width: 8),
          _tabChip(
            context: context,
            icon: LucideIcons.calendarClock,
            label: attentionCount > 0
                ? 'Expiry & Document Reminders ($attentionCount)'
                : 'Expiry & Document Reminders',
            selected: _activeTab == _VaultSectionTab.expiryReminders,
            onTap: () =>
                setState(() => _activeTab = _VaultSectionTab.expiryReminders),
          ),
          const SizedBox(width: 8),
          _tabChip(
            context: context,
            icon: LucideIcons.shield,
            label: 'Vault Privacy & Access',
            selected: _activeTab == _VaultSectionTab.privacyAccess,
            onTap: () =>
                setState(() => _activeTab = _VaultSectionTab.privacyAccess),
          ),
        ],
      ),
    );
  }

  Widget _tabChip({
    required BuildContext context,
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryGreen : VaultTheme.cardBg(context),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: selected
                ? AppColors.primaryGreen
                : VaultTheme.borderColor(context),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14.5,
              color: selected
                  ? Colors.white
                  : VaultTheme.textSecondary(context),
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: selected
                    ? Colors.white
                    : VaultTheme.textPrimary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainCollectionArea(
    BuildContext context,
    DocumentVaultState state,
    List<FinancialDocument> filteredDocs,
    DocumentCategory? activeCategory,
  ) {
    final notifier = ref.read(documentVaultProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: VaultTheme.cardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DocumentSearchBar(
                controller: _searchController,
                viewMode: state.viewMode,
                onSearchChanged: notifier.setSearchQuery,
                onClearSearch: () {
                  _searchController.clear();
                  notifier.setSearchQuery('');
                },
                onViewModeChanged: notifier.setViewMode,
              ),
              const SizedBox(height: 12),
              DocumentFilterPanel(
                filter: state.filter,
                categories: state.categories,
                onCategoryChanged: notifier.selectCategory,
                onExpiryFilterChanged: notifier.setExpiryFilter,
                onDateFilterChanged: _handleDateFilterChange,
                onSortChanged: notifier.setSortOption,
                onClearAll: () {
                  _searchController.clear();
                  notifier.clearAllFilters();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (filteredDocs.isEmpty)
          _buildEmptyState(context, state, activeCategory)
        else if (state.viewMode == VaultViewMode.list)
          DocumentListView(
            documents: filteredDocs,
            categoriesById: state.categoriesById,
            fileReferences: state.fileReferences,
            currentSort: state.filter.sortOption,
            referenceNow: widget.referenceNow,
            onSortSelected: notifier.setSortOption,
            onTapDocument: (doc) =>
                _handleDocumentAction(state, doc, DocumentCardAction.preview),
            onDocumentAction: (doc, action) =>
                _handleDocumentAction(state, doc, action),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final int cols;
              if (w >= 860) {
                cols = 3;
              } else if (w >= 540) {
                cols = 2;
              } else {
                cols = 1;
              }
              const spacing = 12.0;
              final itemWidth = (w - spacing * (cols - 1)) / cols;

              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: filteredDocs.map((doc) {
                  return SizedBox(
                    width: itemWidth,
                    child: DocumentCard(
                      document: doc,
                      category: state.categoriesById[doc.categoryId],
                      fileReference: state.fileReferences[doc.fileReferenceId],
                      referenceNow: widget.referenceNow,
                      onTap: () => _handleDocumentAction(
                        state,
                        doc,
                        DocumentCardAction.preview,
                      ),
                      onAction: (action) =>
                          _handleDocumentAction(state, doc, action),
                    ),
                  );
                }).toList(),
              );
            },
          ),
      ],
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    DocumentVaultState state,
    DocumentCategory? activeCategory,
  ) {
    final notifier = ref.read(documentVaultProvider.notifier);

    if (state.documents.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 38),
        decoration: VaultTheme.cardDecoration(context),
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                LucideIcons.folderPlus,
                size: 28,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Your document vault is empty',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: VaultTheme.textPrimary(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Add your important financial documents to start organizing them in one place.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: VaultTheme.textSecondary(context),
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _openUploadDialog(state),
                  icon: const Icon(LucideIcons.upload, size: 16),
                  label: const Text('Upload Your First Document'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: notifier.loadSampleDemoData,
                  icon: const Icon(LucideIcons.sparkles, size: 15),
                  label: const Text('Load Sample Demo Items'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: VaultTheme.textPrimary(context),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final onlyCategorySelected =
        activeCategory != null &&
        state.filter.searchQuery.trim().isEmpty &&
        state.filter.expiryFilter == ExpiryFilterOption.all &&
        state.filter.dateFilter == DateAddedFilter.all;

    if (onlyCategorySelected) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
        decoration: VaultTheme.cardDecoration(context),
        child: Column(
          children: [
            Icon(
              activeCategory.icon,
              size: 36,
              color: activeCategory.accentColor,
            ),
            const SizedBox(height: 12),
            Text(
              'No documents in this category',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: VaultTheme.textPrimary(context),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Documents added to this category will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: VaultTheme.textSecondary(context),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: () => _openUploadDialog(state),
              icon: const Icon(LucideIcons.plus, size: 15),
              label: const Text('Upload Document'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: VaultTheme.cardDecoration(context),
      child: Column(
        children: [
          Icon(
            LucideIcons.searchX,
            size: 36,
            color: VaultTheme.textSecondary(context),
          ),
          const SizedBox(height: 12),
          Text(
            'No matching documents found',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: VaultTheme.textPrimary(context),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Try another search term or remove some filters.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: VaultTheme.textSecondary(context),
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () {
              _searchController.clear();
              notifier.clearAllFilters();
            },
            icon: const Icon(LucideIcons.rotateCcw, size: 15),
            label: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }
}
