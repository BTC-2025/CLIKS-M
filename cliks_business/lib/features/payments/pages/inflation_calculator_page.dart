import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../logic/inflation_impact_calculator.dart';

/// Standalone Payments page for local, assumption-driven inflation projections.
///
/// Uses local Flutter state only — zero network calls, zero AI/ML, zero
/// persistence, and zero mutations to user balances or transactions.
class InflationCalculatorPage extends StatefulWidget {
  const InflationCalculatorPage({super.key});

  @override
  State<InflationCalculatorPage> createState() =>
      _InflationCalculatorPageState();
}

class _InflationCalculatorPageState extends State<InflationCalculatorPage> {
  // Design tokens (Section 5: Cliks Premium Fintech Identity)
  static const Color _forestGreen = Color(0xFF07543F);
  static const Color _emerald = Color(0xFF087F5B);
  static const Color _brightGreen = Color(0xFF10B981);
  static const Color _mintBg = Color(0xFFE7F8EF);
  static const Color _deepNavy = Color(0xFF101B2C);
  static const Color _mainCanvas = Color(0xFFF4F7F8);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _textPrimary = Color(0xFF172033);
  static const Color _textSecondary = Color(0xFF64748B);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _infoBlue = Color(0xFF3B82F6);
  static const Color _violet = Color(0xFF7C3AED);
  static const Color _warningAmber = Color(0xFFD97706);

  final GlobalKey _resultsAnchorKey = GlobalKey();

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _inflationRateController =
      TextEditingController();
  final TextEditingController _yearsController = TextEditingController();
  final TextEditingController _currentSavingsController =
      TextEditingController();
  final TextEditingController _expectedReturnController =
      TextEditingController();

  final List<TextEditingController> _scenarioRateControllers = [
    TextEditingController(),
    TextEditingController(),
    TextEditingController(),
  ];

  InflationCalculatorMode _mode = InflationCalculatorMode.futureCost;
  bool _hasCalculated = false;
  bool _showExplanation = false;
  int? _hoveredChartYearIndex;

  Map<String, String> _fieldErrors = const {};
  Map<int, String> _scenarioErrors = const {};
  InflationCalculationResult? _result;
  List<InflationScenarioResult>? _scenarioResults;

  @override
  void dispose() {
    _amountController.dispose();
    _inflationRateController.dispose();
    _yearsController.dispose();
    _currentSavingsController.dispose();
    _expectedReturnController.dispose();
    for (final c in _scenarioRateControllers) {
      c.dispose();
    }
    super.dispose();
  }

  double get _sliderInflationValue {
    final parsed = InflationImpactCalculator.parseNonNegativeNumber(
      _inflationRateController.text,
    );
    if (parsed == null) return 0.0;
    return parsed.clamp(0.0, 20.0);
  }

  void _onPrimaryInputChanged(String clearedKey) {
    setState(() {
      if (_fieldErrors.containsKey(clearedKey)) {
        _fieldErrors = Map<String, String>.from(_fieldErrors)
          ..remove(clearedKey);
      }
      _hoveredChartYearIndex = null;
      if (_hasCalculated) {
        final outcome = _validateCurrentInputs();
        if (outcome.isValid) {
          _result = InflationImpactCalculator.evaluate(outcome.validatedInput!);
          if (_scenarioResults != null) {
            _refreshScenariosIfActive();
          }
        } else {
          _fieldErrors = outcome.fieldErrors;
          _result = null;
          _scenarioResults = null;
        }
      }
    });
  }

  void _onScenarioInputChanged(int slot) {
    setState(() {
      if (_scenarioErrors.containsKey(slot)) {
        _scenarioErrors = Map<int, String>.from(_scenarioErrors)..remove(slot);
      }
      if (_scenarioResults != null) {
        _refreshScenariosIfActive();
      }
    });
  }

  void _refreshScenariosIfActive() {
    final outcome = _validateCurrentInputs();
    if (!outcome.isValid) {
      _scenarioResults = null;
      return;
    }
    final validInput = outcome.validatedInput!;
    final scenarioOutcome =
        InflationImpactCalculator.validateAndCompareScenarios(
          mode: _mode,
          currentAmount: validInput.currentAmount,
          years: validInput.years,
          rawRates: _scenarioRateControllers.map((c) => c.text).toList(),
        );
    if (scenarioOutcome.isValid) {
      _scenarioErrors = const {};
      _scenarioResults = scenarioOutcome.scenarios;
    } else {
      _scenarioErrors = scenarioOutcome.scenarioErrors;
      _scenarioResults = null;
    }
  }

  InflationValidationOutcome _validateCurrentInputs() {
    return InflationImpactCalculator.validateRawInputs(
      mode: _mode,
      amountRaw: _amountController.text,
      inflationRateRaw: _inflationRateController.text,
      yearsRaw: _yearsController.text,
      currentSavingsRaw: _currentSavingsController.text,
      expectedReturnRateRaw: _expectedReturnController.text,
    );
  }

  void _switchMode(InflationCalculatorMode nextMode) {
    if (_mode == nextMode) return;
    setState(() {
      _mode = nextMode;
      _hasCalculated = false;
      _result = null;
      _scenarioResults = null;
      _fieldErrors = const {};
      _scenarioErrors = const {};
      _hoveredChartYearIndex = null;
      if (nextMode != InflationCalculatorMode.requiredSavings) {
        _currentSavingsController.clear();
        _expectedReturnController.clear();
      }
    });
  }

  void _calculateImpact() {
    final outcome = _validateCurrentInputs();
    if (!outcome.isValid) {
      setState(() {
        _hasCalculated = false;
        _fieldErrors = outcome.fieldErrors;
        _result = null;
      });
      return;
    }

    final evaluated = InflationImpactCalculator.evaluate(
      outcome.validatedInput!,
    );
    setState(() {
      _hasCalculated = true;
      _fieldErrors = const {};
      _result = evaluated;
      _hoveredChartYearIndex = null;
      if (_scenarioResults != null) {
        _refreshScenariosIfActive();
      }
    });

    final ctx = _resultsAnchorKey.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    }
  }

  void _compareScenarios() {
    final primaryOutcome = _validateCurrentInputs();
    if (!primaryOutcome.isValid) {
      setState(() {
        _hasCalculated = false;
        _fieldErrors = primaryOutcome.fieldErrors;
        _result = null;
        _scenarioResults = null;
      });
      return;
    }

    final validInput = primaryOutcome.validatedInput!;
    final scenarioOutcome =
        InflationImpactCalculator.validateAndCompareScenarios(
          mode: _mode,
          currentAmount: validInput.currentAmount,
          years: validInput.years,
          rawRates: _scenarioRateControllers.map((c) => c.text).toList(),
        );

    setState(() {
      _hasCalculated = true;
      _fieldErrors = const {};
      _result ??= InflationImpactCalculator.evaluate(validInput);
      if (scenarioOutcome.isValid) {
        _scenarioErrors = const {};
        _scenarioResults = scenarioOutcome.scenarios;
      } else {
        _scenarioErrors = scenarioOutcome.scenarioErrors;
        _scenarioResults = null;
      }
    });
  }

  void _fillIllustrativeScenarios() {
    setState(() {
      _scenarioRateControllers[0].text = '3';
      _scenarioRateControllers[1].text = '6';
      _scenarioRateControllers[2].text = '9';
      _scenarioErrors = const {};
    });
    final primary = _validateCurrentInputs();
    if (primary.isValid) {
      _compareScenarios();
    }
  }

  void _resetCalculator() {
    setState(() {
      _amountController.clear();
      _inflationRateController.clear();
      _yearsController.clear();
      _currentSavingsController.clear();
      _expectedReturnController.clear();
      for (final c in _scenarioRateControllers) {
        c.clear();
      }
      _hasCalculated = false;
      _result = null;
      _scenarioResults = null;
      _fieldErrors = const {};
      _scenarioErrors = const {};
      _hoveredChartYearIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 720;
    final isDesktopSplit = screenWidth >= 1020;
    final pad = isMobile ? 16.0 : 28.0;

    return Scaffold(
      backgroundColor: _mainCanvas,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(pad, 22, pad, isMobile ? 110 : 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(isMobile),
            const SizedBox(height: 18),
            _buildModeSelector(isMobile),
            const SizedBox(height: 18),
            if (isDesktopSplit)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 45, child: _buildLeftInputsColumn(isMobile)),
                  const SizedBox(width: 20),
                  Expanded(flex: 55, child: _buildRightResultsColumn(isMobile)),
                ],
              )
            else ...[
              _buildLeftInputsColumn(isMobile),
              const SizedBox(height: 18),
              _buildRightResultsColumn(isMobile),
            ],
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Page Header & Badge
  // ---------------------------------------------------------------------------
  Widget _buildHeader(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 18 : 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_deepNavy, Color(0xFF143832)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _deepNavy.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  color: _brightGreen.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _brightGreen.withValues(alpha: 0.45),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.sparkles, size: 13, color: _brightGreen),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'FINANCIAL PLANNING TOOL',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: _brightGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4.5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
                child: const Text(
                  'LOCAL PROJECTION · HYPOTHETICAL ASSUMPTIONS ONLY',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: Color(0xFFCBD5E1),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Inflation Impact Calculator',
            style: TextStyle(
              fontSize: isMobile ? 22 : 27,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Understand how inflation changes the value of money over time and plan your future financial needs.',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFFE2E8F0),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Calculate future purchase costs, understand purchasing-power loss and estimate how much you may need to save.',
            style: TextStyle(
              fontSize: 12.5,
              color: Color(0xFF94A3B8),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. Three Distinct Calculator Mode Cards
  // ---------------------------------------------------------------------------
  Widget _buildModeSelector(bool isMobile) {
    final modes = [
      (
        mode: InflationCalculatorMode.futureCost,
        title: 'Future Cost Calculator',
        question: 'How much will something cost in the future?',
        icon: LucideIcons.trendingUp,
        accent: _emerald,
      ),
      (
        mode: InflationCalculatorMode.purchasingPower,
        title: 'Purchasing Power Calculator',
        question: 'How much will my money be worth in the future?',
        icon: LucideIcons.wallet,
        accent: _violet,
      ),
      (
        mode: InflationCalculatorMode.requiredSavings,
        title: 'Required Savings Calculator',
        question: 'How much should I save to meet a future purchase target?',
        icon: LucideIcons.target,
        accent: _infoBlue,
      ),
    ];

    if (isMobile) {
      return Column(
        children: modes.map((m) {
          final isSelected = _mode == m.mode;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildModeCard(
              title: m.title,
              question: m.question,
              icon: m.icon,
              accent: m.accent,
              selected: isSelected,
              onTap: () => _switchMode(m.mode),
            ),
          );
        }).toList(),
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < modes.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(
              child: _buildModeCard(
                title: modes[i].title,
                question: modes[i].question,
                icon: modes[i].icon,
                accent: modes[i].accent,
                selected: _mode == modes[i].mode,
                onTap: () => _switchMode(modes[i].mode),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildModeCard({
    required String title,
    required String question,
    required IconData icon,
    required Color accent,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? _mintBg.withValues(alpha: 0.72) : _cardBg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? accent : _border,
              width: selected ? 1.8 : 1.0,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.12),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: selected ? accent : accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Icon(
                    icon,
                    size: 17,
                    color: selected ? Colors.white : accent,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: selected ? _forestGreen : _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      question,
                      style: const TextStyle(
                        fontSize: 12,
                        color: _textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. Left Column: Calculator Form & Scenario Comparison Inputs
  // ---------------------------------------------------------------------------
  Widget _buildLeftInputsColumn(bool isMobile) {
    final sectionTitle = switch (_mode) {
      InflationCalculatorMode.futureCost => 'Future Cost Projection',
      InflationCalculatorMode.purchasingPower => 'Purchasing Power Impact',
      InflationCalculatorMode.requiredSavings =>
        'Future Purchase Savings Target',
    };

    final amountLabel = switch (_mode) {
      InflationCalculatorMode.futureCost =>
        'Current Price / Present Value (₹) *',
      InflationCalculatorMode.purchasingPower => 'Current Money Amount (₹) *',
      InflationCalculatorMode.requiredSavings => 'Current Purchase Goal (₹) *',
    };

    final amountHint = switch (_mode) {
      InflationCalculatorMode.futureCost =>
        'e.g. 100000 (Laptop or purchase cost today)',
      InflationCalculatorMode.purchasingPower =>
        'e.g. 100000 (Fixed money held today)',
      InflationCalculatorMode.requiredSavings =>
        'e.g. 100000 (Purchase target in today’s value)',
    };

    final yearsLabel = _mode == InflationCalculatorMode.requiredSavings
        ? 'Years Until Purchase *'
        : 'Number of Years *';

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(isMobile ? 16 : 22),
          decoration: _whiteCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: _mintBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Center(
                      child: Icon(
                        LucideIcons.slidersHorizontal,
                        size: 16,
                        color: _forestGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sectionTitle,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: _textPrimary,
                          ),
                        ),
                        const Text(
                          'Enter custom figures and user-selected inflation assumptions.',
                          style: TextStyle(fontSize: 12, color: _textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              _buildNumberField(
                fieldKey: 'amount',
                label: amountLabel,
                controller: _amountController,
                hint: amountHint,
                prefixText: '₹ ',
                allowDecimal: true,
                onChanged: () => _onPrimaryInputChanged('amount'),
              ),
              const SizedBox(height: 14),

              // Annual Inflation Rate input + Slider + Illustrative presets
              _buildNumberField(
                fieldKey: 'inflationRate',
                label: 'Annual Inflation Rate (%) *',
                controller: _inflationRateController,
                hint: 'e.g. 6.0 (user-entered assumption)',
                suffixText: '% p.a.',
                allowDecimal: true,
                onChanged: () => _onPrimaryInputChanged('inflationRate'),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Text(
                    '0%',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _textSecondary,
                    ),
                  ),
                  Expanded(
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: _emerald,
                        inactiveTrackColor: _border,
                        thumbColor: _forestGreen,
                        overlayColor: _brightGreen.withValues(alpha: 0.16),
                        trackHeight: 4,
                      ),
                      child: Slider(
                        value: _sliderInflationValue,
                        min: 0.0,
                        max: 20.0,
                        divisions: 200,
                        label: '${_sliderInflationValue.toStringAsFixed(1)}%',
                        onChanged: (val) {
                          _inflationRateController.text = val.toStringAsFixed(
                            1,
                          );
                          _onPrimaryInputChanged('inflationRate');
                        },
                      ),
                    ),
                  ),
                  const Text(
                    '20%',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _textSecondary,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Illustrative rates:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: _textSecondary,
                    ),
                  ),
                  for (final preset in const [
                    '3.5',
                    '5.5',
                    '6.0',
                    '7.5',
                    '9.0',
                  ])
                    _buildQuickChip(
                      label: '$preset%',
                      selected:
                          _inflationRateController.text.trim() == preset ||
                          double.tryParse(
                                _inflationRateController.text.trim(),
                              ) ==
                              double.parse(preset),
                      onTap: () {
                        _inflationRateController.text = preset;
                        _onPrimaryInputChanged('inflationRate');
                      },
                    ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Presets are illustrative examples only, not an official inflation index.',
                style: TextStyle(fontSize: 10.5, color: _textSecondary),
              ),
              const SizedBox(height: 14),

              // Number of Years + Horizon chips
              _buildNumberField(
                fieldKey: 'years',
                label: yearsLabel,
                controller: _yearsController,
                hint: 'e.g. 5',
                suffixText: 'Years',
                allowDecimal: false,
                onChanged: () => _onPrimaryInputChanged('years'),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [3, 5, 10, 15, 20].map((yr) {
                  return _buildQuickChip(
                    label: '${yr}Y',
                    selected: _yearsController.text.trim() == '$yr',
                    onTap: () {
                      _yearsController.text = '$yr';
                      _onPrimaryInputChanged('years');
                    },
                  );
                }).toList(),
              ),

              if (_mode == InflationCalculatorMode.requiredSavings) ...[
                const SizedBox(height: 16),
                const Divider(height: 1, color: _border),
                const SizedBox(height: 14),
                _buildNumberField(
                  fieldKey: 'currentSavings',
                  label: 'Current Savings Available (₹)',
                  controller: _currentSavingsController,
                  hint: '0 (Savings already set aside today)',
                  prefixText: '₹ ',
                  allowDecimal: true,
                  onChanged: () => _onPrimaryInputChanged('currentSavings'),
                ),
                const SizedBox(height: 12),
                _buildNumberField(
                  fieldKey: 'expectedReturnRate',
                  label: 'Expected Savings Return Rate (% p.a., Optional)',
                  controller: _expectedReturnController,
                  hint: 'e.g. 7.0 (optional assumption for comparison)',
                  suffixText: '% p.a.',
                  allowDecimal: true,
                  onChanged: () => _onPrimaryInputChanged('expectedReturnRate'),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Expected returns are user assumptions for projection comparison only and are not guaranteed.',
                  style: TextStyle(fontSize: 11, color: _textSecondary),
                ),
              ],

              const SizedBox(height: 20),
              LayoutBuilder(
                builder: (context, btnConstraints) {
                  final calcButton = DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_forestGreen, _emerald],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: _forestGreen.withValues(alpha: 0.22),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: _calculateImpact,
                      icon: const Icon(LucideIcons.calculator, size: 17),
                      label: const Text(
                        'Calculate Impact',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  );
                  final resetButton = OutlinedButton.icon(
                    onPressed: _resetCalculator,
                    icon: const Icon(LucideIcons.rotateCcw, size: 16),
                    label: const Text(
                      'Reset Calculator',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _textPrimary,
                      side: const BorderSide(color: _border),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  );

                  if (btnConstraints.maxWidth < 340) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        calcButton,
                        const SizedBox(height: 10),
                        resetButton,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(flex: 6, child: calcButton),
                      const SizedBox(width: 10),
                      Expanded(flex: 4, child: resetButton),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildScenarioComparisonInputsCard(isMobile),
      ],
    );
  }

  Widget _buildScenarioComparisonInputsCard(bool isMobile) {
    final labels = ['Scenario A (%)', 'Scenario B (%)', 'Scenario C (%)'];
    final hints = ['e.g. 3', 'e.g. 6', 'e.g. 9'];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: _whiteCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _infoBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Center(
                  child: Icon(
                    LucideIcons.gitCompareArrows,
                    size: 16,
                    color: _infoBlue,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Compare Inflation Scenarios',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _textPrimary,
                      ),
                    ),
                    Text(
                      'User-adjustable assumptions · Not official forecasts',
                      style: TextStyle(fontSize: 11.5, color: _textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (isMobile)
            Column(
              children: [
                for (int i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _buildScenarioRateField(i, labels[i], hints[i]),
                ],
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Expanded(
                    child: _buildScenarioRateField(i, labels[i], hints[i]),
                  ),
                ],
              ],
            ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: _fillIllustrativeScenarios,
                icon: const Icon(LucideIcons.sparkles, size: 14),
                label: const Text('Example: 3% / 6% / 9%'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _forestGreen,
                  side: const BorderSide(color: _border),
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _compareScenarios,
                icon: const Icon(LucideIcons.barChart3, size: 15),
                label: const Text('Compare Scenarios'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _deepNavy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScenarioRateField(int idx, String label, String hint) {
    final err = _scenarioErrors[idx];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: _textPrimary,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: _scenarioRateControllers[idx],
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          ],
          onChanged: (_) => _onScenarioInputChanged(idx),
          decoration: InputDecoration(
            hintText: hint,
            suffixText: '%',
            isDense: true,
            filled: true,
            fillColor: _mainCanvas,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: err != null ? Colors.red : _border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: err != null ? Colors.red : _border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: err != null ? Colors.red : _emerald,
                width: 1.5,
              ),
            ),
          ),
        ),
        if (err != null) ...[
          const SizedBox(height: 4),
          Text(err, style: const TextStyle(fontSize: 11, color: Colors.red)),
        ],
      ],
    );
  }

  Widget _buildNumberField({
    required String fieldKey,
    required String label,
    required TextEditingController controller,
    required String hint,
    required bool allowDecimal,
    required VoidCallback onChanged,
    String? prefixText,
    String? suffixText,
  }) {
    final err = _fieldErrors[fieldKey];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: _textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              allowDecimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
            ),
          ],
          onChanged: (_) => onChanged(),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12.5, color: _textSecondary),
            prefixText: prefixText,
            suffixText: suffixText,
            prefixStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              color: _forestGreen,
            ),
            suffixStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: _textSecondary,
            ),
            filled: true,
            fillColor: _mainCanvas,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: BorderSide(color: err != null ? Colors.red : _border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: BorderSide(color: err != null ? Colors.red : _border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(11),
              borderSide: BorderSide(
                color: err != null ? Colors.red : _emerald,
                width: 1.6,
              ),
            ),
          ),
        ),
        if (err != null) ...[
          const SizedBox(height: 4),
          Text(
            err,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Color(0xFFDC2626),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildQuickChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
        decoration: BoxDecoration(
          color: selected ? _forestGreen : _mainCanvas,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? _forestGreen : _border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : _textSecondary,
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. Right Column: Results, Charts, Scenario Comparison, Table & Explanation
  // ---------------------------------------------------------------------------
  Widget _buildRightResultsColumn(bool isMobile) {
    final res = _result;
    return Column(
      key: _resultsAnchorKey,
      children: [
        if (res == null)
          _buildEmptyStateCard(isMobile)
        else ...[
          _buildResultCardsGrid(res, isMobile),
          const SizedBox(height: 16),
          _buildModeContextualCharts(res, isMobile),
          if (_scenarioResults != null && _scenarioResults!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildScenarioComparisonResultsCard(
              res,
              _scenarioResults!,
              isMobile,
            ),
          ],
          const SizedBox(height: 16),
          _buildYearlyProjectionTableCard(res, isMobile),
        ],
        const SizedBox(height: 16),
        _buildFinancialExplanationCard(isMobile),
      ],
    );
  }

  Widget _buildEmptyStateCard(bool isMobile) {
    final exampleText = switch (_mode) {
      InflationCalculatorMode.futureCost =>
        'Example: ₹1,00,000 today over 5 years at an illustrative 6% annual inflation assumption.',
      InflationCalculatorMode.purchasingPower =>
        'Example: ₹1,00,000 fixed money after 5 years assuming 6% annual inflation.',
      InflationCalculatorMode.requiredSavings =>
        'Example: A ₹1,00,000 target today adjusted for 5 years at an assumed 6% inflation rate.',
    };

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 28),
      decoration: _whiteCardDecoration(),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: _mintBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Icon(LucideIcons.lineChart, size: 26, color: _forestGreen),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Enter your financial assumptions and tap Calculate Impact',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: _textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            exampleText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: _textSecondary,
              height: 1.45,
            ),
          ),
          if (_fieldErrors.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFFDC2626).withValues(alpha: 0.35),
                ),
              ),
              child: const Text(
                'Please fix the highlighted input fields before calculating.',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFDC2626),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResultCardsGrid(InflationCalculationResult res, bool isMobile) {
    final List<_MetricCardSpec> specs;
    final String summaryBanner;
    final Color bannerTint;

    switch (res.input.mode) {
      case InflationCalculatorMode.futureCost:
        specs = [
          _MetricCardSpec(
            title: 'Current Price',
            value: InflationImpactCalculator.formatInr(res.input.currentAmount),
            subtitle: 'Present cost in today’s rupees',
            accent: _forestGreen,
            icon: LucideIcons.tag,
          ),
          _MetricCardSpec(
            title: 'Projected Future Price',
            value: InflationImpactCalculator.formatInr(res.futureCost),
            subtitle:
                'After ${res.input.years} year(s) at ${InflationImpactCalculator.formatPercent(res.input.annualInflationRate)}',
            accent: _emerald,
            icon: LucideIcons.trendingUp,
            highlighted: true,
          ),
          _MetricCardSpec(
            title: 'Additional Amount Required',
            value: InflationImpactCalculator.formatInr(
              res.additionalAmountRequired,
            ),
            subtitle:
                'Avg ${InflationImpactCalculator.formatInr(res.averageAnnualIncrease)}/yr inflation rise',
            accent: _warningAmber,
            icon: LucideIcons.plusCircle,
          ),
          _MetricCardSpec(
            title: 'Cumulative Inflation',
            value: InflationImpactCalculator.formatPercent(
              res.cumulativeInflationPercent,
              decimals: 2,
            ),
            subtitle: 'Compounded over ${res.input.years} year(s)',
            accent: _infoBlue,
            icon: LucideIcons.percent,
          ),
        ];
        summaryBanner =
            'Hypothetical projection: ${InflationImpactCalculator.formatInr(res.input.currentAmount)} today could require ${InflationImpactCalculator.formatInr(res.futureCost)} after ${res.input.years} year(s) assuming ${InflationImpactCalculator.formatPercent(res.input.annualInflationRate)} annual inflation.';
        bannerTint = _mintBg;
      case InflationCalculatorMode.purchasingPower:
        specs = [
          _MetricCardSpec(
            title: 'Current Money',
            value: InflationImpactCalculator.formatInr(res.input.currentAmount),
            subtitle: 'Nominal sum held unchanged',
            accent: _forestGreen,
            icon: LucideIcons.banknote,
          ),
          _MetricCardSpec(
            title: 'Future Purchasing Power',
            value: InflationImpactCalculator.formatInr(
              res.futurePurchasingPower,
            ),
            subtitle: 'Equivalent value in today’s rupees',
            accent: _violet,
            icon: LucideIcons.wallet,
            highlighted: true,
          ),
          _MetricCardSpec(
            title: 'Purchasing Power Lost',
            value: InflationImpactCalculator.formatInr(res.purchasingPowerLost),
            subtitle: 'Real value eroded by inflation',
            accent: _warningAmber,
            icon: LucideIcons.trendingDown,
          ),
          _MetricCardSpec(
            title: 'Percentage Reduction',
            value: InflationImpactCalculator.formatPercent(
              res.purchasingPowerReductionPercent,
              decimals: 2,
            ),
            subtitle: 'Cumulative real erosion',
            accent: const Color(0xFFDC2626),
            icon: LucideIcons.percent,
          ),
        ];
        summaryBanner =
            'Purchasing-power distinction: your fixed ${InflationImpactCalculator.formatInr(res.input.currentAmount)} buys goods worth ${InflationImpactCalculator.formatInr(res.futurePurchasingPower)} today after ${res.input.years} year(s). (To retain full ${InflationImpactCalculator.formatInr(res.input.currentAmount)} buying power instead, you would need ${InflationImpactCalculator.formatInr(res.futureCost)}.)';
        bannerTint = const Color(0xFFF5F3FF);
      case InflationCalculatorMode.requiredSavings:
        final hasSurplus = res.existingSavingsSurplus > 0;
        specs = [
          _MetricCardSpec(
            title: 'Current Target',
            value: InflationImpactCalculator.formatInr(res.input.currentAmount),
            subtitle: 'Purchase goal in today’s rupees',
            accent: _forestGreen,
            icon: LucideIcons.flag,
          ),
          _MetricCardSpec(
            title: 'Inflation-Adjusted Target',
            value: InflationImpactCalculator.formatInr(res.futureCost),
            subtitle: 'Projected goal in ${res.input.years} year(s)',
            accent: _emerald,
            icon: LucideIcons.target,
            highlighted: true,
          ),
          _MetricCardSpec(
            title: 'Current Savings',
            value: InflationImpactCalculator.formatInr(
              res.input.currentSavings,
            ),
            subtitle: 'Entered savings available today',
            accent: _infoBlue,
            icon: LucideIcons.piggyBank,
          ),
          _MetricCardSpec(
            title: 'Remaining Savings Requirement',
            value: InflationImpactCalculator.formatInr(
              res.remainingSavingsRequirement,
            ),
            subtitle: hasSurplus
                ? 'Surplus of ${InflationImpactCalculator.formatInr(res.existingSavingsSurplus)} above target'
                : 'Before investment returns',
            accent: hasSurplus ? _brightGreen : _warningAmber,
            icon: hasSurplus ? LucideIcons.checkCircle2 : LucideIcons.coins,
          ),
        ];
        summaryBanner = hasSurplus
            ? 'Your entered savings (${InflationImpactCalculator.formatInr(res.input.currentSavings)}) already exceed the inflation-adjusted target (${InflationImpactCalculator.formatInr(res.futureCost)}) by ${InflationImpactCalculator.formatInr(res.existingSavingsSurplus)}.'
            : 'Hypothetical target: accumulating an additional ${InflationImpactCalculator.formatInr(res.remainingSavingsRequirement)} bridges the inflation-adjusted goal of ${InflationImpactCalculator.formatInr(res.futureCost)}.';
        bannerTint = const Color(0xFFEFF6FF);
    }

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCols = constraints.maxWidth >= 520;
            if (!twoCols) {
              return Column(
                children: specs
                    .map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildMetricKpiCard(s),
                      ),
                    )
                    .toList(),
              );
            }
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildMetricKpiCard(specs[0])),
                    const SizedBox(width: 12),
                    Expanded(child: _buildMetricKpiCard(specs[1])),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _buildMetricKpiCard(specs[2])),
                    const SizedBox(width: 12),
                    Expanded(child: _buildMetricKpiCard(specs[3])),
                  ],
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: bannerTint,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(LucideIcons.info, size: 17, color: _forestGreen),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  summaryBanner,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: _textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (res.input.mode == InflationCalculatorMode.requiredSavings &&
            res.projectedSavingsAtHorizon != null) ...[
          const SizedBox(height: 12),
          _buildReturnAssumptionCard(res),
        ],
      ],
    );
  }

  Widget _buildMetricKpiCard(_MetricCardSpec spec) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: spec.highlighted
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_forestGreen, _emerald],
              )
            : null,
        color: spec.highlighted ? null : _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: spec.highlighted ? null : Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: (spec.highlighted ? _forestGreen : _textPrimary).withValues(
              alpha: spec.highlighted ? 0.16 : 0.03,
            ),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: spec.highlighted
                      ? Colors.white.withValues(alpha: 0.16)
                      : spec.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Icon(
                    spec.icon,
                    size: 14.5,
                    color: spec.highlighted ? Colors.white : spec.accent,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  spec.title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: spec.highlighted
                        ? const Color(0xFFD1FAE5)
                        : _textSecondary,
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
              spec.value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: spec.highlighted ? Colors.white : _textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            spec.subtitle,
            style: TextStyle(
              fontSize: 11.5,
              color: spec.highlighted
                  ? const Color(0xFFA7F3D0)
                  : _textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReturnAssumptionCard(InflationCalculationResult res) {
    final projectedSavings = res.projectedSavingsAtHorizon!;
    final netGap = res.netGapAfterExpectedReturn!;
    final monthlyContrib = res.estimatedMonthlyContribution!;
    final returnRate = res.input.expectedReturnRate!;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _infoBlue.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.lineChart, size: 16, color: _infoBlue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Savings Growth Comparison (At Assumed ${InflationImpactCalculator.formatPercent(returnRate)} Return)',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: _textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 18,
            runSpacing: 8,
            children: [
              _inlineStat(
                'Projected Current Savings',
                InflationImpactCalculator.formatInr(projectedSavings),
                _infoBlue,
              ),
              _inlineStat(
                netGap > 0 ? 'Remaining Gap After Return' : 'Projected Surplus',
                InflationImpactCalculator.formatInr(netGap.abs()),
                netGap > 0 ? _warningAmber : _emerald,
              ),
              if (monthlyContrib > 0)
                _inlineStat(
                  'Illustrative Monthly Savings (Annuity)',
                  '${InflationImpactCalculator.formatInr(monthlyContrib)}/mo',
                  _forestGreen,
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Calculated using standard ordinary-annuity compounding from your entered return assumption. Investment returns are hypothetical and not guaranteed.',
            style: TextStyle(fontSize: 11, color: _textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _inlineStat(String label, String val, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: _textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          val,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 5. Mode-Contextual Interactive Visualizations
  // ---------------------------------------------------------------------------
  Widget _buildModeContextualCharts(
    InflationCalculationResult res,
    bool isMobile,
  ) {
    final projections = res.yearlyProjections;
    final activeIdx =
        (_hoveredChartYearIndex != null &&
            _hoveredChartYearIndex! >= 0 &&
            _hoveredChartYearIndex! < projections.length)
        ? _hoveredChartYearIndex!
        : null;
    final activePt = activeIdx != null ? projections[activeIdx] : null;

    if (res.input.mode == InflationCalculatorMode.futureCost) {
      final values = projections.map((p) => p.projectedCost).toList();
      return Column(
        children: [
          _buildInteractiveLineChartCard(
            title: 'Future Cost Growth',
            subtitle:
                'Year-by-year compounded price trajectory (Today to Year ${res.input.years})',
            lineColor: _emerald,
            secondaryLineColor: null,
            secondaryValues: null,
            primaryLabel: 'Projected Price',
            secondaryLabel: null,
            projections: projections,
            primaryValues: values,
            activeIndex: activeIdx,
            activeBadgeText: activePt != null
                ? '${activePt.label}: ${InflationImpactCalculator.formatInr(activePt.projectedCost)} (+${InflationImpactCalculator.formatPercent(activePt.cumulativeInflationPercent)})'
                : null,
            isMobile: isMobile,
          ),
          const SizedBox(height: 14),
          _buildComparisonBarCard(
            title: 'Current Price vs Future Price',
            subtitle:
                'Visualizing present cost against projected inflation-adjusted outlay',
            bars: [
              _BarMetric(
                label: 'Current Price',
                amount: res.input.currentAmount,
                color: _brightGreen,
              ),
              _BarMetric(
                label: 'Future Cost (Year ${res.input.years})',
                amount: res.futureCost,
                color: _infoBlue,
              ),
              _BarMetric(
                label: 'Additional Amount Required',
                amount: res.additionalAmountRequired,
                color: _warningAmber,
              ),
            ],
            isMobile: isMobile,
          ),
        ],
      );
    }

    if (res.input.mode == InflationCalculatorMode.purchasingPower) {
      final ppValues = projections.map((p) => p.purchasingPower).toList();
      final faceValues = List<double>.filled(
        projections.length,
        res.input.currentAmount,
      );
      return Column(
        children: [
          _buildInteractiveLineChartCard(
            title: 'Purchasing Power Decline',
            subtitle:
                'Real buying power in today’s rupees vs fixed nominal face amount',
            lineColor: _violet,
            secondaryLineColor: _textSecondary.withValues(alpha: 0.45),
            secondaryValues: faceValues,
            primaryLabel: 'Real Purchasing Power',
            secondaryLabel: 'Nominal Fixed Amount',
            projections: projections,
            primaryValues: ppValues,
            activeIndex: activeIdx,
            activeBadgeText: activePt != null
                ? '${activePt.label}: ${InflationImpactCalculator.formatInr(activePt.purchasingPower)} (-${InflationImpactCalculator.formatPercent(activePt.purchasingPowerReductionPercent)})'
                : null,
            isMobile: isMobile,
          ),
          const SizedBox(height: 14),
          _buildComparisonBarCard(
            title: 'Today’s Value vs Future Purchasing Power',
            subtitle:
                'Cumulative purchasing-power reduction over ${res.input.years} year(s)',
            bars: [
              _BarMetric(
                label: 'Current Purchasing Power (Today)',
                amount: res.input.currentAmount,
                color: _emerald,
              ),
              _BarMetric(
                label: 'Future Equivalent Value (Year ${res.input.years})',
                amount: res.futurePurchasingPower,
                color: _violet,
              ),
              _BarMetric(
                label: 'Purchasing Power Lost',
                amount: res.purchasingPowerLost,
                color: _warningAmber,
              ),
            ],
            isMobile: isMobile,
          ),
        ],
      );
    }

    // Mode 3: Required Savings Target
    final targetValues = projections.map((p) => p.projectedCost).toList();
    final savingsValues = projections.map((p) => p.projectedSavings).toList();
    return Column(
      children: [
        _buildInteractiveLineChartCard(
          title: 'Future Target vs Savings Trajectory',
          subtitle:
              'Inflation-adjusted goal progression vs entered savings baseline',
          lineColor: _emerald,
          secondaryLineColor: _infoBlue,
          secondaryValues: savingsValues,
          primaryLabel: 'Inflation-Adjusted Target',
          secondaryLabel: res.input.expectedReturnRate != null
              ? 'Projected Savings (${InflationImpactCalculator.formatPercent(res.input.expectedReturnRate!)})'
              : 'Current Savings',
          projections: projections,
          primaryValues: targetValues,
          activeIndex: activeIdx,
          activeBadgeText: activePt != null
              ? '${activePt.label}: Target ${InflationImpactCalculator.formatInr(activePt.projectedCost)} · Savings ${InflationImpactCalculator.formatInr(activePt.projectedSavings)}'
              : null,
          isMobile: isMobile,
        ),
        const SizedBox(height: 14),
        _buildComparisonBarCard(
          title: 'Current Target vs Inflation-Adjusted Goal',
          subtitle: 'Required future accumulation compared against savings',
          bars: [
            _BarMetric(
              label: 'Current Goal',
              amount: res.input.currentAmount,
              color: _brightGreen,
            ),
            _BarMetric(
              label: 'Inflation-Adjusted Target',
              amount: res.futureCost,
              color: _emerald,
            ),
            _BarMetric(
              label: 'Current Savings',
              amount: res.input.currentSavings,
              color: _infoBlue,
            ),
          ],
          isMobile: isMobile,
        ),
      ],
    );
  }

  Widget _buildInteractiveLineChartCard({
    required String title,
    required String subtitle,
    required Color lineColor,
    required Color? secondaryLineColor,
    required List<double>? secondaryValues,
    required String primaryLabel,
    required String? secondaryLabel,
    required List<InflationYearProjection> projections,
    required List<double> primaryValues,
    required int? activeIndex,
    required String? activeBadgeText,
    required bool isMobile,
  }) {
    double maxVal = 0.0;
    for (final v in primaryValues) {
      maxVal = math.max(maxVal, v);
    }
    if (secondaryValues != null) {
      for (final v in secondaryValues) {
        maxVal = math.max(maxVal, v);
      }
    }
    final ceiling = maxVal <= 0 ? 1000.0 : _niceCeiling(maxVal);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: _whiteCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: _textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: _textSecondary),
                  ),
                ],
              ),
              Wrap(
                spacing: 12,
                children: [
                  _legendPill(lineColor, primaryLabel),
                  if (secondaryLabel != null && secondaryLineColor != null)
                    _legendPill(secondaryLineColor, secondaryLabel),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (activeBadgeText != null)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: _deepNavy,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                activeBadgeText,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          SizedBox(
            height: 205,
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children:
                        [
                              InflationImpactCalculator.formatCompact(ceiling),
                              InflationImpactCalculator.formatCompact(
                                ceiling * 0.5,
                              ),
                              '₹0',
                            ]
                            .map(
                              (lbl) => Text(
                                lbl,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: _textSecondary,
                                ),
                              ),
                            )
                            .toList(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      void pickIndex(double dx) {
                        if (projections.isEmpty || constraints.maxWidth <= 0) {
                          return;
                        }
                        final idx =
                            ((dx / constraints.maxWidth) * projections.length)
                                .floor()
                                .clamp(0, projections.length - 1);
                        if (_hoveredChartYearIndex != idx) {
                          setState(() => _hoveredChartYearIndex = idx);
                        }
                      }

                      return MouseRegion(
                        onHover: (e) => pickIndex(e.localPosition.dx),
                        onExit: (_) =>
                            setState(() => _hoveredChartYearIndex = null),
                        child: GestureDetector(
                          onTapDown: (d) => pickIndex(d.localPosition.dx),
                          child: CustomPaint(
                            size: Size(constraints.maxWidth, 205),
                            painter: _InflationAreaLinePainter(
                              primaryValues: primaryValues,
                              secondaryValues: secondaryValues,
                              maxY: ceiling,
                              primaryColor: lineColor,
                              secondaryColor: secondaryLineColor,
                              activeIndex: activeIndex,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 64),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _xAxisLabels(projections, isMobile),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _xAxisLabels(
    List<InflationYearProjection> projections,
    bool isMobile,
  ) {
    final step = math.max(1, (projections.length / (isMobile ? 5 : 8)).ceil());
    return projections.asMap().entries.map((entry) {
      final show =
          entry.key == 0 ||
          entry.key == projections.length - 1 ||
          entry.key % step == 0;
      if (!show) return const SizedBox.shrink();
      return Flexible(
        child: Text(
          entry.value.label,
          maxLines: 1,
          overflow: TextOverflow.clip,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: _hoveredChartYearIndex == entry.key
                ? FontWeight.w800
                : FontWeight.w600,
            color: _hoveredChartYearIndex == entry.key
                ? _deepNavy
                : _textSecondary,
          ),
        ),
      );
    }).toList();
  }

  Widget _buildComparisonBarCard({
    required String title,
    required String subtitle,
    required List<_BarMetric> bars,
    required bool isMobile,
  }) {
    final maxAmount = bars.fold<double>(
      1.0,
      (prev, b) => math.max(prev, b.amount),
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: _whiteCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: _textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: _textSecondary),
          ),
          const SizedBox(height: 14),
          ...bars.map((bar) {
            final ratio = (bar.amount / maxAmount).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          bar.label,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: _textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        InflationImpactCalculator.formatInr(bar.amount),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: bar.color,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 11,
                      backgroundColor: _mainCanvas,
                      valueColor: AlwaysStoppedAnimation<Color>(bar.color),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 6. Scenario Comparison Results & Multi-Line Chart
  // ---------------------------------------------------------------------------
  Widget _buildScenarioComparisonResultsCard(
    InflationCalculationResult baseResult,
    List<InflationScenarioResult> scenarios,
    bool isMobile,
  ) {
    final isPpMode = _mode == InflationCalculatorMode.purchasingPower;
    final colors = [_emerald, _infoBlue, _warningAmber];

    double maxSeries = 1.0;
    for (final s in scenarios) {
      for (final yVal in s.yearlySeries) {
        maxSeries = math.max(maxSeries, yVal);
      }
    }
    final ceiling = _niceCeiling(maxSeries);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: _whiteCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                LucideIcons.gitCompareArrows,
                size: 17,
                color: _infoBlue,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isPpMode
                      ? 'Scenario Comparison (${baseResult.input.years}-Year Purchasing Power)'
                      : 'Scenario Comparison (${baseResult.input.years}-Year Future Cost)',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'User-entered rate assumptions side by side · Not guaranteed inflation outcomes',
            style: TextStyle(fontSize: 11.5, color: _textSecondary),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: scenarios
                .map(
                  (s) => _legendPill(
                    colors[s.slotIndex % colors.length],
                    '${s.scenarioName} (${InflationImpactCalculator.formatPercent(s.annualRatePercent)})',
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 175,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return CustomPaint(
                  size: Size(constraints.maxWidth, 175),
                  painter: _ScenarioMultiLinePainter(
                    scenarios: scenarios,
                    colors: colors,
                    maxY: ceiling,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 36,
              dataRowMinHeight: 38,
              dataRowMaxHeight: 42,
              columnSpacing: 18,
              columns: [
                const DataColumn(label: Text('Scenario')),
                const DataColumn(label: Text('Rate')),
                DataColumn(
                  label: Text(isPpMode ? 'Purchasing Power' : 'Future Cost'),
                ),
                const DataColumn(label: Text('Diff vs Lowest')),
              ],
              rows: scenarios.map((s) {
                final val = isPpMode
                    ? s.futurePurchasingPower
                    : s.projectedFutureCost;
                return DataRow(
                  cells: [
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: colors[s.slotIndex % colors.length],
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            s.scenarioName,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Text(
                        InflationImpactCalculator.formatPercent(
                          s.annualRatePercent,
                        ),
                      ),
                    ),
                    DataCell(
                      Text(
                        InflationImpactCalculator.formatInr(val),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    DataCell(
                      Text(
                        s.differenceFromLowest > 0
                            ? '+${InflationImpactCalculator.formatInr(s.differenceFromLowest)}'
                            : 'Baseline',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: s.differenceFromLowest > 0
                              ? _warningAmber
                              : _emerald,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 7. Dynamic Year-by-Year Projection Table
  // ---------------------------------------------------------------------------
  Widget _buildYearlyProjectionTableCard(
    InflationCalculationResult res,
    bool isMobile,
  ) {
    final isPp = _mode == InflationCalculatorMode.purchasingPower;
    final isSavings = _mode == InflationCalculatorMode.requiredSavings;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: _whiteCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.table, size: 17, color: _forestGreen),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Year-by-Year Inflation Projection',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Dynamically compounded annually at ${InflationImpactCalculator.formatPercent(res.input.annualInflationRate)} over ${res.input.years} year(s)',
            style: const TextStyle(fontSize: 12, color: _textSecondary),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 38,
              dataRowMinHeight: 36,
              dataRowMaxHeight: 40,
              columnSpacing: isMobile ? 18 : 26,
              headingRowColor: WidgetStateProperty.all(_mainCanvas),
              columns: isPp
                  ? const [
                      DataColumn(label: Text('Year')),
                      DataColumn(label: Text('Purchasing Power')),
                      DataColumn(label: Text('Value Lost')),
                      DataColumn(label: Text('Reduction')),
                    ]
                  : isSavings
                  ? const [
                      DataColumn(label: Text('Year')),
                      DataColumn(label: Text('Adjusted Target')),
                      DataColumn(label: Text('Projected Savings')),
                      DataColumn(label: Text('Remaining Gap')),
                    ]
                  : const [
                      DataColumn(label: Text('Year')),
                      DataColumn(label: Text('Projected Price')),
                      DataColumn(label: Text('Yearly Increase')),
                      DataColumn(label: Text('Cumulative Inflation')),
                    ],
              rows: res.yearlyProjections.map((row) {
                if (isPp) {
                  return DataRow(
                    cells: [
                      DataCell(Text(row.label)),
                      DataCell(
                        Text(
                          InflationImpactCalculator.formatInr(
                            row.purchasingPower,
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      DataCell(
                        Text(
                          InflationImpactCalculator.formatInr(
                            row.purchasingPowerLost,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          InflationImpactCalculator.formatPercent(
                            row.purchasingPowerReductionPercent,
                          ),
                        ),
                      ),
                    ],
                  );
                }
                if (isSavings) {
                  return DataRow(
                    cells: [
                      DataCell(Text(row.label)),
                      DataCell(
                        Text(
                          InflationImpactCalculator.formatInr(
                            row.projectedCost,
                          ),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      DataCell(
                        Text(
                          InflationImpactCalculator.formatInr(
                            row.projectedSavings,
                          ),
                        ),
                      ),
                      DataCell(
                        Text(
                          InflationImpactCalculator.formatInr(
                            row.remainingTargetGap,
                          ),
                        ),
                      ),
                    ],
                  );
                }
                return DataRow(
                  cells: [
                    DataCell(Text(row.label)),
                    DataCell(
                      Text(
                        InflationImpactCalculator.formatInr(row.projectedCost),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    DataCell(
                      Text(
                        row.yearIndex == 0
                            ? '—'
                            : '+${InflationImpactCalculator.formatInr(row.annualCostIncrease)}',
                      ),
                    ),
                    DataCell(
                      Text(
                        InflationImpactCalculator.formatPercent(
                          row.cumulativeInflationPercent,
                        ),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 8. Expandable Financial Explanation & Assumptions Panel
  // ---------------------------------------------------------------------------
  Widget _buildFinancialExplanationCard(bool isMobile) {
    return Container(
      width: double.infinity,
      decoration: _whiteCardDecoration(),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: _showExplanation,
            onExpansionChanged: (v) => setState(() => _showExplanation = v),
            tilePadding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 20,
              vertical: 6,
            ),
            childrenPadding: EdgeInsets.fromLTRB(
              isMobile ? 16 : 20,
              0,
              isMobile ? 16 : 20,
              18,
            ),
            leading: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _mintBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Icon(
                  LucideIcons.bookOpen,
                  size: 16,
                  color: _forestGreen,
                ),
              ),
            ),
            title: const Text(
              'How Inflation Affects Your Money',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: _textPrimary,
              ),
            ),
            subtitle: const Text(
              'Key concepts and calculation assumptions',
              style: TextStyle(fontSize: 12, color: _textSecondary),
            ),
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Understanding Inflation',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: _forestGreen,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              for (final point in const [
                'Inflation means prices generally rise over time.',
                'The same amount of money may purchase fewer goods in the future.',
                'Compounding inflation increases the future cost each year.',
                'A fixed amount of savings may lose purchasing power.',
                'Inflation-adjusted goals help you plan future purchases accurately.',
              ])
                _bulletLine(point, _emerald),
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Calculation Assumptions',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: _deepNavy,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              for (final point in const [
                'Inflation is assumed to remain constant at the rate entered by you.',
                'The calculation uses annual compounding.',
                'Actual inflation may fluctuate over time.',
                'The result is a hypothetical estimate, not a guaranteed future price.',
                'Taxes, product-specific price changes, and market conditions are not included.',
              ])
                _bulletLine(point, _textSecondary),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bulletLine(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Icon(LucideIcons.check, size: 13, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12.5,
                color: _textSecondary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendPill(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: _textSecondary,
          ),
        ),
      ],
    );
  }

  BoxDecoration _whiteCardDecoration() {
    return BoxDecoration(
      color: _cardBg,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: _border),
      boxShadow: [
        BoxShadow(
          color: _textPrimary.withValues(alpha: 0.03),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  double _niceCeiling(double raw) {
    if (raw <= 0) return 1000.0;
    final exp = (math.log(raw) / math.ln10).floor();
    final mag = math.pow(10, exp).toDouble();
    final norm = raw / mag;
    if (norm <= 1.2) return 1.2 * mag;
    if (norm <= 1.5) return 1.5 * mag;
    if (norm <= 2.0) return 2.0 * mag;
    if (norm <= 2.5) return 2.5 * mag;
    if (norm <= 5.0) return 5.0 * mag;
    if (norm <= 7.5) return 7.5 * mag;
    return 10.0 * mag;
  }
}

class _MetricCardSpec {
  final String title;
  final String value;
  final String subtitle;
  final Color accent;
  final IconData icon;
  final bool highlighted;

  const _MetricCardSpec({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.accent,
    required this.icon,
    this.highlighted = false,
  });
}

class _BarMetric {
  final String label;
  final double amount;
  final Color color;

  const _BarMetric({
    required this.label,
    required this.amount,
    required this.color,
  });
}

class _InflationAreaLinePainter extends CustomPainter {
  final List<double> primaryValues;
  final List<double>? secondaryValues;
  final double maxY;
  final Color primaryColor;
  final Color? secondaryColor;
  final int? activeIndex;

  _InflationAreaLinePainter({
    required this.primaryValues,
    required this.secondaryValues,
    required this.maxY,
    required this.primaryColor,
    required this.secondaryColor,
    this.activeIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (primaryValues.isEmpty || maxY <= 0) return;
    const topPad = 12.0;
    const bottomPad = 8.0;
    final baselineY = size.height - bottomPad;
    final plotHeight = math.max(1.0, baselineY - topPad);

    final guidePaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, topPad), Offset(size.width, topPad), guidePaint);
    canvas.drawLine(
      Offset(0, topPad + plotHeight * 0.5),
      Offset(size.width, topPad + plotHeight * 0.5),
      guidePaint,
    );
    canvas.drawLine(
      Offset(0, baselineY),
      Offset(size.width, baselineY),
      Paint()
        ..color = const Color(0xFF94A3B8)
        ..strokeWidth = 1.2,
    );

    final slotWidth = primaryValues.length > 1
        ? size.width / (primaryValues.length - 1)
        : size.width;

    List<Offset> toPoints(List<double> vals) {
      return [
        for (int i = 0; i < vals.length; i++)
          Offset(
            primaryValues.length == 1 ? size.width / 2 : slotWidth * i,
            baselineY - ((vals[i] / maxY).clamp(0.0, 1.0) * plotHeight),
          ),
      ];
    }

    final pPoints = toPoints(primaryValues);
    if (secondaryValues != null &&
        secondaryColor != null &&
        secondaryValues!.length == primaryValues.length) {
      final sPoints = toPoints(secondaryValues!);
      final sPath = _monotoneSpline(sPoints, topPad, baselineY);
      canvas.drawPath(
        sPath,
        Paint()
          ..color = secondaryColor!
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      for (final pt in sPoints) {
        canvas.drawCircle(pt, 3.0, Paint()..color = secondaryColor!);
      }
    }

    if (pPoints.length > 1) {
      final areaPath = _monotoneSpline(pPoints, topPad, baselineY)
        ..lineTo(pPoints.last.dx, baselineY)
        ..lineTo(pPoints.first.dx, baselineY)
        ..close();
      canvas.drawPath(
        areaPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              primaryColor.withValues(alpha: 0.25),
              primaryColor.withValues(alpha: 0.02),
            ],
          ).createShader(Rect.fromLTWH(0, topPad, size.width, plotHeight)),
      );
      canvas.drawPath(
        _monotoneSpline(pPoints, topPad, baselineY),
        Paint()
          ..color = primaryColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8
          ..strokeCap = StrokeCap.round,
      );
    }

    for (int i = 0; i < pPoints.length; i++) {
      final isSelected = activeIndex == i;
      if (isSelected) {
        canvas.drawLine(
          Offset(pPoints[i].dx, topPad),
          Offset(pPoints[i].dx, baselineY),
          Paint()
            ..color = const Color(0xFF101B2C).withValues(alpha: 0.28)
            ..strokeWidth = 1.2,
        );
      }
      canvas.drawCircle(
        pPoints[i],
        isSelected ? 7.5 : 5.0,
        Paint()
          ..color = primaryColor.withValues(alpha: isSelected ? 0.24 : 0.14),
      );
      canvas.drawCircle(
        pPoints[i],
        isSelected ? 4.8 : 3.5,
        Paint()..color = primaryColor,
      );
      canvas.drawCircle(pPoints[i], 1.8, Paint()..color = Colors.white);
    }
  }

  Path _monotoneSpline(List<Offset> pts, double minY, double maxY) {
    final path = Path();
    if (pts.isEmpty) return path;
    path.moveTo(pts.first.dx, pts.first.dy.clamp(minY, maxY));
    for (int i = 0; i < pts.length - 1; i++) {
      final p0 = pts[i];
      final p1 = pts[i + 1];
      final midX = (p0.dx + p1.dx) / 2.0;
      path.cubicTo(
        midX,
        p0.dy.clamp(minY, maxY),
        midX,
        p1.dy.clamp(minY, maxY),
        p1.dx,
        p1.dy.clamp(minY, maxY),
      );
    }
    return path;
  }

  @override
  bool shouldRepaint(covariant _InflationAreaLinePainter oldDelegate) {
    return oldDelegate.primaryValues != primaryValues ||
        oldDelegate.secondaryValues != secondaryValues ||
        oldDelegate.maxY != maxY ||
        oldDelegate.activeIndex != activeIndex;
  }
}

class _ScenarioMultiLinePainter extends CustomPainter {
  final List<InflationScenarioResult> scenarios;
  final List<Color> colors;
  final double maxY;

  _ScenarioMultiLinePainter({
    required this.scenarios,
    required this.colors,
    required this.maxY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (scenarios.isEmpty || maxY <= 0) return;
    const topPad = 10.0;
    const bottomPad = 10.0;
    final baselineY = size.height - bottomPad;
    final plotHeight = math.max(1.0, baselineY - topPad);

    canvas.drawLine(
      Offset(0, baselineY),
      Offset(size.width, baselineY),
      Paint()
        ..color = const Color(0xFF94A3B8)
        ..strokeWidth = 1.2,
    );
    canvas.drawLine(
      Offset(0, topPad),
      Offset(size.width, topPad),
      Paint()
        ..color = const Color(0xFFE2E8F0)
        ..strokeWidth = 1,
    );

    for (final s in scenarios) {
      final vals = s.yearlySeries;
      if (vals.isEmpty) continue;
      final color = colors[s.slotIndex % colors.length];
      final slot = vals.length > 1
          ? size.width / (vals.length - 1)
          : size.width;
      final pts = [
        for (int i = 0; i < vals.length; i++)
          Offset(
            vals.length == 1 ? size.width / 2 : slot * i,
            baselineY - ((vals[i] / maxY).clamp(0.0, 1.0) * plotHeight),
          ),
      ];
      if (pts.length > 1) {
        final path = Path()..moveTo(pts.first.dx, pts.first.dy);
        for (int i = 0; i < pts.length - 1; i++) {
          final midX = (pts[i].dx + pts[i + 1].dx) / 2.0;
          path.cubicTo(
            midX,
            pts[i].dy,
            midX,
            pts[i + 1].dy,
            pts[i + 1].dx,
            pts[i + 1].dy,
          );
        }
        canvas.drawPath(
          path,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..strokeCap = StrokeCap.round,
        );
      }
      for (final pt in pts) {
        canvas.drawCircle(pt, 3.2, Paint()..color = color);
        canvas.drawCircle(pt, 1.5, Paint()..color = Colors.white);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ScenarioMultiLinePainter oldDelegate) {
    return oldDelegate.scenarios != scenarios || oldDelegate.maxY != maxY;
  }
}
