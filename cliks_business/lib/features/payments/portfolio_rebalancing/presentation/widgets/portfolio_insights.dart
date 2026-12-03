import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'portfolio_rebalancing_theme.dart';

class PortfolioInsightsCard extends StatelessWidget {
  final List<String> insights;
  final bool isMobile;

  const PortfolioInsightsCard({
    super.key,
    required this.insights,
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
          const Row(
            children: [
              Icon(
                LucideIcons.lightbulb,
                size: 17,
                color: PortfolioRebalancingTheme.forestGreen,
              ),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Portfolio Insights',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: PortfolioRebalancingTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Deterministic observations computed strictly from your entered values and targets',
            style: TextStyle(
              fontSize: 12,
              color: PortfolioRebalancingTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          ...insights.map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Icon(
                      LucideIcons.checkCircle2,
                      size: 14,
                      color: PortfolioRebalancingTheme.emerald,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      text,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: PortfolioRebalancingTheme.textPrimary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
