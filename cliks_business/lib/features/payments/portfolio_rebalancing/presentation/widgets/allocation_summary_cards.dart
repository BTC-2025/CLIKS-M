import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/portfolio_rebalancing_calculator.dart';
import '../../models/rebalancing_result.dart';
import 'portfolio_rebalancing_theme.dart';

class AllocationSummaryCards extends StatelessWidget {
  final RebalancingResult result;

  const AllocationSummaryCards({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final largest = result.largestDriftAsset;
    final statusHeadline = !result.hasPositivePortfolio
        ? 'No Active Balance'
        : (result.assetsOutsideToleranceCount == 0
              ? 'Aligned / Within Band'
              : 'Rebalancing Calculated');
    final statusSub = !result.hasPositivePortfolio
        ? 'Enter positive portfolio values or use Allocate New Investment below.'
        : (result.netRebalancingDifference.abs() > 0.05
              ? 'Projected portfolio matches target (Net Buy/Sell rounding diff: ${PortfolioRebalancingCalculator.formatInr(result.netRebalancingDifference, showPositiveSign: true)})'
              : 'Projected portfolio matches your target allocation (${PortfolioRebalancingCalculator.formatInr(result.totalPortfolioValue)}).');

    return Column(
      children: [
        // Card 1 — Total Portfolio Value
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                PortfolioRebalancingTheme.deepNavy,
                PortfolioRebalancingTheme.forestGreen,
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: PortfolioRebalancingTheme.forestGreen.withValues(
                  alpha: 0.2,
                ),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Icon(
                        LucideIcons.pieChart,
                        size: 15,
                        color: PortfolioRebalancingTheme.brightGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text(
                      'Total Portfolio Value',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFD1FAE5),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  PortfolioRebalancingCalculator.formatInr(
                    result.totalPortfolioValue,
                  ),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.4,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Current market value of your portfolio',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFA7F3D0),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Cards 2 - 5
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCols = constraints.maxWidth >= 500;
            final card2 = _SummaryKpiCard(
              title: 'Total Amount to Buy',
              value: PortfolioRebalancingCalculator.formatInr(
                result.totalBuyAmount,
              ),
              caption: 'Estimated purchase adjustments',
              icon: LucideIcons.arrowUpRight,
              accent: PortfolioRebalancingTheme.emerald,
            );
            final card3 = _SummaryKpiCard(
              title: 'Total Amount to Sell',
              value: PortfolioRebalancingCalculator.formatInr(
                result.totalSellAmount,
              ),
              caption: 'Estimated sale adjustments',
              icon: LucideIcons.arrowDownRight,
              accent: PortfolioRebalancingTheme.coral,
            );
            final card4 = _SummaryKpiCard(
              title: 'Allocation Difference',
              value: '${result.assetsOutsideToleranceCount} Asset(s)',
              caption: largest != null && result.hasPositivePortfolio
                  ? 'Assets requiring rebalancing · Max drift: ${largest.assetName} (${PortfolioRebalancingCalculator.formatPp(largest.allocationDifferencePp)})'
                  : 'Assets requiring rebalancing',
              icon: LucideIcons.slidersHorizontal,
              accent: PortfolioRebalancingTheme.warningAmber,
            );
            final card5 = _SummaryKpiCard(
              title: 'Post-Rebalancing Status',
              value: statusHeadline,
              caption: 'Projected portfolio allocation · $statusSub',
              icon: LucideIcons.checkCircle2,
              accent: PortfolioRebalancingTheme.infoBlue,
            );

            if (!twoCols) {
              return Column(
                children: [
                  card2,
                  const SizedBox(height: 10),
                  card3,
                  const SizedBox(height: 10),
                  card4,
                  const SizedBox(height: 10),
                  card5,
                ],
              );
            }
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(child: card2),
                    const SizedBox(width: 12),
                    Expanded(child: card3),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: card4),
                    const SizedBox(width: 12),
                    Expanded(child: card5),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SummaryKpiCard extends StatelessWidget {
  final String title;
  final String value;
  final String caption;
  final IconData icon;
  final Color accent;

  const _SummaryKpiCard({
    required this.title,
    required this.value,
    required this.caption,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: PortfolioRebalancingTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(child: Icon(icon, size: 14.5, color: accent)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: PortfolioRebalancingTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: accent,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            caption,
            style: const TextStyle(
              fontSize: 11.5,
              color: PortfolioRebalancingTheme.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
