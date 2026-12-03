import 'dart:typed_data';

/// View mode options for the Personal Financial Document Vault collection.
enum VaultViewMode { grid, list }

/// Logical document file type category used for icons and preview handling.
enum DocumentFileKind { pdf, image, word, spreadsheet, unknown }

/// Temporary in-memory reference for a file selected during the current session.
///
/// File bytes live strictly in memory for the current session and are cleared
/// when the document is deleted or the session ends. Full filesystem paths are
/// intentionally omitted.
class DocumentFileReference {
  final String id;
  final String fileName;
  final String fileExtension;
  final String? mimeType;
  final int sizeBytes;
  Uint8List? bytes;

  DocumentFileReference({
    required this.id,
    required this.fileName,
    required this.fileExtension,
    required this.sizeBytes,
    this.mimeType,
    this.bytes,
  });

  /// Whether actual file bytes are loaded in this session's memory.
  bool get hasBytes => bytes != null && bytes!.isNotEmpty;

  /// Releases the temporary in-memory byte buffer when a file is removed.
  void dispose() {
    bytes = null;
  }

  /// Resolves the UI file kind from the normalized extension.
  static DocumentFileKind resolveKind(String extension) {
    final ext = extension.trim().toLowerCase().replaceFirst('.', '');
    switch (ext) {
      case 'pdf':
        return DocumentFileKind.pdf;
      case 'jpg':
      case 'jpeg':
      case 'png':
        return DocumentFileKind.image;
      case 'doc':
      case 'docx':
        return DocumentFileKind.word;
      case 'xls':
      case 'xlsx':
        return DocumentFileKind.spreadsheet;
      default:
        return DocumentFileKind.unknown;
    }
  }
}
