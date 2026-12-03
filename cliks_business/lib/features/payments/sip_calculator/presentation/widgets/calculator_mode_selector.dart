import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/sip_calculator_inputs.dart';
import 'sip_calculator_theme.dart';

class CalculatorModeSelector extends StatelessWidget {
  final SipCalculatorMode mode;
  final void Function(SipCalculatorMode nextMode) onChanged;

  const CalculatorModeSelector({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: SipCalculatorTheme.mainCanvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SipCalculatorTheme.border),
      ),
      child: Row(
        children: [
          _tab(
            label: 'SIP Calculator',
            icon: LucideIcons.repeat,
            selected: mode == SipCalculatorMode.sip,
            onTap: () => onChanged(SipCalculatorMode.sip),
          ),
          _tab(
            label: 'Lump-Sum Compound Interest',
            icon: LucideIcons.landmark,
            selected: mode == SipCalculatorMode.lumpSum,
            onTap: () => onChanged(SipCalculatorMode.lumpSum),
          ),
        ],
      ),
    );
  }

  Widget _tab({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? SipCalculatorTheme.forestGreen
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected
                    ? Colors.white
                    : SipCalculatorTheme.textSecondary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? Colors.white
                        : SipCalculatorTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
