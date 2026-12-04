import 'package:flutter/material.dart';

import '../../pages/inflation_calculator_page.dart';

/// Internal workspace wrapper preserving the full Inflation Impact Calculator inside the hub.
class InflationCalculatorWorkspace extends StatelessWidget {
  const InflationCalculatorWorkspace({super.key});

  @override
  Widget build(BuildContext context) {
    return const InflationCalculatorPage(
      key: ValueKey('workspace_inflation_calculator'),
    );
  }
}
