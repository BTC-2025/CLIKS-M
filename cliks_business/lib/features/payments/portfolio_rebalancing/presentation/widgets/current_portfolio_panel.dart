import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/portfolio_rebalancing_calculator.dart';
import 'portfolio_rebalancing_theme.dart';

class AssetRowControllers {
  final String id;
  final TextEditingController nameController;
  final TextEditingController valueController;
  final TextEditingController targetController;

  AssetRowControllers({
    required this.id,
    required String name,
    required String value,
    required String target,
  }) : nameController = TextEditingController(text: name),
       valueController = TextEditingController(text: value),
       targetController = TextEditingController(text: target);

  void dispose() {
    nameController.dispose();
    valueController.dispose();
    targetController.dispose();
  }
}

class CurrentPortfolioPanel extends StatelessWidget {
  final List<AssetRowControllers> rows;
  final double liveTotalValue;
  final Map<String, String> nameErrors;
  final Map<String, String> valueErrors;
  final VoidCallback onChanged;
  final VoidCallback onAddAsset;
  final void Function(String assetId) onRemoveAsset;
  final bool isMobile;

  const CurrentPortfolioPanel({
    super.key,
    required this.rows,
    required this.liveTotalValue,
    required this.nameErrors,
    required this.valueErrors,
    required this.onChanged,
    required this.onAddAsset,
    required this.onRemoveAsset,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: PortfolioRebalancingTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: PortfolioRebalancingTheme.mintBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Icon(
                        LucideIcons.briefcase,
                        size: 16,
                        color: PortfolioRebalancingTheme.forestGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Flexible(
                    child: Text(
                      'Current Portfolio',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: PortfolioRebalancingTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: PortfolioRebalancingTheme.mainCanvas,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: PortfolioRebalancingTheme.border),
                ),
                child: const Text(
                  'Editable Sample Values',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: PortfolioRebalancingTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Enter the current market value of each asset class in your portfolio.',
            style: TextStyle(
              fontSize: 12,
              color: PortfolioRebalancingTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 14),

          // Live Total Value Strip
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: PortfolioRebalancingTheme.mintBg.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: PortfolioRebalancingTheme.brightGreen.withValues(
                  alpha: 0.35,
                ),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                const Text(
                  'Total Current Portfolio Value',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: PortfolioRebalancingTheme.forestGreen,
                  ),
                ),
                Text(
                  PortfolioRebalancingCalculator.formatInr(liveTotalValue),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: PortfolioRebalancingTheme.forestGreen,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          if (rows.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: PortfolioRebalancingTheme.mainCanvas,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: PortfolioRebalancingTheme.border),
              ),
              child: const Text(
                'No asset classes added yet. Tap Add Asset below to add an investment category.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: PortfolioRebalancingTheme.textSecondary,
                ),
              ),
            )
          else
            ...rows.map((row) {
              final val =
                  PortfolioRebalancingCalculator.parseNonNegativeNumber(
                    row.valueController.text,
                  ) ??
                  0.0;
              final pct = liveTotalValue > 0.005
                  ? (val / liveTotalValue) * 100.0
                  : 0.0;
              final nameErr = nameErrors[row.id];
              final valErr = valueErrors[row.id];

              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: PortfolioRebalancingTheme.mainCanvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: (nameErr != null || valErr != null)
                        ? Colors.red.withValues(alpha: 0.7)
                        : PortfolioRebalancingTheme.border,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Asset Class',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      PortfolioRebalancingTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              TextField(
                                controller: row.nameController,
                                onChanged: (_) => onChanged(),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: PortfolioRebalancingTheme.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'e.g. Domestic Equity',
                                  isDense: true,
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 9,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(9),
                                    borderSide: const BorderSide(
                                      color: PortfolioRebalancingTheme.border,
                                    ),
                                  ),
                                ),
                              ),
                              if (nameErr != null) ...[
                                const SizedBox(height: 3),
                                Text(
                                  nameErr,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.red,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Current Market Value (₹)',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      PortfolioRebalancingTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              TextField(
                                controller: row.valueController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r'[0-9.,]'),
                                  ),
                                ],
                                onChanged: (_) => onChanged(),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: PortfolioRebalancingTheme.textPrimary,
                                ),
                                decoration: InputDecoration(
                                  prefixText: '₹ ',
                                  hintText: '0',
                                  isDense: true,
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 9,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(9),
                                    borderSide: const BorderSide(
                                      color: PortfolioRebalancingTheme.border,
                                    ),
                                  ),
                                ),
                              ),
                              if (valErr != null) ...[
                                const SizedBox(height: 3),
                                Text(
                                  valErr,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.red,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        Padding(
                          padding: const EdgeInsets.only(top: 18),
                          child: IconButton(
                            onPressed: () => onRemoveAsset(row.id),
                            tooltip: 'Remove asset',
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(
                              LucideIcons.trash2,
                              size: 16,
                              color: PortfolioRebalancingTheme.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      liveTotalValue > 0.005
                          ? 'Current Allocation: ${pct.toStringAsFixed(2)}%'
                          : 'Current Allocation: 0.00% (Portfolio total is ₹0)',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: PortfolioRebalancingTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              );
            }),

          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: onAddAsset,
            icon: const Icon(LucideIcons.plus, size: 16),
            label: const Text(
              'Add Asset',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: PortfolioRebalancingTheme.forestGreen,
              side: const BorderSide(
                color: PortfolioRebalancingTheme.forestGreen,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
