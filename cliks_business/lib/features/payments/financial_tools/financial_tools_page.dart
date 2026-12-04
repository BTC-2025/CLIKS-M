import 'package:flutter/material.dart';

import '../document_vault/logic/document_file_handler.dart';
import 'dashboard/financial_tools_dashboard.dart';
import 'navigation/financial_tools_controller.dart';
import 'navigation/financial_tools_registry.dart';
import 'navigation/financial_tools_route.dart';
import 'widgets/workspace_header.dart';
import 'workspaces/document_vault_workspace.dart';
import 'workspaces/financial_simulator_workspace.dart';
import 'workspaces/inflation_calculator_workspace.dart';
import 'workspaces/portfolio_rebalancing_workspace.dart';
import 'workspaces/retirement_planner_workspace.dart';
import 'workspaces/sip_calculator_workspace.dart';

/// Centralized Financial Tools Hub under Payments.
///
/// Renders the central landing dashboard initially and lazily mounts each
/// selected internal tool workspace inside the same section while preserving
/// temporary in-memory state when returning to the dashboard or switching tools.
class FinancialToolsPage extends StatefulWidget {
  final FinancialToolId? initialTool;
  final DocumentFileHandler? documentFileHandler;
  final DateTime? documentReferenceNow;

  const FinancialToolsPage({
    super.key,
    this.initialTool,
    this.documentFileHandler,
    this.documentReferenceNow,
  });

  @override
  State<FinancialToolsPage> createState() => _FinancialToolsPageState();
}

class _FinancialToolsPageState extends State<FinancialToolsPage> {
  late final FinancialToolsController _controller;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = FinancialToolsController(initialTool: widget.initialTool);
  }

  @override
  void didUpdateWidget(covariant FinancialToolsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTool != oldWidget.initialTool) {
      if (widget.initialTool != null) {
        _controller.openTool(widget.initialTool!);
      } else {
        _controller.backToDashboard();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildWorkspace(FinancialToolId id) {
    switch (id) {
      case FinancialToolId.simulator:
        return const FinancialSimulatorWorkspace();
      case FinancialToolId.inflationCalculator:
        return const InflationCalculatorWorkspace();
      case FinancialToolId.retirementPlanner:
        return const RetirementPlannerWorkspace();
      case FinancialToolId.portfolioRebalancing:
        return const PortfolioRebalancingWorkspace();
      case FinancialToolId.sipCalculator:
        return const SipCalculatorWorkspace();
      case FinancialToolId.documentVault:
        return DocumentVaultWorkspace(
          fileHandler: widget.documentFileHandler,
          referenceNow: widget.documentReferenceNow,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final state = _controller.state;
        final activeTool = state.selectedTool;
        final orderedIds = FinancialToolId.values;
        final stackIndex = activeTool == null
            ? 0
            : orderedIds.indexOf(activeTool) + 1;

        return Column(
          children: [
            if (activeTool != null)
              WorkspaceHeader(
                tool: FinancialToolsRegistry.byId(activeTool),
                onBackToDashboard: _controller.backToDashboard,
              ),
            Expanded(
              child: IndexedStack(
                index: stackIndex,
                children: [
                  FinancialToolsDashboard(
                    searchController: _searchController,
                    selectedCategory: state.categoryFilter,
                    searchQuery: state.searchQuery,
                    onSearchChanged: _controller.setSearchQuery,
                    onClearSearch: () {
                      _searchController.clear();
                      _controller.setSearchQuery('');
                    },
                    onCategoryChanged: _controller.setCategoryFilter,
                    onClearFilters: () {
                      _searchController.clear();
                      _controller.clearFilters();
                    },
                    onOpenTool: _controller.openTool,
                  ),
                  for (final id in orderedIds)
                    if (state.visitedTools.contains(id))
                      _buildWorkspace(id)
                    else
                      const SizedBox.shrink(),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
