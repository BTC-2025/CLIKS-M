import 'package:flutter/material.dart';

/// Identifiers for all internal workspaces hosted in the Financial Tools Hub.
enum FinancialToolId {
  simulator,
  inflationCalculator,
  retirementPlanner,
  portfolioRebalancing,
  sipCalculator,
  documentVault,
}

/// Top-level functional categories inside the Financial Tools Hub.
enum FinancialToolCategory {
  calculator('Financial Calculators', 'Calculators'),
  simulator('Financial Simulator', 'Simulators'),
  documentManagement('Document Management', 'Document Management');

  final String label;
  final String filterLabel;

  const FinancialToolCategory(this.label, this.filterLabel);
}

/// Dashboard category filter selection.
enum FinancialToolFilterCategory {
  all('All Tools'),
  calculator('Calculators'),
  simulator('Simulators'),
  documentManagement('Document Management');

  final String label;

  const FinancialToolFilterCategory(this.label);

  FinancialToolCategory? get matchingCategory {
    switch (this) {
      case FinancialToolFilterCategory.all:
        return null;
      case FinancialToolFilterCategory.calculator:
        return FinancialToolCategory.calculator;
      case FinancialToolFilterCategory.simulator:
        return FinancialToolCategory.simulator;
      case FinancialToolFilterCategory.documentManagement:
        return FinancialToolCategory.documentManagement;
    }
  }
}

/// Metadata descriptor for a single internal financial tool workspace.
class FinancialToolDefinition {
  final FinancialToolId id;
  final String title;
  final String shortTitle;
  final FinancialToolCategory category;
  final String description;
  final List<String> highlights;
  final String buttonLabel;
  final List<String> keywords;
  final IconData icon;
  final int accentColorValue;
  final bool isFeatured;
  final String? footerNote;

  const FinancialToolDefinition({
    required this.id,
    required this.title,
    required this.shortTitle,
    required this.category,
    required this.description,
    required this.highlights,
    required this.buttonLabel,
    required this.keywords,
    required this.icon,
    required this.accentColorValue,
    this.isFeatured = false,
    this.footerNote,
  });

  Color get accentColor => Color(accentColorValue);
}
