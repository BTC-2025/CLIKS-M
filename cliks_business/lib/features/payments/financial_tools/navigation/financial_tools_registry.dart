import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'financial_tools_route.dart';

/// Single centralized registry defining all tools in the Financial Tools Hub.
///
/// Adding a future tool requires adding one definition here and wiring its
/// internal workspace builder without introducing a new sidebar entry.
class FinancialToolsRegistry {
  FinancialToolsRegistry._();

  static const List<FinancialToolDefinition> tools = [
    FinancialToolDefinition(
      id: FinancialToolId.simulator,
      title: 'Financial Simulator',
      shortTitle: 'Financial Simulator',
      category: FinancialToolCategory.simulator,
      description:
          'Explore how purchases, loans and financial decisions could affect your available money, monthly cash flow and savings.',
      highlights: [
        'Purchase scenario',
        'Cash vs EMI comparison',
        'Projected cash flow',
        'Savings impact',
      ],
      buttonLabel: 'Open Simulator',
      keywords: [
        'simulator',
        'emi',
        'purchase',
        'loan',
        'cash flow',
        'savings',
        'affordability',
      ],
      icon: LucideIcons.calculator,
      accentColorValue: 0xFF07543F,
      isFeatured: true,
    ),
    FinancialToolDefinition(
      id: FinancialToolId.inflationCalculator,
      title: 'Inflation Impact Calculator',
      shortTitle: 'Inflation Calculator',
      category: FinancialToolCategory.calculator,
      description:
          'Understand how inflation changes the future cost of purchases and the purchasing power of money.',
      highlights: [
        'Future cost estimation',
        'Purchasing power analysis',
        'Future savings target',
        'Inflation scenario comparison',
      ],
      buttonLabel: 'Open Calculator',
      keywords: [
        'inflation',
        'purchasing power',
        'future cost',
        'prices',
        'savings target',
        'cpi',
      ],
      icon: LucideIcons.percent,
      accentColorValue: 0xFF0D5BD7,
    ),
    FinancialToolDefinition(
      id: FinancialToolId.retirementPlanner,
      title: 'Retirement & Future Wealth Planner',
      shortTitle: 'Retirement Planner',
      category: FinancialToolCategory.calculator,
      description:
          'Estimate your retirement corpus through monthly contributions, investment returns and inflation.',
      highlights: [
        'Current age and retirement age',
        'Monthly investment',
        'Projected retirement corpus',
        'Inflation-adjusted wealth',
      ],
      buttonLabel: 'Open Planner',
      keywords: [
        'retirement',
        'corpus',
        'wealth',
        'investment',
        'withdrawal',
        'age',
        'pension',
      ],
      icon: LucideIcons.landmark,
      accentColorValue: 0xFF059669,
      isFeatured: true,
    ),
    FinancialToolDefinition(
      id: FinancialToolId.portfolioRebalancing,
      title: 'Portfolio Rebalancing Calculator',
      shortTitle: 'Portfolio Rebalancing',
      category: FinancialToolCategory.calculator,
      description:
          'Compare your existing asset allocation with your target allocation and calculate the adjustments required.',
      highlights: [
        'Current allocation',
        'Target allocation',
        'BUY / SELL adjustments',
        'Portfolio distribution',
      ],
      buttonLabel: 'Open Calculator',
      keywords: [
        'portfolio',
        'rebalancing',
        'allocation',
        'equity',
        'debt',
        'drift',
        'investment',
      ],
      icon: LucideIcons.scale,
      accentColorValue: 0xFF7B61FF,
    ),
    FinancialToolDefinition(
      id: FinancialToolId.sipCalculator,
      title: 'SIP & Compound Interest Calculator',
      shortTitle: 'SIP Calculator',
      category: FinancialToolCategory.calculator,
      description:
          'Estimate how regular monthly investments or lump-sum investments could grow over time through compounding.',
      highlights: [
        'Monthly SIP',
        'Investment duration',
        'Expected return',
        'Estimated maturity amount',
      ],
      buttonLabel: 'Open Calculator',
      keywords: [
        'sip',
        'compound interest',
        'lump sum',
        'investment',
        'maturity',
        'step-up',
        'wealth',
      ],
      icon: LucideIcons.trendingUp,
      accentColorValue: 0xFF087F5B,
      isFeatured: true,
    ),
    FinancialToolDefinition(
      id: FinancialToolId.documentVault,
      title: 'Personal Financial Document Vault',
      shortTitle: 'Document Vault',
      category: FinancialToolCategory.documentManagement,
      description:
          'Organize your financial documents, search records, manage categories and track expiry dates.',
      highlights: [
        'Bank statements',
        'Insurance documents',
        'Loan agreements',
        'Tax documents and receipts',
      ],
      buttonLabel: 'Open Vault',
      keywords: [
        'document',
        'vault',
        'bank statement',
        'insurance',
        'loan agreement',
        'tax',
        'receipts',
        'expiry',
      ],
      icon: LucideIcons.folderLock,
      accentColorValue: 0xFFD97706,
      footerNote: 'Session-only UI prototype (no persistent cloud storage)',
    ),
  ];

  static FinancialToolDefinition byId(FinancialToolId id) {
    return tools.firstWhere((t) => t.id == id);
  }

  static int get totalCount => tools.length;

  static int countByCategory(FinancialToolCategory category) {
    return tools.where((t) => t.category == category).length;
  }

  static List<FinancialToolDefinition> get featuredTools =>
      tools.where((t) => t.isFeatured).toList(growable: false);

  static List<FinancialToolDefinition> filterTools({
    required FinancialToolFilterCategory categoryFilter,
    required String searchQuery,
  }) {
    final normalized = searchQuery.trim().toLowerCase();
    final targetCat = categoryFilter.matchingCategory;

    return tools
        .where((tool) {
          if (targetCat != null && tool.category != targetCat) {
            return false;
          }
          if (normalized.isEmpty) {
            return true;
          }
          final searchable = <String>[
            tool.title,
            tool.shortTitle,
            tool.description,
            tool.category.label,
            tool.category.filterLabel,
            ...tool.highlights,
            ...tool.keywords,
          ];
          return searchable.any(
            (item) => item.toLowerCase().contains(normalized),
          );
        })
        .toList(growable: false);
  }
}
