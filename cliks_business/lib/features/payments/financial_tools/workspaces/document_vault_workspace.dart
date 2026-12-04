import 'package:flutter/material.dart';

import '../../document_vault/logic/document_file_handler.dart';
import '../../document_vault/presentation/pages/document_vault_page.dart';

/// Internal workspace wrapper preserving the full Personal Financial Document Vault inside the hub.
class DocumentVaultWorkspace extends StatelessWidget {
  final DocumentFileHandler? fileHandler;
  final DateTime? referenceNow;

  const DocumentVaultWorkspace({
    super.key,
    this.fileHandler,
    this.referenceNow,
  });

  @override
  Widget build(BuildContext context) {
    return PersonalDocumentVaultPage(
      key: const ValueKey('workspace_document_vault'),
      fileHandler: fileHandler,
      referenceNow: referenceNow,
    );
  }
}
