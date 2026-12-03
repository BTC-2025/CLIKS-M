import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/retirement_calculator.dart';
import '../../models/retirement_projection_result.dart';
import 'retirement_planner_theme.dart';

class RetirementSummaryCards extends StatelessWidget {
  final RetirementProjectionResult result;

  const RetirementSummaryCards({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final nominalIncome = RetirementCalculator.formatInr(
      result.estimatedMonthlyRetirementIncome,
    );
    final todayIncome = RetirementCalculator.formatInr(
      result.monthlyIncomeInTodayMoney,
    );

    return Column(
      children: [
        // Card 1 — Projected Retirement Corpus (Prominent Hero Card)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                RetirementPlannerTheme.deepNavy,
                RetirementPlannerTheme.forestGreen,
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: RetirementPlannerTheme.forestGreen.withValues(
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
              Wrap(
                spacing: 8,
                runSpacing: 6,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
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
                            LucideIcons.sparkles,
                            size: 15,
                            color: RetirementPlannerTheme.brightGreen,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Flexible(
                        child: Text(
                          'Projected Retirement Corpus',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFD1FAE5),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Age ${result.inputs.retirementAge} · ${result.yearsUntilRetirement} yrs (${result.totalInvestmentMonths} mo)',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  RetirementCalculator.formatCorpusHeadline(
                    result.projectedCorpus,
                  ),
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.5,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Estimated wealth at retirement (${RetirementCalculator.formatInr(result.projectedCorpus)})',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: Color(0xFFA7F3D0),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'Real Return: ${result.realAnnualReturnPercent.toStringAsFixed(2)}% p.a.',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Cards 2 - 5
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCols = constraints.maxWidth >= 520;
            final card2 = _SummaryCardTile(
              title: "Value in Today's Money",
              headline: RetirementCalculator.formatCorpusHeadline(
                result.inflationAdjustedCorpus,
              ),
              exactValue: RetirementCalculator.formatInr(
                result.inflationAdjustedCorpus,
              ),
              caption: 'Estimated purchasing power in today\'s rupees',
              icon: LucideIcons.wallet,
              accent: RetirementPlannerTheme.violet,
            );
            final card3 = _SummaryCardTile(
              title: 'Total Amount Invested',
              headline: RetirementCalculator.formatCorpusHeadline(
                result.totalAmountInvested,
              ),
              exactValue: RetirementCalculator.formatInr(
                result.totalAmountInvested,
              ),
              caption: 'Your total principal contribution',
              icon: LucideIcons.piggyBank,
              accent: RetirementPlannerTheme.infoBlue,
            );
            final card4 = _SummaryCardTile(
              title: 'Estimated Investment Growth',
              headline: RetirementCalculator.formatCorpusHeadline(
                result.estimatedInvestmentGrowth,
              ),
              exactValue: RetirementCalculator.formatInr(
                result.estimatedInvestmentGrowth,
              ),
              caption: 'Estimated growth from investment returns',
              icon: LucideIcons.trendingUp,
              accent: RetirementPlannerTheme.emerald,
            );
            final card5 = _SummaryCardTile(
              title: 'Estimated Monthly Retirement Income',
              headline: '$nominalIncome/mo',
              exactValue:
                  'Equivalent purchasing power in today\'s money: $todayIncome/mo',
              caption:
                  'Illustrative income at retirement (${result.inputs.annualWithdrawalRatePercent.toStringAsFixed(1)}% annual withdrawal rate)',
              icon: LucideIcons.coins,
              accent: RetirementPlannerTheme.warningAmber,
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

class _SummaryCardTile extends StatelessWidget {
  final String title;
  final String headline;
  final String exactValue;
  final String caption;
  final IconData icon;
  final Color accent;

  const _SummaryCardTile({
    required this.title,
    required this.headline,
    required this.exactValue,
    required this.caption,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: RetirementPlannerTheme.cardDecoration(),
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
                    color: RetirementPlannerTheme.textSecondary,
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
              headline,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: RetirementPlannerTheme.textPrimary,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            exactValue,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: accent,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            caption,
            style: const TextStyle(
              fontSize: 11.5,
              color: RetirementPlannerTheme.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
