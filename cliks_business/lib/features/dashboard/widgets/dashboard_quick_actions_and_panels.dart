import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../theme/dashboard_theme.dart';

/// Premium Quick Action Center with diverse semantic tiles, prominent
/// Add Income & Add Expense gradient buttons, and Manage Shortcuts control.
class DashboardQuickActionCenter extends StatelessWidget {
  final String searchQuery;
  final VoidCallback onAddIncome;
  final VoidCallback onAddExpense;
  final VoidCallback onTapStock;
  final VoidCallback onTapPeople;
  final VoidCallback onTapExpenses;
  final VoidCallback onTapBudgets;
  final VoidCallback onTapSplitCollect;
  final VoidCallback onTapSegregation;
  final VoidCallback onManageShortcuts;

  const DashboardQuickActionCenter({
    super.key,
    required this.searchQuery,
    required this.onAddIncome,
    required this.onAddExpense,
    required this.onTapStock,
    required this.onTapPeople,
    required this.onTapExpenses,
    required this.onTapBudgets,
    required this.onTapSplitCollect,
    required this.onTapSegregation,
    required this.onManageShortcuts,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final query = searchQuery.trim().toLowerCase();

    final shortcuts = <_ShortcutTileSpec>[
      _ShortcutTileSpec(
        label: 'Stock Management',
        subtitle: 'Inventory & alerts',
        icon: LucideIcons.layoutGrid,
        iconBgGradient: const [Color(0xFFD1FAE5), DashboardTheme.mint],
        iconColor: DashboardTheme.primaryEmerald,
        accentBorder: DashboardTheme.softEmeraldBorder,
        onTap: onTapStock,
      ),
      _ShortcutTileSpec(
        label: 'People Hub',
        subtitle: 'Parties & balances',
        icon: LucideIcons.users,
        iconBgGradient: const [Color(0xFFDBEAFE), Color(0xFFEFF6FF)],
        iconColor: DashboardTheme.blue,
        accentBorder: const Color(0xFFBFDBFE),
        onTap: onTapPeople,
      ),
      _ShortcutTileSpec(
        label: 'Expenses',
        subtitle: 'Bills & claims',
        icon: LucideIcons.fileText,
        iconBgGradient: const [Color(0xFFFEE2E2), Color(0xFFFEF2F2)],
        iconColor: DashboardTheme.coral,
        accentBorder: const Color(0xFFFECACA),
        onTap: onTapExpenses,
      ),
      _ShortcutTileSpec(
        label: 'Budgets & Planning',
        subtitle: 'Limits & ledger',
        icon: LucideIcons.pieChart,
        iconBgGradient: const [Color(0xFFFEF3C7), Color(0xFFFFFBEB)],
        iconColor: DashboardTheme.amber,
        accentBorder: const Color(0xFFFDE68A),
        onTap: onTapBudgets,
      ),
      _ShortcutTileSpec(
        label: 'Split & Collect',
        subtitle: 'Shared costs',
        icon: LucideIcons.wallet,
        iconBgGradient: const [Color(0xFFCCFBF1), Color(0xFFF0FDFA)],
        iconColor: DashboardTheme.teal,
        accentBorder: const Color(0xFF99F6E4),
        onTap: onTapSplitCollect,
      ),
      _ShortcutTileSpec(
        label: 'Segregation',
        subtitle: 'Purpose wallets',
        icon: LucideIcons.layers,
        iconBgGradient: const [Color(0xFFEDE9FE), Color(0xFFF5F3FF)],
        iconColor: DashboardTheme.violet,
        accentBorder: const Color(0xFFDDD6FE),
        onTap: onTapSegregation,
      ),
    ];

    final filteredShortcuts = query.isEmpty
        ? shortcuts
        : shortcuts
            .where((s) =>
                s.label.toLowerCase().contains(query) ||
                s.subtitle.toLowerCase().contains(query))
            .toList();

    return Container(
      padding: EdgeInsets.all(DashboardTheme.isMobile(screenWidth) ? 16 : 22),
      decoration: DashboardTheme.slateCardDecoration(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 760;
              final heading = Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 6,
                children: [
                  Text(
                    'Quick Action Center',
                    style: DashboardTheme.sectionTitle(screenWidth),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: DashboardTheme.elevatedSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: DashboardTheme.border),
                    ),
                    child: const Text(
                      'Workflows',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: DashboardTheme.deepNavy,
                      ),
                    ),
                  ),
                ],
              );

              final quickEntries = Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  _PrimaryEntryButton(
                    label: 'Add Income',
                    icon: LucideIcons.plus,
                    gradientColors: const [
                      DashboardTheme.brightGreen,
                      DashboardTheme.primaryEmerald,
                    ],
                    onTap: onAddIncome,
                  ),
                  _PrimaryEntryButton(
                    label: 'Add Expense',
                    icon: LucideIcons.minus,
                    gradientColors: const [
                      DashboardTheme.coral,
                      DashboardTheme.danger,
                    ],
                    onTap: onAddExpense,
                  ),
                ],
              );

              if (narrow) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    heading,
                    const SizedBox(height: 12),
                    quickEntries,
                  ],
                );
              }
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: heading),
                  const SizedBox(width: 12),
                  quickEntries,
                ],
              );
            },
          ),
          const SizedBox(height: 16),

          if (filteredShortcuts.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'No quick shortcuts match "$searchQuery".',
                style: DashboardTheme.subtitle,
              ),
            )
          else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: filteredShortcuts
                  .map((item) => _InteractiveShortcutTile(spec: item))
                  .toList(),
            ),

          const SizedBox(height: 16),
          _ManageShortcutsButton(onTap: onManageShortcuts),
        ],
      ),
    );
  }
}

class _ShortcutTileSpec {
  final String label;
  final String subtitle;
  final IconData icon;
  final List<Color> iconBgGradient;
  final Color iconColor;
  final Color accentBorder;
  final VoidCallback onTap;

  const _ShortcutTileSpec({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.iconBgGradient,
    required this.iconColor,
    required this.accentBorder,
    required this.onTap,
  });
}

class _PrimaryEntryButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  const _PrimaryEntryButton({
    required this.label,
    required this.icon,
    required this.gradientColors,
    required this.onTap,
  });

  @override
  State<_PrimaryEntryButton> createState() => _PrimaryEntryButtonState();
}

class _PrimaryEntryButtonState extends State<_PrimaryEntryButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 110),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: widget.gradientColors,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: widget.gradientColors.last
                      .withValues(alpha: _hovered ? 0.34 : 0.2),
                  blurRadius: _hovered ? 14 : 8,
                  offset: Offset(0, _hovered ? 5 : 3),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9.5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(widget.icon, size: 15, color: Colors.white),
                      const SizedBox(width: 6),
                      Text(
                        widget.label,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InteractiveShortcutTile extends StatefulWidget {
  final _ShortcutTileSpec spec;

  const _InteractiveShortcutTile({required this.spec});

  @override
  State<_InteractiveShortcutTile> createState() =>
      _InteractiveShortcutTileState();
}

class _InteractiveShortcutTileState extends State<_InteractiveShortcutTile> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 110),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            decoration: BoxDecoration(
              color: _hovered
                  ? Color.alphaBlend(
                      widget.spec.iconBgGradient.last.withValues(alpha: 0.6),
                      Colors.white,
                    )
                  : DashboardTheme.elevatedSurface,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: _hovered
                    ? widget.spec.accentBorder
                    : DashboardTheme.border,
              ),
              boxShadow: [
                BoxShadow(
                  color: _hovered
                      ? widget.spec.iconColor.withValues(alpha: 0.12)
                      : DashboardTheme.deepNavy.withValues(alpha: 0.025),
                  blurRadius: _hovered ? 12 : 6,
                  offset: Offset(0, _hovered ? 4 : 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: widget.spec.onTap,
                borderRadius: BorderRadius.circular(15),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: widget.spec.iconBgGradient,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: widget.spec.iconColor.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            widget.spec.icon,
                            color: widget.spec.iconColor,
                            size: 17,
                          ),
                        ),
                      ),
                      const SizedBox(width: 11),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              widget.spec.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: DashboardTheme.textPrimary,
                              ),
                            ),
                            Text(
                              widget.spec.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: DashboardTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ManageShortcutsButton extends StatefulWidget {
  final VoidCallback onTap;

  const _ManageShortcutsButton({required this.onTap});

  @override
  State<_ManageShortcutsButton> createState() => _ManageShortcutsButtonState();
}

class _ManageShortcutsButtonState extends State<_ManageShortcutsButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: CustomPaint(
        painter: _DashedRRectPainter(
          color: _hovered
              ? DashboardTheme.primaryEmerald
              : const Color(0xFFCBD5E1),
          strokeWidth: 1.2,
          dash: 4.0,
          gap: 3.5,
          radius: 20.0,
        ),
        child: Material(
          color: _hovered ? DashboardTheme.mint : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.plus,
                    size: 14,
                    color: _hovered
                        ? DashboardTheme.primaryEmerald
                        : DashboardTheme.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Manage Shortcuts',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: _hovered
                            ? DashboardTheme.primaryEmerald
                            : DashboardTheme.textSecondary,
                      ),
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

// -----------------------------------------------------------------------------
// Modules & Management Suite Panel
// -----------------------------------------------------------------------------

class DashboardModulesSuitePanel extends StatelessWidget {
  final bool isMobile;
  final String searchQuery;
  final VoidCallback onTapStock;
  final VoidCallback onTapPeople;
  final VoidCallback onTapFinance;

  const DashboardModulesSuitePanel({
    super.key,
    required this.isMobile,
    required this.searchQuery,
    required this.onTapStock,
    required this.onTapPeople,
    required this.onTapFinance,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final query = searchQuery.trim().toLowerCase();

    final modules = [
      _ModuleItemSpec(
        icon: LucideIcons.box,
        accentColor: DashboardTheme.primaryEmerald,
        iconBg: DashboardTheme.mint,
        title: 'Inventory & Stocks',
        subtitle:
            'Real-time overview of products, stock alerts, and individual restock thresholds.',
        onTap: onTapStock,
      ),
      _ModuleItemSpec(
        icon: LucideIcons.users,
        accentColor: DashboardTheme.blue,
        iconBg: const Color(0xFFEFF6FF),
        title: 'People Hub',
        subtitle:
            'Operational base for handling contacts, payables, receivables, and transactions.',
        onTap: onTapPeople,
      ),
      _ModuleItemSpec(
        icon: LucideIcons.trendingUp,
        accentColor: DashboardTheme.teal,
        iconBg: const Color(0xFFF0FDFA),
        title: 'Finance',
        subtitle:
            'Track personal income, fixed costs, and daily expenses with automatic balance calculation.',
        onTap: onTapFinance,
      ),
    ];

    final filtered = query.isEmpty
        ? modules
        : modules
            .where((m) =>
                m.title.toLowerCase().contains(query) ||
                m.subtitle.toLowerCase().contains(query))
            .toList();

    return Container(
      padding: EdgeInsets.all(isMobile ? 18 : 24),
      decoration: DashboardTheme.slateCardDecoration(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Modules & Management Suite',
                  style: DashboardTheme.sectionTitle(screenWidth),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
                decoration: BoxDecoration(
                  color: DashboardTheme.deepNavy,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Operations',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (filtered.isEmpty)
            Text(
              'No modules match "$searchQuery".',
              style: DashboardTheme.subtitle,
            )
          else
            ...filtered.asMap().entries.map((entry) {
              final m = entry.value;
              final isLast = entry.key == filtered.length - 1;
              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                child: _ModernModuleRow(spec: m),
              );
            }),
        ],
      ),
    );
  }
}

class _ModuleItemSpec {
  final IconData icon;
  final Color accentColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ModuleItemSpec({
    required this.icon,
    required this.accentColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}

class _ModernModuleRow extends StatefulWidget {
  final _ModuleItemSpec spec;

  const _ModernModuleRow({required this.spec});

  @override
  State<_ModernModuleRow> createState() => _ModernModuleRowState();
}

class _ModernModuleRowState extends State<_ModernModuleRow> {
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
              ? Color.alphaBlend(
                  widget.spec.iconBg.withValues(alpha: 0.55),
                  Colors.white,
                )
              : DashboardTheme.elevatedSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _hovered
                ? widget.spec.accentColor.withValues(alpha: 0.4)
                : DashboardTheme.border,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.spec.onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: widget.spec.iconBg,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: widget.spec.accentColor.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        widget.spec.icon,
                        color: widget.spec.accentColor,
                        size: 21,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.spec.title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: DashboardTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.spec.subtitle,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: DashboardTheme.textSecondary,
                            height: 1.38,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: _hovered
                          ? DashboardTheme.deepNavy
                          : widget.spec.iconBg,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Icon(
                        LucideIcons.arrowRight,
                        color:
                            _hovered ? Colors.white : widget.spec.accentColor,
                        size: 16,
                      ),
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

// -----------------------------------------------------------------------------
// Fund Segregation Panel
// -----------------------------------------------------------------------------

class DashboardFundSegregationPanel extends StatelessWidget {
  final bool isMobile;
  final VoidCallback onManage;

  const DashboardFundSegregationPanel({
    super.key,
    required this.isMobile,
    required this.onManage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 18 : 22),
      decoration: DashboardTheme.slateCardDecoration(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Fund Segregation',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: DashboardTheme.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onManage,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                    color: DashboardTheme.mint,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: DashboardTheme.softEmeraldBorder,
                    ),
                  ),
                  child: const Text(
                    'Manage',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: DashboardTheme.primaryEmerald,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _SegregationMetricBox(
            icon: LucideIcons.wallet,
            iconBgColor: const Color(0xFFEDE9FE),
            iconColor: DashboardTheme.violet,
            label: 'ACTIVE WALLETS',
            value: '0 Established',
          ),
          const SizedBox(height: 10),
          _SegregationMetricBox(
            icon: LucideIcons.plus,
            iconBgColor: DashboardTheme.mint,
            iconColor: DashboardTheme.primaryEmerald,
            label: 'TARGET SAVED',
            value: '₹0',
          ),
        ],
      ),
    );
  }
}

class _SegregationMetricBox extends StatelessWidget {
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;
  final String label;
  final String value;

  const _SegregationMetricBox({
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: DashboardTheme.elevatedSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DashboardTheme.border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Icon(icon, color: iconColor, size: 18),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: DashboardTheme.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2.5),
                Text(
                  value,
                  style: DashboardTheme.numericMedium.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: DashboardTheme.deepNavy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Personalized Bills & Splits Spotlight Card
// -----------------------------------------------------------------------------

class DashboardPersonalizedBillsBanner extends StatelessWidget {
  final bool isMobile;
  final VoidCallback onViewJointExpenses;

  const DashboardPersonalizedBillsBanner({
    super.key,
    required this.isMobile,
    required this.onViewJointExpenses,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: DashboardTheme.forestPromoDecoration(radius: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            Positioned(
              right: -35,
              top: -35,
              child: Container(
                width: 150,
                height: 150,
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
            Padding(
              padding: EdgeInsets.all(isMobile ? 18 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3.5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: const Text(
                      'Group Settlements',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFA7F3D0),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Personalized Bills & Splits',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Manage complex bill cost splits among groups, monitor personal accounting logs, and reconcile joint statements.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: Colors.white.withValues(alpha: 0.84),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onViewJointExpenses,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: DashboardTheme.deepNavy,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          vertical: 14,
                          horizontal: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              'View Joint Expenses',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(LucideIcons.arrowRight, size: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;
  final double radius;

  const _DashedRRectPainter({
    required this.color,
    this.strokeWidth = 1.2,
    this.dash = 4.0,
    this.gap = 3.5,
    this.radius = 20.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth / 2,
        strokeWidth / 2,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(radius),
    );

    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final length =
            (distance + dash > metric.length) ? metric.length - distance : dash;
        final extractPath = metric.extractPath(distance, distance + length);
        canvas.drawPath(extractPath, paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dash != dash ||
        oldDelegate.gap != gap ||
        oldDelegate.radius != radius;
  }
}
