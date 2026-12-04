import 'package:flutter/material.dart';

import '../../pages/financial_simulator_page.dart';

/// Internal workspace wrapper preserving the full Financial Simulator inside the hub.
class FinancialSimulatorWorkspace extends StatelessWidget {
  const FinancialSimulatorWorkspace({super.key});

  @override
  Widget build(BuildContext context) {
    return const FinancialSimulatorPage(key: ValueKey('workspace_simulator'));
  }
}
