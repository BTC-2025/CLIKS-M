import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../analytics/dashboard_analytics_aggregator.dart';
import '../theme/dashboard_theme.dart';

/// Executive Financial Hero + Compact Supporting Operational Metrics.
///
/// Transforms the old 6 equal white cards into a clear fintech hierarchy:
/// - Section A: Deep Midnight-Navy & Forest-Emerald Financial Overview Hero
///   spotlighting Net Balance alongside inset glass cards for Total Income,
///   Total Expenses, and Active Investments.
/// - Section B: Proportional horizontal operational cards for Active People
///   and Active Segregations.
class DashboardKpiSection extends StatelessWidget {
  final double screenWidth;
  final DashboardAnalyticsSnapshot snapshot;
  final VoidCallback onTapIncome;
  final VoidCallback onTapExpenses;
  final VoidCallback onTapNetBalance;
  final VoidCallback onTapInvestments;
  final VoidCallback onTapPeople;
  final VoidCallback onTapSegregations;

  const DashboardKpiSection({
    super.key,
    required this.screenWidth,
    required this.snapshot,
    required this.onTapIncome,
    required this.onTapExpenses,
    required this.onTapNetBalance,
    required this.onTapInvestments,
    required this.onTapPeople,
    required this.onTapSegregations,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = DashboardTheme.isMobile(screenWidth);
    final isDesktop = DashboardTheme.isDesktop(screenWidth);
    final isCompact = screenWidth < 480;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ─────────────────────────────────────────────────────────────────
        // SECTION A: EXECUTIVE FINANCIAL HERO (Midnight Navy + Emerald)
        // ─────────────────────────────────────────────────────────────────
        _ExecutiveNavyHero(
          screenWidth: screenWidth,
          isMobile: isMobile,
          isDesktop: isDesktop,
          isCompact: isCompact,
          snapshot: snapshot,
          onTapNetBalance: onTapNetBalance,
          onTapIncome: onTapIncome,
          onTapExpenses: onTapExpenses,
          onTapInvestments: onTapInvestments,
        ),
        const SizedBox(height: 14),

        // ─────────────────────────────────────────────────────────────────
        // SECTION B: SUPPORTING OPERATIONAL METRICS (Compact Horizontal Strip)
        // ─────────────────────────────────────────────────────────────────
        if (isCompact) ...[
          _SupportingOperationalTile(
            icon: LucideIcons.users,
            accentColor: DashboardTheme.amber,
            softBg: const Color(0xFFFFFBEB),
            title: 'Active People',
            value: '1 Contacts',
            badgeLabel: 'Directory',
            subtitle: 'Payables, receivables & party hub',
            onTap: onTapPeople,
          ),
          const SizedBox(height: 10),
          _SupportingOperationalTile(
            icon: LucideIcons.layers,
            accentColor: DashboardTheme.violet,
            softBg: const Color(0xFFF5F3FF),
            title: 'Active Segregations',
            value: '0 Records',
            badgeLabel: 'Wallets',
            subtitle: 'Purpose wallets & goal reserves',
            onTap: onTapSegregations,
          ),
        ] else
          Row(
            children: [
              Expanded(
                child: _SupportingOperationalTile(
                  icon: LucideIcons.users,
                  accentColor: DashboardTheme.amber,
                  softBg: const Color(0xFFFFFBEB),
                  title: 'Active People',
                  value: '1 Contacts',
                  badgeLabel: 'Directory',
                  subtitle: 'Payables, receivables & party hub',
                  onTap: onTapPeople,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _SupportingOperationalTile(
                  icon: LucideIcons.layers,
                  accentColor: DashboardTheme.violet,
                  softBg: const Color(0xFFF5F3FF),
                  title: 'Active Segregations',
                  value: '0 Records',
                  badgeLabel: 'Wallets',
                  subtitle: 'Purpose wallets & goal reserves',
                  onTap: onTapSegregations,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _ExecutiveNavyHero extends StatelessWidget {
  final double screenWidth;
  final bool isMobile;
  final bool isDesktop;
  final bool isCompact;
  final DashboardAnalyticsSnapshot snapshot;
  final VoidCallback onTapNetBalance;
  final VoidCallback onTapIncome;
  final VoidCallback onTapExpenses;
  final VoidCallback onTapInvestments;

  const _ExecutiveNavyHero({
    required this.screenWidth,
    required this.isMobile,
    required this.isDesktop,
    required this.isCompact,
    required this.snapshot,
    required this.onTapNetBalance,
    required this.onTapIncome,
    required this.onTapExpenses,
    required this.onTapInvestments,
  });

  @override
  Widget build(BuildContext context) {
    final netIsNegative = snapshot.netBalance < -0.005;

    final netSpotlight = InkWell(
      onTap: onTapNetBalance,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 6,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: DashboardTheme.brightGreen.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: DashboardTheme.brightGreen.withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      LucideIcons.wallet,
                      color: DashboardTheme.brightGreen,
                      size: 17,
                    ),
                  ),
                ),
                const Text(
                  'Net Balance',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFD1FAE5),
                    letterSpacing: 0.2,
                  ),
                ),
                _HeroStatusChip(label: 'Live', isLive: true),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  child: Text(
                    snapshot.periodRangeLabel,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFCBD5E1),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: isCompact ? 14 : 18),
            SizedBox(
              width: double.infinity,
              child: FittedBox(
                alignment: Alignment.centerLeft,
                fit: BoxFit.scaleDown,
                child: Text(
                  formatInrCurrency(snapshot.netBalance),
                  style: DashboardTheme.heroFinancialFigure(screenWidth).copyWith(
                    color: netIsNegative
                        ? const Color(0xFFFCA5A5)
                        : Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Confirmed inflow minus recorded ledger outflow across active entries.',
              style: TextStyle(
                fontSize: 12.5,
                color: Colors.white.withValues(alpha: 0.72),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                color: DashboardTheme.brightGreen.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: DashboardTheme.brightGreen.withValues(alpha: 0.35),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Inspect Ledger',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFA7F3D0),
                    ),
                  ),
                  SizedBox(width: 5),
                  Icon(
                    LucideIcons.arrowUpRight,
                    size: 13,
                    color: Color(0xFFA7F3D0),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    final incomeTile = _HeroSubMetricTile(
      icon: LucideIcons.trendingUp,
      accentColor: DashboardTheme.brightGreen,
      title: 'Total Income',
      value: formatInrCurrency(snapshot.totalIncome),
      statusLabel: 'Live',
      isLive: true,
      subtitle: snapshot.hasIncomeTransactions
          ? 'Confirmed revenue entries'
          : 'No income entries yet',
      isCompact: isCompact,
      onTap: onTapIncome,
    );

    final expenseTile = _HeroSubMetricTile(
      icon: LucideIcons.arrowDownRight,
      accentColor: DashboardTheme.coral,
      title: 'Total Expenses',
      value: formatInrCurrency(snapshot.totalExpenses),
      statusLabel: 'Live',
      isLive: true,
      subtitle: snapshot.hasExpenseTransactions
          ? 'Recorded ledger outflow'
          : 'No expense entries yet',
      isCompact: isCompact,
      onTap: onTapExpenses,
    );

    final investmentTile = _HeroSubMetricTile(
      icon: LucideIcons.piggyBank,
      accentColor: const Color(0xFF60A5FA),
      title: 'Active Investments',
      value: '₹0',
      statusLabel: 'No feed',
      isLive: false,
      subtitle: 'Connect holdings in Finance',
      isCompact: isCompact,
      onTap: onTapInvestments,
    );

    return Container(
      decoration: DashboardTheme.navyHeroDecoration(radius: 24),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // Soft radial emerald ambient highlight
            Positioned(
              right: -70,
              top: -70,
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      DashboardTheme.brightGreen.withValues(alpha: 0.22),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: -50,
              bottom: -60,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      DashboardTheme.teal.withValues(alpha: 0.14),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(isCompact ? 16 : 24),
              child: isDesktop
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 5, child: netSpotlight),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 7,
                          child: IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: incomeTile),
                                const SizedBox(width: 12),
                                Expanded(child: expenseTile),
                                const SizedBox(width: 12),
                                Expanded(child: investmentTile),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        netSpotlight,
                        const SizedBox(height: 18),
                        if (isCompact) ...[
                          incomeTile,
                          const SizedBox(height: 10),
                          expenseTile,
                          const SizedBox(height: 10),
                          investmentTile,
                        ] else ...[
                          Row(
                            children: [
                              Expanded(child: incomeTile),
                              const SizedBox(width: 12),
                              Expanded(child: expenseTile),
                            ],
                          ),
                          const SizedBox(height: 12),
                          investmentTile,
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroSubMetricTile extends StatefulWidget {
  final IconData icon;
  final Color accentColor;
  final String title;
  final String value;
  final String statusLabel;
  final bool isLive;
  final String subtitle;
  final bool isCompact;
  final VoidCallback onTap;

  const _HeroSubMetricTile({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.value,
    required this.statusLabel,
    required this.isLive,
    required this.subtitle,
    required this.isCompact,
    required this.onTap,
  });

  @override
  State<_HeroSubMetricTile> createState() => _HeroSubMetricTileState();
}

class _HeroSubMetricTileState extends State<_HeroSubMetricTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: BoxDecoration(
          color: _hovered
              ? Colors.white.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _hovered
                ? widget.accentColor.withValues(alpha: 0.55)
                : Colors.white.withValues(alpha: 0.14),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: EdgeInsets.all(widget.isCompact ? 14 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: widget.accentColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Center(
                          child: Icon(
                            widget.icon,
                            color: widget.accentColor,
                            size: 16,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: _HeroStatusChip(
                          label: widget.statusLabel,
                          isLive: widget.isLive,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: widget.isCompact ? 10 : 16),
                  Text(
                    widget.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: double.infinity,
                    child: FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.value,
                        style: DashboardTheme.heroSubFigure(widget.isCompact),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.56),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroStatusChip extends StatelessWidget {
  final String label;
  final bool isLive;

  const _HeroStatusChip({required this.label, required this.isLive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7.5, vertical: 3),
      decoration: BoxDecoration(
        color: isLive
            ? DashboardTheme.brightGreen.withValues(alpha: 0.18)
            : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isLive
              ? DashboardTheme.brightGreen.withValues(alpha: 0.4)
              : Colors.white.withValues(alpha: 0.16),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5.5,
            height: 5.5,
            decoration: BoxDecoration(
              color: isLive
                  ? DashboardTheme.brightGreen
                  : const Color(0xFF94A3B8),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4.5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: isLive
                    ? const Color(0xFFA7F3D0)
                    : const Color(0xFFCBD5E1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportingOperationalTile extends StatefulWidget {
  final IconData icon;
  final Color accentColor;
  final Color softBg;
  final String title;
  final String value;
  final String badgeLabel;
  final String subtitle;
  final VoidCallback onTap;

  const _SupportingOperationalTile({
    required this.icon,
    required this.accentColor,
    required this.softBg,
    required this.title,
    required this.value,
    required this.badgeLabel,
    required this.subtitle,
    required this.onTap,
  });

  @override
  State<_SupportingOperationalTile> createState() =>
      _SupportingOperationalTileState();
}

class _SupportingOperationalTileState
    extends State<_SupportingOperationalTile> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        decoration: DashboardTheme.slateCardDecoration(
          isHovered: _hovered,
          radius: 16,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: widget.softBg,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: widget.accentColor.withValues(alpha: 0.22),
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        widget.icon,
                        color: widget.accentColor,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: DashboardTheme.textSecondary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: DashboardTheme.elevatedSurface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: DashboardTheme.border),
                              ),
                              child: Text(
                                widget.badgeLabel,
                                style: const TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: DashboardTheme.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: DashboardTheme.metadata,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        widget.value,
                        style: DashboardTheme.numericMedium.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: DashboardTheme.deepNavy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Icon(
                        LucideIcons.chevronRight,
                        size: 14,
                        color: _hovered
                            ? DashboardTheme.primaryEmerald
                            : DashboardTheme.textMuted,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
