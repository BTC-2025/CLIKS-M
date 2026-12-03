import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/investment_projection_generator.dart';
import '../../models/sip_calculation_result.dart';
import '../../models/sip_calculator_inputs.dart';
import '../widgets/calculator_mode_selector.dart';
import '../widgets/inflation_adjusted_view.dart';
import '../widgets/investment_breakdown_chart.dart';
import '../widgets/investment_growth_chart.dart';
import '../widgets/investment_summary_cards.dart';
import '../widgets/lump_sum_input_panel.dart';
import '../widgets/return_scenario_comparison.dart';
import '../widgets/sip_calculator_theme.dart';
import '../widgets/sip_input_panel.dart';
import '../widgets/sip_projection_table.dart';

/// Dedicated UI-only SIP & Compound Interest Calculator inside Payments.
///
/// Strictly ephemeral local state — zero APIs, zero persistence, and zero
/// interaction with live user accounts or real mutual fund/stock holdings.
class SipCalculatorPage extends StatefulWidget {
  const SipCalculatorPage({super.key});

  @override
  State<SipCalculatorPage> createState() => _SipCalculatorPageState();
}

class _SipCalculatorPageState extends State<SipCalculatorPage> {
  final GlobalKey _resultsAnchorKey = GlobalKey();

  late final TextEditingController _monthlySipController;
  late final TextEditingController _sipInitialController;
  late final TextEditingController _lumpSumInitialController;
  late final TextEditingController _yearsController;
  late final TextEditingController _annualReturnController;
  late final TextEditingController _stepUpController;
  late final TextEditingController _inflationController;
  late final List<TextEditingController> _scenarioRateControllers;

  SipCalculatorMode _mode = SipCalculatorMode.sip;
  ContributionTiming _timing = SipCalculatorInputs.defaultTiming;
  bool _showInflationAdjusted = false;

  Map<String, String> _fieldErrors = const {};
  Map<int, String> _scenarioErrors = const {};
  SipCalculationResult? _result;

  @override
  void initState() {
    super.initState();
    _monthlySipController = TextEditingController();
    _sipInitialController = TextEditingController();
    _lumpSumInitialController = TextEditingController();
    _yearsController = TextEditingController();
    _annualReturnController = TextEditingController();
    _stepUpController = TextEditingController();
    _inflationController = TextEditingController();
    _scenarioRateControllers = [
      TextEditingController(),
      TextEditingController(),
      TextEditingController(),
    ];
    _resetDefaults(notify: false);
  }

  @override
  void dispose() {
    _monthlySipController.dispose();
    _sipInitialController.dispose();
    _lumpSumInitialController.dispose();
    _yearsController.dispose();
    _annualReturnController.dispose();
    _stepUpController.dispose();
    _inflationController.dispose();
    for (final c in _scenarioRateControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _resetDefaults({bool notify = true}) {
    _mode = SipCalculatorMode.sip;
    _timing = SipCalculatorInputs.defaultTiming;
    _showInflationAdjusted = false;

    _monthlySipController.text = '5000';
    _sipInitialController.text = '0';
    _lumpSumInitialController.text = '100000';
    _yearsController.text = '${SipCalculatorInputs.defaultInvestmentYears}';
    _annualReturnController.text = '12';
    _stepUpController.text = '0';
    _inflationController.text = '6';

    _scenarioRateControllers[0].text = '8';
    _scenarioRateControllers[1].text = '12';
    _scenarioRateControllers[2].text = '15';

    final computed = InvestmentProjectionGenerator.evaluate(
      const SipCalculatorInputs(),
    );

    if (!notify) {
      _fieldErrors = const {};
      _scenarioErrors = const {};
      _result = computed;
      return;
    }

    setState(() {
      _fieldErrors = const {};
      _scenarioErrors = const {};
      _result = computed;
    });
  }

  TextEditingController get _activeInitialController =>
      _mode == SipCalculatorMode.sip
      ? _sipInitialController
      : _lumpSumInitialController;

  void _recalculate({bool scrollToResults = false}) {
    final outcome = InvestmentProjectionGenerator.validateRawInputs(
      mode: _mode,
      monthlySipRaw: _monthlySipController.text,
      initialInvestmentRaw: _activeInitialController.text,
      yearsRaw: _yearsController.text,
      annualReturnRaw: _annualReturnController.text,
      stepUpRaw: _stepUpController.text,
      timing: _timing,
      showInflationAdjusted: _showInflationAdjusted,
      inflationRaw: _inflationController.text,
    );

    final scenarioOutcome = InvestmentProjectionGenerator.validateScenarioRates(
      _scenarioRateControllers.map((c) => c.text).toList(),
    );

    if (!outcome.isValid) {
      setState(() {
        _fieldErrors = outcome.fieldErrors;
        _scenarioErrors = scenarioOutcome.isValid
            ? const {}
            : scenarioOutcome.errors;
        _result = null;
      });
      return;
    }

    final scenarioRates = scenarioOutcome.isValid
        ? scenarioOutcome.validatedRates
        : const <double>[];

    final computed = InvestmentProjectionGenerator.evaluate(
      outcome.validatedInputs!,
      scenarioRates: scenarioRates,
    );

    setState(() {
      _fieldErrors = const {};
      _scenarioErrors = scenarioOutcome.isValid
          ? const {}
          : scenarioOutcome.errors;
      _result = computed;
    });

    if (scrollToResults) {
      final ctx = _resultsAnchorKey.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    }
  }

  void _switchMode(SipCalculatorMode nextMode) {
    if (_mode == nextMode) return;
    setState(() {
      _mode = nextMode;
      _fieldErrors = const {};
    });
    _recalculate();
  }

  void _onFieldChanged(String clearedKey) {
    setState(() {
      if (_fieldErrors.containsKey(clearedKey)) {
        _fieldErrors = Map<String, String>.from(_fieldErrors)
          ..remove(clearedKey);
      }
    });
    _recalculate();
  }

  void _onScenarioChanged(int idx) {
    setState(() {
      if (_scenarioErrors.containsKey(idx)) {
        _scenarioErrors = Map<int, String>.from(_scenarioErrors)..remove(idx);
      }
    });
    _recalculate();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 720;
    final isDesktopSplit = screenWidth >= 1040;
    final pad = isMobile ? 16.0 : 28.0;

    return Scaffold(
      backgroundColor: SipCalculatorTheme.mainCanvas,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(pad, 22, pad, isMobile ? 110 : 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(isMobile),
            const SizedBox(height: 18),
            if (isDesktopSplit)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 44, child: _buildLeftInputsCard(isMobile)),
                  const SizedBox(width: 20),
                  Expanded(flex: 56, child: _buildRightResultsColumn(isMobile)),
                ],
              )
            else ...[
              _buildLeftInputsCard(isMobile),
              const SizedBox(height: 18),
              _buildRightResultsColumn(isMobile),
            ],
            const SizedBox(height: 20),
            _buildDisclaimer(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 18 : 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [SipCalculatorTheme.deepNavy, Color(0xFF143832)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: SipCalculatorTheme.deepNavy.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stackActions = constraints.maxWidth < 760;
          final titleBlock = Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: SipCalculatorTheme.brightGreen.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: SipCalculatorTheme.brightGreen.withValues(
                      alpha: 0.4,
                    ),
                  ),
                ),
                child: const Center(
                  child: Icon(
                    LucideIcons.trendingUp,
                    size: 22,
                    color: SipCalculatorTheme.brightGreen,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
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
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.sparkles,
                            size: 12,
                            color: SipCalculatorTheme.brightGreen,
                          ),
                          SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              'COMPOUNDING & WEALTH TOOL · LOCAL ONLY',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                color: SipCalculatorTheme.brightGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'SIP & Compound Interest Calculator',
                      style: TextStyle(
                        fontSize: isMobile ? 21 : 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Calculate how your monthly investments can grow over time through the power of compounding. Estimate your maturity amount, investment returns, and future wealth.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFFE2E8F0),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Explore fixed or step-up SIPs, beginning vs end-of-month timing, or one-time lump-sum compounding with assumed return scenarios.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final actions = Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _resetDefaults(),
                icon: const Icon(LucideIcons.rotateCcw, size: 15),
                label: const Text('Reset'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _recalculate(scrollToResults: true),
                icon: const Icon(LucideIcons.refreshCw, size: 15),
                label: const Text(
                  'Calculate / Update',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: SipCalculatorTheme.brightGreen,
                  foregroundColor: SipCalculatorTheme.deepNavy,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
            ],
          );

          if (stackActions) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [titleBlock, const SizedBox(height: 14), actions],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: titleBlock),
              const SizedBox(width: 16),
              actions,
            ],
          );
        },
      ),
    );
  }

  Widget _buildLeftInputsCard(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      decoration: SipCalculatorTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CalculatorModeSelector(mode: _mode, onChanged: _switchMode),
          const SizedBox(height: 18),
          if (_mode == SipCalculatorMode.sip)
            SipInputPanel(
              monthlySipController: _monthlySipController,
              initialInvestmentController: _sipInitialController,
              yearsController: _yearsController,
              annualReturnController: _annualReturnController,
              stepUpController: _stepUpController,
              timing: _timing,
              fieldErrors: _fieldErrors,
              onFieldChanged: _onFieldChanged,
              onTimingChanged: (nextTiming) {
                setState(() => _timing = nextTiming);
                _recalculate();
              },
              onCalculate: () => _recalculate(scrollToResults: true),
              onReset: () => _resetDefaults(),
            )
          else
            LumpSumInputPanel(
              initialInvestmentController: _lumpSumInitialController,
              yearsController: _yearsController,
              annualReturnController: _annualReturnController,
              fieldErrors: _fieldErrors,
              onFieldChanged: _onFieldChanged,
              onCalculate: () => _recalculate(scrollToResults: true),
              onReset: () => _resetDefaults(),
            ),
        ],
      ),
    );
  }

  Widget _buildRightResultsColumn(bool isMobile) {
    final res = _result;
    return Column(
      key: _resultsAnchorKey,
      children: [
        if (res == null)
          _buildValidationErrorCard(isMobile)
        else ...[
          InvestmentSummaryCards(result: res),
          const SizedBox(height: 14),
          InflationAdjustedView(
            enabled: _showInflationAdjusted,
            inflationController: _inflationController,
            errorText: _fieldErrors['inflation'],
            result: res,
            onToggle: (v) {
              setState(() => _showInflationAdjusted = v);
              _recalculate();
            },
            onInflationChanged: () => _onFieldChanged('inflation'),
            isMobile: isMobile,
          ),
          const SizedBox(height: 14),
          InvestmentGrowthChart(result: res, isMobile: isMobile),
          const SizedBox(height: 14),
          InvestmentBreakdownChart(result: res, isMobile: isMobile),
          const SizedBox(height: 14),
          ReturnScenarioComparison(
            rateControllers: _scenarioRateControllers,
            scenarioErrors: _scenarioErrors,
            scenarios: res.scenarios,
            onRateChanged: _onScenarioChanged,
            isMobile: isMobile,
          ),
          const SizedBox(height: 14),
          SipProjectionTable(result: res, isMobile: isMobile),
        ],
      ],
    );
  }

  Widget _buildValidationErrorCard(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 26),
      decoration: SipCalculatorTheme.cardDecoration(
        borderColor: const Color(0xFFDC2626).withValues(alpha: 0.35),
      ),
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(
              child: Icon(
                LucideIcons.alertCircle,
                size: 24,
                color: Color(0xFFDC2626),
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Fix highlighted investment inputs to update projection',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: SipCalculatorTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Previous calculated returns are hidden to prevent showing stale values from invalid or incomplete inputs.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: SipCalculatorTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: SipCalculatorTheme.border),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            LucideIcons.shieldAlert,
            size: 16,
            color: SipCalculatorTheme.textSecondary,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'These calculations are estimates based on the investment amount, duration, and expected annual return entered by the user. Actual market returns may vary. Taxes, fees, inflation, and market fluctuations can affect the final value. This calculator is for educational and planning purposes only and does not guarantee investment returns.',
              style: TextStyle(
                fontSize: 11.5,
                color: SipCalculatorTheme.textSecondary,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
