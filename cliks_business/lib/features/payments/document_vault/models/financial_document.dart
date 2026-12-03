import 'document_file_reference.dart';

/// Represents temporary in-memory metadata for a financial document.
///
/// File bytes live strictly inside [DocumentVaultState.fileReferences] keyed by
/// [fileReferenceId] so large payloads are kept separate from list metadata.
class FinancialDocument {
  final String id;
  final String title;
  final String originalFileName;
  final String categoryId;
  final String fileExtension;
  final String? mimeType;
  final int fileSizeBytes;
  final String? institutionName;
  final String? referenceNumber;
  final DateTime? documentDate;
  final DateTime? expiryDate;
  final List<String> tags;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? fileReferenceId;
  final bool isSampleDemo;

  const FinancialDocument({
    required this.id,
    required this.title,
    required this.originalFileName,
    required this.categoryId,
    required this.fileExtension,
    required this.fileSizeBytes,
    required this.createdAt,
    required this.updatedAt,
    this.mimeType,
    this.institutionName,
    this.referenceNumber,
    this.documentDate,
    this.expiryDate,
    this.tags = const [],
    this.notes,
    this.fileReferenceId,
    this.isSampleDemo = false,
  });

  DocumentFileKind get fileKind =>
      DocumentFileReference.resolveKind(fileExtension);

  bool get hasAttachedSessionFile =>
      !isSampleDemo && fileReferenceId != null && fileReferenceId!.isNotEmpty;

  /// Masks sensitive reference numbers by default (e.g., `****1234`).
  String? get maskedReferenceNumber {
    final raw = referenceNumber?.trim();
    if (raw == null || raw.isEmpty) return null;
    if (raw.length <= 4) {
      return List.filled(raw.length, '*').join();
    }
    return '****${raw.substring(raw.length - 4)}';
  }

  FinancialDocument copyWith({
    String? title,
    String? originalFileName,
    String? categoryId,
    String? fileExtension,
    String? mimeType,
    int? fileSizeBytes,
    String? institutionName,
    bool clearInstitutionName = false,
    String? referenceNumber,
    bool clearReferenceNumber = false,
    DateTime? documentDate,
    bool clearDocumentDate = false,
    DateTime? expiryDate,
    bool clearExpiryDate = false,
    List<String>? tags,
    String? notes,
    bool clearNotes = false,
    DateTime? updatedAt,
    String? fileReferenceId,
    bool? isSampleDemo,
  }) {
    return FinancialDocument(
      id: id,
      title: title ?? this.title,
      originalFileName: originalFileName ?? this.originalFileName,
      categoryId: categoryId ?? this.categoryId,
      fileExtension: fileExtension ?? this.fileExtension,
      mimeType: mimeType ?? this.mimeType,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      institutionName: clearInstitutionName
          ? null
          : (institutionName ?? this.institutionName),
      referenceNumber: clearReferenceNumber
          ? null
          : (referenceNumber ?? this.referenceNumber),
      documentDate: clearDocumentDate
          ? null
          : (documentDate ?? this.documentDate),
      expiryDate: clearExpiryDate ? null : (expiryDate ?? this.expiryDate),
      tags: tags ?? this.tags,
      notes: clearNotes ? null : (notes ?? this.notes),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      fileReferenceId: fileReferenceId ?? this.fileReferenceId,
      isSampleDemo: isSampleDemo ?? this.isSampleDemo,
    );
  }
}
