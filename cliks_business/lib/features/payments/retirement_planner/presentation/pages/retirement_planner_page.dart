import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../logic/retirement_calculator.dart';
import '../../models/retirement_planner_inputs.dart';
import '../../models/retirement_projection_result.dart';
import '../widgets/inflation_impact_chart.dart';
import '../widgets/investment_breakdown_chart.dart';
import '../widgets/retirement_input_panel.dart';
import '../widgets/retirement_planner_theme.dart';
import '../widgets/retirement_projection_chart.dart';
import '../widgets/retirement_projection_table.dart';
import '../widgets/retirement_summary_cards.dart';
import '../widgets/scenario_comparison.dart';

/// Dedicated UI-only Retirement & Future Wealth Planner under Payments.
///
/// Strictly ephemeral local state — zero network requests, zero persistence,
/// zero side effects on account balances or real financial transactions.
class RetirementPlannerPage extends StatefulWidget {
  const RetirementPlannerPage({super.key});

  @override
  State<RetirementPlannerPage> createState() => _RetirementPlannerPageState();
}

class _RetirementPlannerPageState extends State<RetirementPlannerPage> {
  final GlobalKey _resultsAnchorKey = GlobalKey();

  late final TextEditingController _currentAgeController;
  late final TextEditingController _retirementAgeController;
  late final TextEditingController _currentSavingsController;
  late final TextEditingController _monthlyContributionController;
  late final TextEditingController _annualIncreaseController;
  late final TextEditingController _expectedReturnController;
  late final TextEditingController _inflationController;
  late final TextEditingController _withdrawalRateController;
  late final List<TextEditingController> _scenarioRateControllers;

  bool _advancedExpanded = false;
  Map<String, String> _fieldErrors = const {};
  Map<int, String> _scenarioErrors = const {};
  RetirementProjectionResult? _result;

  @override
  void initState() {
    super.initState();
    _currentAgeController = TextEditingController();
    _retirementAgeController = TextEditingController();
    _currentSavingsController = TextEditingController();
    _monthlyContributionController = TextEditingController();
    _annualIncreaseController = TextEditingController();
    _expectedReturnController = TextEditingController();
    _inflationController = TextEditingController();
    _withdrawalRateController = TextEditingController();
    _scenarioRateControllers = [
      TextEditingController(),
      TextEditingController(),
      TextEditingController(),
    ];
    _applyDefaultValuesAndCalculate(notify: false);
  }

  @override
  void dispose() {
    _currentAgeController.dispose();
    _retirementAgeController.dispose();
    _currentSavingsController.dispose();
    _monthlyContributionController.dispose();
    _annualIncreaseController.dispose();
    _expectedReturnController.dispose();
    _inflationController.dispose();
    _withdrawalRateController.dispose();
    for (final c in _scenarioRateControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _applyDefaultValuesAndCalculate({bool notify = true}) {
    _currentAgeController.text = '${RetirementPlannerInputs.defaultCurrentAge}';
    _retirementAgeController.text =
        '${RetirementPlannerInputs.defaultRetirementAge}';
    _currentSavingsController.text = '0';
    _monthlyContributionController.text = '5000';
    _annualIncreaseController.text = '0';
    _expectedReturnController.text = '10';
    _inflationController.text = '6';
    _withdrawalRateController.text = '4';

    _scenarioRateControllers[0].text = '6';
    _scenarioRateControllers[1].text = '10';
    _scenarioRateControllers[2].text = '12';

    const defaults = RetirementPlannerInputs();
    final computed = RetirementCalculator.evaluate(defaults);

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

  void _recalculateFromFields({bool scrollToResults = false}) {
    final outcome = RetirementCalculator.validateRawInputs(
      currentAgeRaw: _currentAgeController.text,
      retirementAgeRaw: _retirementAgeController.text,
      currentSavingsRaw: _currentSavingsController.text,
      monthlyContributionRaw: _monthlyContributionController.text,
      annualIncreaseRaw: _annualIncreaseController.text,
      expectedReturnRaw: _expectedReturnController.text,
      inflationRaw: _inflationController.text,
      withdrawalRateRaw: _withdrawalRateController.text,
    );

    final scenarioOutcome = RetirementCalculator.validateScenarioRates(
      _scenarioRateControllers.map((c) => c.text).toList(),
    );

    if (!outcome.isValid) {
      setState(() {
        _fieldErrors = outcome.fieldErrors;
        _scenarioErrors = scenarioOutcome.isValid
            ? const {}
            : scenarioOutcome.errors;
        // Clear stale results whenever inputs become incomplete or invalid
        _result = null;
      });
      return;
    }

    final validScenarioRates = scenarioOutcome.isValid
        ? scenarioOutcome.validatedRates
        : const <double>[];

    final computed = RetirementCalculator.evaluate(
      outcome.validatedInputs!,
      scenarioRates: validScenarioRates,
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

  void _onPrimaryFieldChanged(String clearedKey) {
    setState(() {
      if (_fieldErrors.containsKey(clearedKey)) {
        _fieldErrors = Map<String, String>.from(_fieldErrors)
          ..remove(clearedKey);
      }
    });
    _recalculateFromFields();
  }

  void _onScenarioRateChanged(int index) {
    setState(() {
      if (_scenarioErrors.containsKey(index)) {
        _scenarioErrors = Map<int, String>.from(_scenarioErrors)..remove(index);
      }
    });
    _recalculateFromFields();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 720;
    final isDesktopSplit = screenWidth >= 1040;
    final pad = isMobile ? 16.0 : 28.0;

    return Scaffold(
      backgroundColor: RetirementPlannerTheme.mainCanvas,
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
                  Expanded(flex: 44, child: _buildInputsColumn(isMobile)),
                  const SizedBox(width: 20),
                  Expanded(flex: 56, child: _buildResultsColumn(isMobile)),
                ],
              )
            else ...[
              _buildInputsColumn(isMobile),
              const SizedBox(height: 18),
              _buildResultsColumn(isMobile),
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
          colors: [RetirementPlannerTheme.deepNavy, Color(0xFF143832)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: RetirementPlannerTheme.deepNavy.withValues(alpha: 0.14),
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
                  color: RetirementPlannerTheme.brightGreen.withValues(
                    alpha: 0.16,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: RetirementPlannerTheme.brightGreen.withValues(
                      alpha: 0.4,
                    ),
                  ),
                ),
                child: const Center(
                  child: Icon(
                    LucideIcons.landmark,
                    size: 22,
                    color: RetirementPlannerTheme.brightGreen,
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
                            color: RetirementPlannerTheme.brightGreen,
                          ),
                          SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              'LONG-TERM WEALTH PROJECTION · LOCAL ONLY',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                color: RetirementPlannerTheme.brightGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Retirement & Future Wealth Planner',
                      style: TextStyle(
                        fontSize: isMobile ? 21 : 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Plan your retirement, estimate your future wealth, and understand how inflation may affect your savings.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: Color(0xFFE2E8F0),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Adjust age horizon, SIP contributions, annual step-ups, and return assumptions locally without touching live accounts.',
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
                onPressed: () => _applyDefaultValuesAndCalculate(),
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
                onPressed: () => _recalculateFromFields(scrollToResults: true),
                icon: const Icon(LucideIcons.refreshCw, size: 15),
                label: const Text(
                  'Calculate / Update Projection',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: RetirementPlannerTheme.brightGreen,
                  foregroundColor: RetirementPlannerTheme.deepNavy,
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

  Widget _buildInputsColumn(bool isMobile) {
    return RetirementInputPanel(
      currentAgeController: _currentAgeController,
      retirementAgeController: _retirementAgeController,
      currentSavingsController: _currentSavingsController,
      monthlyContributionController: _monthlyContributionController,
      annualIncreaseController: _annualIncreaseController,
      expectedReturnController: _expectedReturnController,
      inflationController: _inflationController,
      withdrawalRateController: _withdrawalRateController,
      advancedExpanded: _advancedExpanded,
      onToggleAdvanced: () =>
          setState(() => _advancedExpanded = !_advancedExpanded),
      fieldErrors: _fieldErrors,
      onFieldChanged: _onPrimaryFieldChanged,
      onCalculate: () => _recalculateFromFields(scrollToResults: true),
      onReset: () => _applyDefaultValuesAndCalculate(),
      isMobile: isMobile,
    );
  }

  Widget _buildResultsColumn(bool isMobile) {
    final res = _result;
    return Column(
      key: _resultsAnchorKey,
      children: [
        if (res == null)
          _buildValidationBlockedCard(isMobile)
        else ...[
          RetirementSummaryCards(result: res),
          const SizedBox(height: 14),
          RetirementProjectionChart(result: res, isMobile: isMobile),
          const SizedBox(height: 14),
          InvestmentBreakdownChart(result: res, isMobile: isMobile),
          const SizedBox(height: 14),
          InflationImpactChart(result: res, isMobile: isMobile),
          const SizedBox(height: 14),
          ScenarioComparisonSection(
            rateControllers: _scenarioRateControllers,
            scenarioErrors: _scenarioErrors,
            scenarios: res.scenarios,
            onRateChanged: _onScenarioRateChanged,
            isMobile: isMobile,
          ),
          const SizedBox(height: 14),
          RetirementProjectionTable(result: res, isMobile: isMobile),
        ],
      ],
    );
  }

  Widget _buildValidationBlockedCard(bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 28),
      decoration: RetirementPlannerTheme.cardDecoration(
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
            'Fix highlighted planning inputs to update projection',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: RetirementPlannerTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Previous projection values are hidden to avoid showing stale results from incomplete or out-of-range inputs.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: RetirementPlannerTheme.textSecondary,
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
        border: Border.all(color: RetirementPlannerTheme.border),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            LucideIcons.shieldAlert,
            size: 16,
            color: RetirementPlannerTheme.textSecondary,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'These projections are estimates based on the assumptions entered. Actual investment returns, inflation, taxes, fees, and market conditions may vary. This calculator is for educational and planning purposes only and does not guarantee future returns or provide financial advice.',
              style: TextStyle(
                fontSize: 11.5,
                color: RetirementPlannerTheme.textSecondary,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
