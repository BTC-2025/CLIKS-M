import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Represents a financial document category inside the Document Vault.
class DocumentCategory {
  final String id;
  final String name;
  final String iconKey;
  final int accentColorValue;
  final bool isDefault;
  final DateTime createdAt;

  const DocumentCategory({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.accentColorValue,
    required this.isDefault,
    required this.createdAt,
  });

  Color get accentColor => Color(accentColorValue);

  IconData get icon => VaultCategoryIcon.iconFor(iconKey);

  DocumentCategory copyWith({
    String? name,
    String? iconKey,
    int? accentColorValue,
  }) {
    return DocumentCategory(
      id: id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      isDefault: isDefault,
      createdAt: createdAt,
    );
  }
}

/// Uniform mapping between serializable category icon keys and Lucide icons.
class VaultCategoryIcon {
  VaultCategoryIcon._();

  static const Map<String, IconData> options = {
    'bank': LucideIcons.landmark,
    'loan': LucideIcons.fileSignature,
    'insurance': LucideIcons.shieldCheck,
    'investment': LucideIcons.trendingUp,
    'tax': LucideIcons.fileSpreadsheet,
    'receipt': LucideIcons.receipt,
    'certificate': LucideIcons.award,
    'other': LucideIcons.folder,
    'wallet': LucideIcons.wallet,
    'card': LucideIcons.creditCard,
    'building': LucideIcons.building2,
    'briefcase': LucideIcons.briefcase,
  };

  static const Map<String, String> labels = {
    'bank': 'Bank',
    'loan': 'Agreement',
    'insurance': 'Protection',
    'investment': 'Growth',
    'tax': 'Tax Ledger',
    'receipt': 'Receipt',
    'certificate': 'Certificate',
    'other': 'Folder',
    'wallet': 'Wallet',
    'card': 'Card',
    'building': 'Organization',
    'briefcase': 'Portfolio',
  };

  static IconData iconFor(String key) => options[key] ?? LucideIcons.folder;
}

/// Default document categories required for the Personal Financial Document Vault.
class DocumentCategoryDefaults {
  DocumentCategoryDefaults._();

  static const String bankStatementsId = 'bank_statements';
  static const String loanAgreementsId = 'loan_agreements';
  static const String insuranceDocumentsId = 'insurance_documents';
  static const String investmentStatementsId = 'investment_statements';
  static const String taxDocumentsId = 'tax_documents';
  static const String receiptsBillsId = 'receipts_bills';
  static const String financialCertificatesId = 'financial_certificates';
  static const String otherDocumentsId = 'other_documents';

  static List<DocumentCategory> createDefaults(DateTime anchorDate) {
    return [
      DocumentCategory(
        id: bankStatementsId,
        name: 'Bank Statements',
        iconKey: 'bank',
        accentColorValue: 0xFF0D5BD7,
        isDefault: true,
        createdAt: anchorDate,
      ),
      DocumentCategory(
        id: loanAgreementsId,
        name: 'Loan Agreements',
        iconKey: 'loan',
        accentColorValue: 0xFF7B61FF,
        isDefault: true,
        createdAt: anchorDate,
      ),
      DocumentCategory(
        id: insuranceDocumentsId,
        name: 'Insurance Documents',
        iconKey: 'insurance',
        accentColorValue: 0xFF059669,
        isDefault: true,
        createdAt: anchorDate,
      ),
      DocumentCategory(
        id: investmentStatementsId,
        name: 'Investment Statements',
        iconKey: 'investment',
        accentColorValue: 0xFF0F766E,
        isDefault: true,
        createdAt: anchorDate,
      ),
      DocumentCategory(
        id: taxDocumentsId,
        name: 'Tax Documents',
        iconKey: 'tax',
        accentColorValue: 0xFFD97706,
        isDefault: true,
        createdAt: anchorDate,
      ),
      DocumentCategory(
        id: receiptsBillsId,
        name: 'Receipts & Bills',
        iconKey: 'receipt',
        accentColorValue: 0xFFE11D48,
        isDefault: true,
        createdAt: anchorDate,
      ),
      DocumentCategory(
        id: financialCertificatesId,
        name: 'Financial Certificates',
        iconKey: 'certificate',
        accentColorValue: 0xFF0284C7,
        isDefault: true,
        createdAt: anchorDate,
      ),
      DocumentCategory(
        id: otherDocumentsId,
        name: 'Other Documents',
        iconKey: 'other',
        accentColorValue: 0xFF475569,
        isDefault: true,
        createdAt: anchorDate,
      ),
    ];
  }
}
