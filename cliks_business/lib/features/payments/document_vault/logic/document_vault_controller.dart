import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/document_category.dart';
import '../models/document_file_reference.dart';
import '../models/document_filter.dart';
import '../models/financial_document.dart';
import 'document_expiry_calculator.dart';
import 'document_search_filter.dart';

/// Draft metadata entry produced by the Upload Document modal.
class NewVaultDocumentDraft {
  final String title;
  final String categoryId;
  final String? institutionName;
  final String? referenceNumber;
  final DateTime? documentDate;
  final DateTime? expiryDate;
  final List<String> tags;
  final String? notes;
  final DocumentFileReference fileReference;

  const NewVaultDocumentDraft({
    required this.title,
    required this.categoryId,
    required this.fileReference,
    this.institutionName,
    this.referenceNumber,
    this.documentDate,
    this.expiryDate,
    this.tags = const [],
    this.notes,
  });
}

/// Complete session-only state for the Personal Financial Document Vault.
class DocumentVaultState {
  final List<FinancialDocument> documents;
  final List<DocumentCategory> categories;
  final Map<String, DocumentFileReference> fileReferences;
  final VaultFilterState filter;
  final VaultViewMode viewMode;
  final bool isVaultLocked;
  final bool biometricPreference;
  final int autoLockMinutes;
  final Set<int> reminderLeadDays;
  final String? selectedDocumentId;
  final bool showSensitiveMetadata;

  const DocumentVaultState({
    required this.documents,
    required this.categories,
    required this.fileReferences,
    this.filter = const VaultFilterState(),
    this.viewMode = VaultViewMode.grid,
    this.isVaultLocked = false,
    this.biometricPreference = false,
    this.autoLockMinutes = 10,
    this.reminderLeadDays = const {7, 30},
    this.selectedDocumentId,
    this.showSensitiveMetadata = false,
  });

  Map<String, DocumentCategory> get categoriesById => {
    for (final c in categories) c.id: c,
  };

  List<FinancialDocument> filteredDocuments({DateTime? now}) {
    return DocumentSearchFilter.apply(
      documents: documents,
      categoriesById: categoriesById,
      filter: filter,
      now: now,
    );
  }

  VaultSummaryMetrics summaryMetrics({DateTime? now}) {
    return DocumentExpiryCalculator.computeSummaryMetrics(
      documents,
      categories,
      now: now,
    );
  }

  ExpirySummaryMetrics expiryBreakdown({DateTime? now}) {
    return DocumentExpiryCalculator.computeExpiryBreakdown(documents, now: now);
  }

  Map<String, int> categoryCounts() {
    return DocumentSearchFilter.computeCategoryCounts(documents, categories);
  }

  DocumentVaultState copyWith({
    List<FinancialDocument>? documents,
    List<DocumentCategory>? categories,
    Map<String, DocumentFileReference>? fileReferences,
    VaultFilterState? filter,
    VaultViewMode? viewMode,
    bool? isVaultLocked,
    bool? biometricPreference,
    int? autoLockMinutes,
    Set<int>? reminderLeadDays,
    String? selectedDocumentId,
    bool clearSelectedDocument = false,
    bool? showSensitiveMetadata,
  }) {
    return DocumentVaultState(
      documents: documents ?? this.documents,
      categories: categories ?? this.categories,
      fileReferences: fileReferences ?? this.fileReferences,
      filter: filter ?? this.filter,
      viewMode: viewMode ?? this.viewMode,
      isVaultLocked: isVaultLocked ?? this.isVaultLocked,
      biometricPreference: biometricPreference ?? this.biometricPreference,
      autoLockMinutes: autoLockMinutes ?? this.autoLockMinutes,
      reminderLeadDays: reminderLeadDays ?? this.reminderLeadDays,
      selectedDocumentId: clearSelectedDocument
          ? null
          : (selectedDocumentId ?? this.selectedDocumentId),
      showSensitiveMetadata:
          showSensitiveMetadata ?? this.showSensitiveMetadata,
    );
  }
}

/// Manages session-only in-memory state for the Personal Financial Document Vault.
///
/// Intentionally does not persist metadata or file contents to disk, local
/// storage, or network endpoints.
class DocumentVaultController extends StateNotifier<DocumentVaultState> {
  DocumentVaultController({
    DateTime Function()? clock,
    List<FinancialDocument>? initialDocuments,
  }) : _clock = clock ?? DateTime.now,
       super(
         DocumentVaultState(
           documents: List.unmodifiable(initialDocuments ?? const []),
           categories: List.unmodifiable(
             DocumentCategoryDefaults.createDefaults((clock ?? DateTime.now)()),
           ),
           fileReferences: const {},
         ),
       );

  DateTime Function() get _now => _clock;
  final DateTime Function() _clock;
  int _idSeed = 0;

  String _nextId(String prefix) {
    _idSeed += 1;
    return '${prefix}_${_clock().microsecondsSinceEpoch}_$_idSeed';
  }

  @override
  void dispose() {
    for (final ref in state.fileReferences.values) {
      ref.dispose();
    }
    super.dispose();
  }

  /// Adds validated file drafts to the current session's in-memory vault.
  int addDocuments(List<NewVaultDocumentDraft> drafts) {
    if (drafts.isEmpty) return 0;
    final now = _now();
    final updatedRefs = Map<String, DocumentFileReference>.from(
      state.fileReferences,
    );
    final newDocs = <FinancialDocument>[];

    for (final draft in drafts) {
      final cleanTitle = draft.title.trim().isNotEmpty
          ? draft.title.trim()
          : draft.fileReference.fileName;
      updatedRefs[draft.fileReference.id] = draft.fileReference;

      newDocs.add(
        FinancialDocument(
          id: _nextId('doc'),
          title: cleanTitle,
          originalFileName: draft.fileReference.fileName,
          categoryId: draft.categoryId,
          fileExtension: draft.fileReference.fileExtension,
          mimeType: draft.fileReference.mimeType,
          fileSizeBytes: draft.fileReference.sizeBytes,
          institutionName: _normalizeOptional(draft.institutionName),
          referenceNumber: _normalizeOptional(draft.referenceNumber),
          documentDate: draft.documentDate,
          expiryDate: draft.expiryDate,
          tags: _normalizeTags(draft.tags),
          notes: _normalizeOptional(draft.notes),
          createdAt: now,
          updatedAt: now,
          fileReferenceId: draft.fileReference.id,
          isSampleDemo: false,
        ),
      );
    }

    state = state.copyWith(
      documents: List.unmodifiable([...newDocs, ...state.documents]),
      fileReferences: Map.unmodifiable(updatedRefs),
    );
    return newDocs.length;
  }

  /// Loads clearly labeled sample metadata records (no fake uploaded files).
  void loadSampleDemoData() {
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    final demoDocs = <FinancialDocument>[
      FinancialDocument(
        id: _nextId('demo'),
        title: 'Sample Salary Account Statement',
        originalFileName: 'sample_salary_statement_q4.pdf',
        categoryId: DocumentCategoryDefaults.bankStatementsId,
        fileExtension: 'pdf',
        mimeType: 'application/pdf',
        fileSizeBytes: 482400,
        institutionName: 'HDFC Bank',
        referenceNumber: 'ACC98411234',
        documentDate: today.subtract(const Duration(days: 12)),
        expiryDate: null,
        tags: const ['salary', 'q4', 'demo'],
        notes: 'Sample metadata entry for UI demonstration (no attached file).',
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 4)),
        isSampleDemo: true,
      ),
      FinancialDocument(
        id: _nextId('demo'),
        title: 'Sample Family Health Insurance Policy',
        originalFileName: 'sample_health_cover_policy.pdf',
        categoryId: DocumentCategoryDefaults.insuranceDocumentsId,
        fileExtension: 'pdf',
        mimeType: 'application/pdf',
        fileSizeBytes: 1245184,
        institutionName: 'Star Health Insurance',
        referenceNumber: 'POL77829012',
        documentDate: today.subtract(const Duration(days: 340)),
        expiryDate: today.add(const Duration(days: 12)),
        tags: const ['health', 'renewal', 'demo'],
        notes: 'Sample policy approaching renewal in 12 days.',
        createdAt: now.subtract(const Duration(days: 9)),
        updatedAt: now.subtract(const Duration(days: 9)),
        isSampleDemo: true,
      ),
      FinancialDocument(
        id: _nextId('demo'),
        title: 'Sample Tax Residency Certificate',
        originalFileName: 'sample_tax_cert_fy25.pdf',
        categoryId: DocumentCategoryDefaults.taxDocumentsId,
        fileExtension: 'pdf',
        mimeType: 'application/pdf',
        fileSizeBytes: 318200,
        institutionName: 'Income Tax Department',
        referenceNumber: 'TRC44098871',
        documentDate: today.subtract(const Duration(days: 380)),
        expiryDate: today.subtract(const Duration(days: 8)),
        tags: const ['tax', 'fy25', 'demo'],
        notes: 'Sample expired record to preview overdue tracking.',
        createdAt: now.subtract(const Duration(days: 20)),
        updatedAt: now.subtract(const Duration(days: 20)),
        isSampleDemo: true,
      ),
      FinancialDocument(
        id: _nextId('demo'),
        title: 'Sample Home Loan Agreement',
        originalFileName: 'sample_home_loan_schedule.docx',
        categoryId: DocumentCategoryDefaults.loanAgreementsId,
        fileExtension: 'docx',
        mimeType:
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        fileSizeBytes: 860120,
        institutionName: 'ICICI Home Finance',
        referenceNumber: 'LN55009182',
        documentDate: today.subtract(const Duration(days: 190)),
        expiryDate: today.add(const Duration(days: 180)),
        tags: const ['mortgage', 'agreement', 'demo'],
        notes: 'Sample loan agreement entry (metadata only).',
        createdAt: now.subtract(const Duration(days: 45)),
        updatedAt: now.subtract(const Duration(days: 45)),
        isSampleDemo: true,
      ),
    ];

    state = state.copyWith(
      documents: List.unmodifiable([...state.documents, ...demoDocs]),
    );
  }

  /// Updates editable metadata for a single document without replacing its file reference.
  bool updateDocumentMetadata({
    required String documentId,
    required String title,
    required String categoryId,
    String? institutionName,
    String? referenceNumber,
    DateTime? documentDate,
    bool clearDocumentDate = false,
    DateTime? expiryDate,
    bool clearExpiryDate = false,
    List<String>? tags,
    String? notes,
  }) {
    final idx = state.documents.indexWhere((d) => d.id == documentId);
    if (idx == -1) return false;
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return false;

    final current = state.documents[idx];
    final updated = current.copyWith(
      title: cleanTitle,
      categoryId: categoryId,
      institutionName: _normalizeOptional(institutionName),
      clearInstitutionName: _normalizeOptional(institutionName) == null,
      referenceNumber: _normalizeOptional(referenceNumber),
      clearReferenceNumber: _normalizeOptional(referenceNumber) == null,
      documentDate: documentDate,
      clearDocumentDate: clearDocumentDate,
      expiryDate: expiryDate,
      clearExpiryDate: clearExpiryDate,
      tags: tags != null ? _normalizeTags(tags) : current.tags,
      notes: _normalizeOptional(notes),
      clearNotes: _normalizeOptional(notes) == null,
      updatedAt: _now(),
    );

    final nextList = List<FinancialDocument>.from(state.documents);
    nextList[idx] = updated;
    state = state.copyWith(documents: List.unmodifiable(nextList));
    return true;
  }

  /// Moves a document into a different category and updates [updatedAt].
  void changeDocumentCategory(String documentId, String categoryId) {
    final idx = state.documents.indexWhere((d) => d.id == documentId);
    if (idx == -1) return;
    final current = state.documents[idx];
    if (current.categoryId == categoryId) return;

    final nextList = List<FinancialDocument>.from(state.documents);
    nextList[idx] = current.copyWith(categoryId: categoryId, updatedAt: _now());
    state = state.copyWith(documents: List.unmodifiable(nextList));
  }

  /// Updates or clears only a document's expiry date.
  void updateExpiryDate(String documentId, DateTime? expiryDate) {
    final idx = state.documents.indexWhere((d) => d.id == documentId);
    if (idx == -1) return;
    final current = state.documents[idx];
    final nextList = List<FinancialDocument>.from(state.documents);
    nextList[idx] = current.copyWith(
      expiryDate: expiryDate,
      clearExpiryDate: expiryDate == null,
      updatedAt: _now(),
    );
    state = state.copyWith(documents: List.unmodifiable(nextList));
  }

  /// Removes a single document from the session vault and frees its temporary file reference.
  void deleteDocument(String documentId) {
    final idx = state.documents.indexWhere((d) => d.id == documentId);
    if (idx == -1) return;

    final target = state.documents[idx];
    final updatedDocs = List<FinancialDocument>.from(state.documents)
      ..removeAt(idx);

    final updatedRefs = Map<String, DocumentFileReference>.from(
      state.fileReferences,
    );
    if (target.fileReferenceId != null) {
      final removedRef = updatedRefs.remove(target.fileReferenceId);
      removedRef?.dispose();
    }

    state = state.copyWith(
      documents: List.unmodifiable(updatedDocs),
      fileReferences: Map.unmodifiable(updatedRefs),
      clearSelectedDocument: state.selectedDocumentId == documentId,
    );
  }

  /// Adds a user-created custom category if its name is unique.
  DocumentCategory? addCustomCategory({
    required String name,
    required String iconKey,
    int accentColorValue = 0xFF0F766E,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    final duplicate = state.categories.any(
      (c) => c.name.toLowerCase() == trimmed.toLowerCase(),
    );
    if (duplicate) return null;

    final category = DocumentCategory(
      id: _nextId('cat'),
      name: trimmed,
      iconKey: iconKey,
      accentColorValue: accentColorValue,
      isDefault: false,
      createdAt: _now(),
    );
    state = state.copyWith(
      categories: List.unmodifiable([...state.categories, category]),
    );
    return category;
  }

  /// Renames a custom category (default categories are preserved unchanged).
  bool renameCustomCategory(String categoryId, String newName) {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return false;
    final idx = state.categories.indexWhere((c) => c.id == categoryId);
    if (idx == -1 || state.categories[idx].isDefault) return false;
    final duplicate = state.categories.any(
      (c) =>
          c.id != categoryId && c.name.toLowerCase() == trimmed.toLowerCase(),
    );
    if (duplicate) return false;

    final nextCategories = List<DocumentCategory>.from(state.categories);
    nextCategories[idx] = nextCategories[idx].copyWith(name: trimmed);
    state = state.copyWith(categories: List.unmodifiable(nextCategories));
    return true;
  }

  /// Deletes a custom category. Fails if non-empty unless [reassignToCategoryId] is provided.
  bool deleteCustomCategory(String categoryId, {String? reassignToCategoryId}) {
    final idx = state.categories.indexWhere((c) => c.id == categoryId);
    if (idx == -1 || state.categories[idx].isDefault) return false;

    final docsInCat = state.documents
        .where((d) => d.categoryId == categoryId)
        .length;

    if (docsInCat > 0 &&
        (reassignToCategoryId == null || reassignToCategoryId == categoryId)) {
      return false;
    }

    var nextDocs = state.documents;
    if (docsInCat > 0 && reassignToCategoryId != null) {
      final now = _now();
      nextDocs = state.documents
          .map(
            (d) => d.categoryId == categoryId
                ? d.copyWith(categoryId: reassignToCategoryId, updatedAt: now)
                : d,
          )
          .toList();
    }

    final nextCategories = List<DocumentCategory>.from(state.categories)
      ..removeAt(idx);
    final clearSelected = state.filter.selectedCategoryId == categoryId;

    state = state.copyWith(
      documents: List.unmodifiable(nextDocs),
      categories: List.unmodifiable(nextCategories),
      filter: clearSelected
          ? state.filter.copyWith(clearCategory: true)
          : state.filter,
    );
    return true;
  }

  // ── Filter, Search, Sort & View Controls ───────────────────────────────────

  void selectCategory(String? categoryId) {
    state = state.copyWith(
      filter: categoryId == null
          ? state.filter.copyWith(clearCategory: true)
          : state.filter.copyWith(selectedCategoryId: categoryId),
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(filter: state.filter.copyWith(searchQuery: query));
  }

  void setExpiryFilter(ExpiryFilterOption option) {
    state = state.copyWith(filter: state.filter.copyWith(expiryFilter: option));
  }

  void setDateFilter(DateAddedFilter option, {DateTimeRange? customRange}) {
    state = state.copyWith(
      filter: state.filter.copyWith(
        dateFilter: option,
        customDateRange: option == DateAddedFilter.custom ? customRange : null,
        clearCustomDateRange: option != DateAddedFilter.custom,
      ),
    );
  }

  void setSortOption(DocumentSortOption sortOption) {
    state = state.copyWith(
      filter: state.filter.copyWith(sortOption: sortOption),
    );
  }

  void clearAllFilters() {
    state = state.copyWith(filter: const VaultFilterState());
  }

  void setViewMode(VaultViewMode mode) {
    state = state.copyWith(viewMode: mode);
  }

  // ── UI-Only Session Access & Reminder Planning Controls ─────────────────────

  void toggleVaultLock() {
    state = state.copyWith(
      isVaultLocked: !state.isVaultLocked,
      showSensitiveMetadata: false,
    );
  }

  void setAutoLockMinutes(int minutes) {
    state = state.copyWith(autoLockMinutes: minutes);
  }

  void setBiometricPreference(bool enabled) {
    state = state.copyWith(biometricPreference: enabled);
  }

  void toggleReminderLeadDay(int days) {
    final next = Set<int>.from(state.reminderLeadDays);
    if (next.contains(days)) {
      next.remove(days);
    } else {
      next.add(days);
    }
    state = state.copyWith(reminderLeadDays: Set.unmodifiable(next));
  }

  static String? _normalizeOptional(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  static List<String> _normalizeTags(List<String> raw) {
    final seen = <String>{};
    final result = <String>[];
    for (final tag in raw) {
      final clean = tag.trim();
      if (clean.isEmpty) continue;
      final lower = clean.toLowerCase();
      if (seen.add(lower)) {
        result.add(clean);
      }
    }
    return List.unmodifiable(result);
  }
}

/// Auto-disposed session provider for the Personal Financial Document Vault.
final documentVaultProvider =
    StateNotifierProvider.autoDispose<
      DocumentVaultController,
      DocumentVaultState
    >((ref) => DocumentVaultController());
