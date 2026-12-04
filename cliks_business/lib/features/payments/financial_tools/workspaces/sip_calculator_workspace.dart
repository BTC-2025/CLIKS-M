import 'package:flutter/material.dart';

import '../../sip_calculator/presentation/pages/sip_calculator_page.dart';

/// Internal workspace wrapper preserving the full SIP & Compound Interest Calculator inside the hub.
class SipCalculatorWorkspace extends StatelessWidget {
  const SipCalculatorWorkspace({super.key});

  @override
  Widget build(BuildContext context) {
    return const SipCalculatorPage(key: ValueKey('workspace_sip_calculator'));
  }
}
