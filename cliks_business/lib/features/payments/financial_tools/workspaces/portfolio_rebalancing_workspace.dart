import 'package:flutter/material.dart';

import '../../portfolio_rebalancing/presentation/pages/portfolio_rebalancing_page.dart';

/// Internal workspace wrapper preserving the full Portfolio Rebalancing Calculator inside the hub.
class PortfolioRebalancingWorkspace extends StatelessWidget {
  const PortfolioRebalancingWorkspace({super.key});

  @override
  Widget build(BuildContext context) {
    return const PortfolioRebalancingPage(
      key: ValueKey('workspace_portfolio_rebalancing'),
    );
  }
}
