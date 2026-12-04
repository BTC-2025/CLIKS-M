import 'package:flutter/material.dart';

import '../../retirement_planner/presentation/pages/retirement_planner_page.dart';

/// Internal workspace wrapper preserving the full Retirement & Future Wealth Planner inside the hub.
class RetirementPlannerWorkspace extends StatelessWidget {
  const RetirementPlannerWorkspace({super.key});

  @override
  Widget build(BuildContext context) {
    return const RetirementPlannerPage(
      key: ValueKey('workspace_retirement_planner'),
    );
  }
}
