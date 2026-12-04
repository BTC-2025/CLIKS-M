import 'package:flutter/foundation.dart';

import 'financial_tools_route.dart';

/// Immutable UI state for the Financial Tools Hub container.
class FinancialToolsHubState {
  final FinancialToolId? selectedTool;
  final Set<FinancialToolId> visitedTools;
  final FinancialToolFilterCategory categoryFilter;
  final String searchQuery;

  const FinancialToolsHubState({
    this.selectedTool,
    this.visitedTools = const {},
    this.categoryFilter = FinancialToolFilterCategory.all,
    this.searchQuery = '',
  });

  bool get hasActiveFilter =>
      categoryFilter != FinancialToolFilterCategory.all ||
      searchQuery.trim().isNotEmpty;

  FinancialToolsHubState copyWith({
    FinancialToolId? selectedTool,
    bool clearSelectedTool = false,
    Set<FinancialToolId>? visitedTools,
    FinancialToolFilterCategory? categoryFilter,
    String? searchQuery,
  }) {
    return FinancialToolsHubState(
      selectedTool: clearSelectedTool
          ? null
          : (selectedTool ?? this.selectedTool),
      visitedTools: visitedTools ?? this.visitedTools,
      categoryFilter: categoryFilter ?? this.categoryFilter,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

/// Coordinates dashboard filtering, lazy tool mounting, and state retention.
class FinancialToolsController extends ChangeNotifier {
  FinancialToolsController({FinancialToolId? initialTool})
    : _state = FinancialToolsHubState(
        selectedTool: initialTool,
        visitedTools: initialTool != null ? {initialTool} : const {},
      );

  FinancialToolsHubState _state;

  FinancialToolsHubState get state => _state;

  void openTool(FinancialToolId toolId) {
    final nextVisited = Set<FinancialToolId>.from(_state.visitedTools)
      ..add(toolId);
    _state = _state.copyWith(
      selectedTool: toolId,
      visitedTools: Set.unmodifiable(nextVisited),
    );
    notifyListeners();
  }

  void backToDashboard() {
    if (_state.selectedTool == null) return;
    _state = _state.copyWith(clearSelectedTool: true);
    notifyListeners();
  }

  void setCategoryFilter(FinancialToolFilterCategory category) {
    _state = _state.copyWith(categoryFilter: category);
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_state.searchQuery == query) return;
    _state = _state.copyWith(searchQuery: query);
    notifyListeners();
  }

  void clearFilters() {
    _state = _state.copyWith(
      categoryFilter: FinancialToolFilterCategory.all,
      searchQuery: '',
    );
    notifyListeners();
  }
}
