import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/investment_projection_generator.dart';
import '../../models/sip_calculation_result.dart';
import '../../models/sip_calculator_inputs.dart';
import 'sip_calculator_theme.dart';

class InvestmentSummaryCards extends StatelessWidget {
  final SipCalculationResult result;

  const InvestmentSummaryCards({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final isSip = result.inputs.mode == SipCalculatorMode.sip;
    final hasStepUp = isSip && result.inputs.annualStepUpPercent > 0.01;

    return Column(
      children: [
        // Card 1 — Estimated Maturity Amount (Prominent)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                SipCalculatorTheme.deepNavy,
                SipCalculatorTheme.forestGreen,
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: SipCalculatorTheme.forestGreen.withValues(alpha: 0.2),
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
                        LucideIcons.sparkles,
                        size: 15,
                        color: SipCalculatorTheme.brightGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text(
                      'Estimated Maturity Amount',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFD1FAE5),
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
                  InvestmentProjectionGenerator.formatHeadline(
                    result.maturityAmount,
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
              Text(
                'Your projected investment value (${InvestmentProjectionGenerator.formatInr(result.maturityAmount)})',
                style: const TextStyle(
                  fontSize: 12.5,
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
            final card2 = _SummaryTile(
              title: 'Total Amount Invested',
              headline: InvestmentProjectionGenerator.formatHeadline(
                result.totalInvestedAmount,
              ),
              subValue: InvestmentProjectionGenerator.formatInr(
                result.totalInvestedAmount,
              ),
              caption: isSip && result.inputs.initialInvestment > 0
                  ? 'Your total investment (incl. ${InvestmentProjectionGenerator.formatInr(result.inputs.initialInvestment)} initial)'
                  : 'Your total investment',
              icon: LucideIcons.piggyBank,
              accent: SipCalculatorTheme.infoBlue,
            );
            final card3 = _SummaryTile(
              title: 'Estimated Returns',
              headline: InvestmentProjectionGenerator.formatHeadline(
                result.estimatedReturns,
              ),
              subValue: InvestmentProjectionGenerator.formatInr(
                result.estimatedReturns,
              ),
              caption: 'Estimated wealth generated through compounding',
              icon: LucideIcons.trendingUp,
              accent: SipCalculatorTheme.emerald,
            );
            final card4 = _SummaryTile(
              title: isSip ? 'Monthly Investment' : 'Initial Investment',
              headline: isSip
                  ? '${InvestmentProjectionGenerator.formatInr(result.startingMonthlySip)}/mo'
                  : InvestmentProjectionGenerator.formatInr(
                      result.inputs.initialInvestment,
                    ),
              subValue: hasStepUp
                  ? 'Final year SIP: ${InvestmentProjectionGenerator.formatInr(result.finalYearMonthlySip)}/mo (+${result.inputs.annualStepUpPercent.toStringAsFixed(1)}%/yr)'
                  : (isSip
                        ? (result.inputs.contributionTiming ==
                                  ContributionTiming.beginningOfMonth
                              ? 'Timing: Beginning of Month'
                              : 'Timing: End of Month')
                        : 'One-time lump-sum principal'),
              caption: isSip
                  ? 'Assumed ${result.inputs.expectedAnnualReturnPercent.toStringAsFixed(2)}% annual return'
                  : 'Assumed ${result.inputs.expectedAnnualReturnPercent.toStringAsFixed(2)}% annual return',
              icon: LucideIcons.coins,
              accent: SipCalculatorTheme.violet,
            );
            final card5 = _SummaryTile(
              title: 'Investment Period',
              headline: '${result.inputs.investmentYears} Years',
              subValue: '${result.totalMonths} Months',
              caption:
                  'Monthly compounding rate: ${(result.effectiveMonthlyReturn * 100).toStringAsFixed(3)}%/mo',
              icon: LucideIcons.calendarDays,
              accent: SipCalculatorTheme.warningAmber,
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

class _SummaryTile extends StatelessWidget {
  final String title;
  final String headline;
  final String subValue;
  final String caption;
  final IconData icon;
  final Color accent;

  const _SummaryTile({
    required this.title,
    required this.headline,
    required this.subValue,
    required this.caption,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: SipCalculatorTheme.cardDecoration(),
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
                    color: SipCalculatorTheme.textSecondary,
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
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: SipCalculatorTheme.textPrimary,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subValue,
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
              color: SipCalculatorTheme.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
