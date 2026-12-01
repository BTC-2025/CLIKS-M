import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../logic/financial_simulator_calculator.dart';

/// Dedicated read-only Financial Simulator page inside the Payments module.
///
/// All financial baselines and purchase inputs remain isolated in local memory,
/// never touching backend APIs, transaction history, or real account balances.
class FinancialSimulatorPage extends StatefulWidget {
  const FinancialSimulatorPage({super.key});

  @override
  State<FinancialSimulatorPage> createState() => _FinancialSimulatorPageState();
}

class _FinancialSimulatorPageState extends State<FinancialSimulatorPage> {
  // Design tokens (Section 6: Forest Green + Emerald Fintech Planning UI)
  static const Color _forestGreen = Color(0xFF07543F);
  static const Color _emerald = Color(0xFF087F5B);
  static const Color _brightGreen = Color(0xFF10B981);
  static const Color _mintBg = Color(0xFFE7F8EF);
  static const Color _mainCanvas = Color(0xFFF4F7F8);
  static const Color _cardBg = Color(0xFFFFFFFF);
  static const Color _textPrimary = Color(0xFF172033);
  static const Color _textSecondary = Color(0xFF64748B);
  static const Color _border = Color(0xFFE2E8F0);
  static const Color _success = Color(0xFF059669);
  static const Color _warning = Color(0xFFD97706);
  static const Color _danger = Color(0xFFDC2626);
  static const Color _info = Color(0xFF2563EB);

  final GlobalKey _resultsSectionKey = GlobalKey();

  // Controllers (start completely blank — zero fabricated data)
  final TextEditingController _purchaseNameController = TextEditingController();
  final TextEditingController _purchaseAmountController =
      TextEditingController();
  final TextEditingController _downPaymentController = TextEditingController();
  final TextEditingController _interestRateController = TextEditingController();
  final TextEditingController _tenureController = TextEditingController();

  final TextEditingController _liquidBalanceController =
      TextEditingController();
  final TextEditingController _expectedIncomeController =
      TextEditingController();
  final TextEditingController _upcomingBillsController =
      TextEditingController();
  final TextEditingController _existingEmiController = TextEditingController();
  final TextEditingController _plannedSavingsController =
      TextEditingController();
  final TextEditingController _emergencyReserveController =
      TextEditingController();

  SimulatorPaymentMode _paymentMode = SimulatorPaymentMode.cash;
  bool _baselineExpanded = true;
  bool _howItWorksExpanded = false;
  bool _inputsChangedSinceRun = false;

  Map<String, String> _fieldErrors = const {};
  FinancialSimulatorResult? _result;

  @override
  void dispose() {
    _purchaseNameController.dispose();
    _purchaseAmountController.dispose();
    _downPaymentController.dispose();
    _interestRateController.dispose();
    _tenureController.dispose();
    _liquidBalanceController.dispose();
    _expectedIncomeController.dispose();
    _upcomingBillsController.dispose();
    _existingEmiController.dispose();
    _plannedSavingsController.dispose();
    _emergencyReserveController.dispose();
    super.dispose();
  }

  void _onInputChanged([String? clearedErrorKey]) {
    setState(() {
      if (_result != null) {
        _result = null;
        _inputsChangedSinceRun = true;
      }
      if (clearedErrorKey != null &&
          _fieldErrors.containsKey(clearedErrorKey)) {
        final nextErrors = Map<String, String>.from(_fieldErrors)
          ..remove(clearedErrorKey);
        _fieldErrors = nextErrors;
      }
    });
  }

  void _switchPaymentMode(SimulatorPaymentMode mode) {
    if (_paymentMode == mode) return;
    setState(() {
      _paymentMode = mode;
      if (_result != null) {
        _result = null;
        _inputsChangedSinceRun = true;
      }
      if (mode == SimulatorPaymentMode.cash) {
        final nextErrors = Map<String, String>.from(_fieldErrors)
          ..remove('downPayment')
          ..remove('annualInterestRate')
          ..remove('emiTenure');
        _fieldErrors = nextErrors;
      }
    });
  }

  void _runSimulation() {
    final outcome = FinancialSimulatorCalculator.validateRawInputs(
      purchaseNameRaw: _purchaseNameController.text,
      purchaseAmountRaw: _purchaseAmountController.text,
      paymentMode: _paymentMode,
      downPaymentRaw: _downPaymentController.text,
      annualInterestRateRaw: _interestRateController.text,
      emiTenureRaw: _tenureController.text,
      availableLiquidBalanceRaw: _liquidBalanceController.text,
      expectedIncomeRaw: _expectedIncomeController.text,
      upcomingBillsRaw: _upcomingBillsController.text,
      existingEmiRaw: _existingEmiController.text,
      plannedSavingsRaw: _plannedSavingsController.text,
      emergencyReserveRaw: _emergencyReserveController.text,
    );

    if (!outcome.isValid) {
      setState(() {
        _fieldErrors = outcome.fieldErrors;
        _result = null;
        if (outcome.fieldErrors.keys.any(
          (k) => const {
            'availableLiquidBalance',
            'expectedIncome',
            'upcomingBills',
            'existingEmi',
            'plannedSavings',
            'emergencyReserve',
          }.contains(k),
        )) {
          _baselineExpanded = true;
        }
      });
      return;
    }

    final computed = FinancialSimulatorCalculator.evaluate(
      outcome.validatedInput!,
    );
    setState(() {
      _fieldErrors = const {};
      _result = computed;
      _inputsChangedSinceRun = false;
    });

    final targetCtx = _resultsSectionKey.currentContext;
    if (targetCtx != null) {
      Scrollable.ensureVisible(
        targetCtx,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    }
  }

  void _resetSimulation() {
    setState(() {
      _purchaseNameController.clear();
      _purchaseAmountController.clear();
      _downPaymentController.clear();
      _interestRateController.clear();
      _tenureController.clear();
      _liquidBalanceController.clear();
      _expectedIncomeController.clear();
      _upcomingBillsController.clear();
      _existingEmiController.clear();
      _plannedSavingsController.clear();
      _emergencyReserveController.clear();

      _paymentMode = SimulatorPaymentMode.cash;
      _fieldErrors = const {};
      _result = null;
      _inputsChangedSinceRun = false;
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
            _buildPageHeader(screenWidth, isMobile),
            const SizedBox(height: 22),
            if (isDesktopSplit)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 42,
                    child: _buildScenarioParametersCard(isMobile),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 58,
                    child: _buildProjectedImpactSection(screenWidth, isMobile),
                  ),
                ],
              )
            else ...[
              _buildScenarioParametersCard(isMobile),
              const SizedBox(height: 20),
              _buildProjectedImpactSection(screenWidth, isMobile),
            ],
            const SizedBox(height: 22),
            _buildHowCliksCalculatesCard(isMobile),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Page Header & Read-Only Simulation Badge
  // ---------------------------------------------------------------------------
  Widget _buildPageHeader(double screenWidth, bool isMobile) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 18 : 24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_forestGreen, _emerald],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: _forestGreen.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                child: const Icon(
                  LucideIcons.calculator,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              Text(
                'Financial Simulator',
                style: TextStyle(
                  fontSize: isMobile ? 24 : 30,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.6,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _mintBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      LucideIcons.shieldCheck,
                      size: 13,
                      color: _forestGreen,
                    ),
                    SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        'SIMULATION ONLY – NO REAL TRANSACTIONS',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: _forestGreen,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Explore how purchases, loans and financial decisions could affect your available money, monthly cash flow and savings.',
            style: TextStyle(
              fontSize: isMobile ? 13 : 14.5,
              color: Colors.white.withValues(alpha: 0.9),
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. LEFT PANEL: Scenario Parameters
  // ---------------------------------------------------------------------------
  Widget _buildScenarioParametersCard(bool isMobile) {
    final purchaseAmt =
        FinancialSimulatorCalculator.parseStrictNonNegativeNumber(
          _purchaseAmountController.text,
        );
    final downAmt =
        FinancialSimulatorCalculator.parseStrictNonNegativeNumber(
          _downPaymentController.text.trim().isEmpty
              ? '0'
              : _downPaymentController.text,
        ) ??
        0.0;
    final double? previewFinancedPrincipal =
        (purchaseAmt != null && purchaseAmt >= downAmt)
        ? (purchaseAmt - downAmt)
        : null;

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      decoration: _whiteCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(LucideIcons.slidersHorizontal, size: 18, color: _emerald),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Scenario Parameters',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: _textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Enter the purchase details and your personal 30-day assumptions.',
            style: TextStyle(fontSize: 12.5, color: _textSecondary),
          ),
          const SizedBox(height: 18),

          // 8.1 Purchase Information
          const Text(
            'Purchase Information',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: _forestGreen,
            ),
          ),
          const SizedBox(height: 10),
          _buildInputField(
            fieldKey: 'purchaseName',
            label: 'Purchase Name *',
            controller: _purchaseNameController,
            hint: 'e.g. Workstation Laptop, Car, Bike',
            maxLength: 80,
          ),
          const SizedBox(height: 12),
          _buildInputField(
            fieldKey: 'purchaseAmount',
            label: 'Purchase Amount (₹) *',
            controller: _purchaseAmountController,
            hint: 'Enter purchase amount',
            numeric: true,
            allowDecimal: true,
          ),
          const SizedBox(height: 16),

          // 8.2 Payment Method Selector
          const Text(
            'Payment Method',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: _mainCanvas,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _border),
            ),
            child: Row(
              children: [
                _buildPaymentTab(
                  label: 'Cash',
                  icon: LucideIcons.banknote,
                  selected: _paymentMode == SimulatorPaymentMode.cash,
                  onTap: () => _switchPaymentMode(SimulatorPaymentMode.cash),
                ),
                _buildPaymentTab(
                  label: 'EMI',
                  icon: LucideIcons.calendarClock,
                  selected: _paymentMode == SimulatorPaymentMode.emi,
                  onTap: () => _switchPaymentMode(SimulatorPaymentMode.emi),
                ),
              ],
            ),
          ),

          if (_paymentMode == SimulatorPaymentMode.emi) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _mintBg.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _brightGreen.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'EMI & Financing Details',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: _forestGreen,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildInputField(
                    fieldKey: 'downPayment',
                    label: 'Down Payment (₹)',
                    controller: _downPaymentController,
                    hint: '0',
                    numeric: true,
                    allowDecimal: true,
                    tooltip:
                        'Upfront amount paid at purchase; financed principal = purchase price minus down payment.',
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Flexible(
                          child: Text(
                            'Loan / Financed Amount',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          previewFinancedPrincipal != null
                              ? FinancialSimulatorCalculator.formatInr(
                                  previewFinancedPrincipal,
                                )
                              : '—',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: _forestGreen,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildInputField(
                          fieldKey: 'annualInterestRate',
                          label: 'Annual Interest Rate (%) *',
                          controller: _interestRateController,
                          hint: 'e.g. 12',
                          numeric: true,
                          allowDecimal: true,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildInputField(
                          fieldKey: 'emiTenure',
                          label: 'EMI Tenure (Months) *',
                          controller: _tenureController,
                          hint: 'e.g. 12',
                          numeric: true,
                          allowDecimal: false,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [6, 12, 18, 24, 36].map((m) {
                      final isChosen = _tenureController.text.trim() == '$m';
                      return InkWell(
                        onTap: () {
                          _tenureController.text = '$m';
                          _onInputChanged('emiTenure');
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isChosen ? _forestGreen : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isChosen ? _forestGreen : _border,
                            ),
                          ),
                          child: Text(
                            '$m mo',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isChosen ? Colors.white : _textSecondary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 18),
          const Divider(height: 1, color: _border),
          const SizedBox(height: 12),

          // 9. Financial Baseline Inputs (Grouped & Collapsible)
          InkWell(
            onTap: () => setState(() => _baselineExpanded = !_baselineExpanded),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Financial Baseline Inputs',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: _textPrimary,
                          ),
                        ),
                        Text(
                          'All values entered manually (enter 0 where none applies)',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: _textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _baselineExpanded
                        ? LucideIcons.chevronUp
                        : LucideIcons.chevronDown,
                    size: 18,
                    color: _forestGreen,
                  ),
                ],
              ),
            ),
          ),

          if (_baselineExpanded) ...[
            const SizedBox(height: 12),
            _buildInputField(
              fieldKey: 'availableLiquidBalance',
              label: 'Available Liquid Balance (₹) *',
              controller: _liquidBalanceController,
              hint: 'Spendable cash or bank amount',
              numeric: true,
              allowDecimal: true,
              tooltip: 'Spendable cash or bank amount available today.',
            ),
            const SizedBox(height: 10),
            _buildInputField(
              fieldKey: 'expectedIncome',
              label: 'Expected Confirmed Income – Next 30 Days (₹) *',
              controller: _expectedIncomeController,
              hint: 'Salary or confirmed income expected within 30 days',
              numeric: true,
              allowDecimal: true,
              tooltip:
                  'Salary or other confirmed income expected within 30 days.',
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildInputField(
                    fieldKey: 'upcomingBills',
                    label: 'Upcoming Bills (30D) *',
                    controller: _upcomingBillsController,
                    hint: 'Rent, utilities, commitments',
                    numeric: true,
                    allowDecimal: true,
                    tooltip:
                        'Rent, utilities and other scheduled commitments due within 30 days.',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildInputField(
                    fieldKey: 'existingEmi',
                    label: 'Existing EMIs (30D) *',
                    controller: _existingEmiController,
                    hint: 'Existing repayments',
                    numeric: true,
                    allowDecimal: true,
                    tooltip: 'Existing EMI repayments due within 30 days.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildInputField(
                    fieldKey: 'plannedSavings',
                    label: 'Planned Savings (30D) *',
                    controller: _plannedSavingsController,
                    hint: 'Savings to preserve',
                    numeric: true,
                    allowDecimal: true,
                    tooltip:
                        'Savings you intend to set aside over the next 30 days.',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildInputField(
                    fieldKey: 'emergencyReserve',
                    label: 'Emergency Reserve (₹) *',
                    controller: _emergencyReserveController,
                    hint: 'Protected buffer',
                    numeric: true,
                    allowDecimal: true,
                    tooltip: 'Protected amount you do not want to spend.',
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 20),

          // 16. Controls: Run Simulation + Reset
          Row(
            children: [
              Expanded(
                flex: 3,
                child: ElevatedButton.icon(
                  onPressed: _runSimulation,
                  icon: const Icon(LucideIcons.play, size: 15),
                  label: const Text(
                    'Run Simulation',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _emerald,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: _resetSimulation,
                  icon: const Icon(LucideIcons.rotateCcw, size: 15),
                  label: const Text(
                    'Reset',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _textPrimary,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: _border),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentTab({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? _forestGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected ? Colors.white : _textSecondary,
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : _textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String fieldKey,
    required String label,
    required TextEditingController controller,
    required String hint,
    bool numeric = false,
    bool allowDecimal = false,
    int? maxLength,
    String? tooltip,
  }) {
    final error = _fieldErrors[fieldKey];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _textSecondary,
                ),
              ),
            ),
            if (tooltip != null)
              Tooltip(
                message: tooltip,
                child: const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(
                    LucideIcons.helpCircle,
                    size: 13.5,
                    color: _textSecondary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          onChanged: (_) => _onInputChanged(fieldKey),
          maxLength: maxLength,
          keyboardType: numeric
              ? TextInputType.numberWithOptions(decimal: allowDecimal)
              : TextInputType.text,
          inputFormatters: numeric
              ? [
                  FilteringTextInputFormatter.allow(
                    RegExp(allowDecimal ? r'[0-9.,]' : r'[0-9,]'),
                  ),
                ]
              : null,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: _textPrimary,
          ),
          decoration: InputDecoration(
            counterText: '',
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 12,
              color: Color(0xFF94A3B8),
              fontWeight: FontWeight.w400,
            ),
            errorText: error,
            errorMaxLines: 2,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 11,
            ),
            filled: true,
            fillColor: const Color(0xFFF9FBFB),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _emerald, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _danger, width: 1.2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _danger, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 3. RIGHT PANEL: Projected Impact Comparison
  // ---------------------------------------------------------------------------
  Widget _buildProjectedImpactSection(double screenWidth, bool isMobile) {
    final result = _result;

    return Container(
      key: _resultsSectionKey,
      padding: EdgeInsets.all(isMobile ? 16 : 22),
      decoration: _whiteCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              const Icon(LucideIcons.trendingUp, size: 18, color: _emerald),
              const Text(
                'Projected Impact Comparison',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: _textPrimary,
                ),
              ),
              if (result != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _mintBg,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${result.input.purchaseName} · ${result.input.paymentMode == SimulatorPaymentMode.cash ? 'Cash' : 'EMI'}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _forestGreen,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          if (result == null)
            _buildEmptyImpactState()
          else
            _buildCalculatedResultsView(result, screenWidth, isMobile),
        ],
      ),
    );
  }

  Widget _buildEmptyImpactState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 34),
      decoration: BoxDecoration(
        color: _mainCanvas,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: _mintBg,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: _brightGreen.withValues(alpha: 0.35)),
            ),
            child: const Center(
              child: Icon(LucideIcons.lineChart, size: 24, color: _forestGreen),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Enter your financial details and purchase scenario to calculate the potential impact.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: _textPrimary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _inputsChangedSinceRun
                ? 'Inputs changed since your last run. Press Run Simulation to compute updated projections.'
                : 'Fill in Scenario Parameters and Financial Baseline Inputs, then tap Run Simulation.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: _inputsChangedSinceRun ? _warning : _textSecondary,
              fontWeight: _inputsChangedSinceRun
                  ? FontWeight.w600
                  : FontWeight.w400,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalculatedResultsView(
    FinancialSimulatorResult result,
    double screenWidth,
    bool isMobile,
  ) {
    final isEmi = result.input.paymentMode == SimulatorPaymentMode.emi;
    final hasShortfall = result.rawSafeSpendingCapacity < 0;

    final card1 = _ResultKpiCard(
      title: 'Safe Spending Capacity',
      value: FinancialSimulatorCalculator.formatInr(
        result.safeSpendingCapacity,
      ),
      accentColor: hasShortfall ? _danger : _success,
      icon: LucideIcons.shieldCheck,
      subtitle: hasShortfall
          ? 'Baseline shortfall of ${FinancialSimulatorCalculator.formatInr(result.rawSafeSpendingCapacity.abs())} below ${FinancialSimulatorCalculator.formatInr(result.input.emergencyReserve)} reserve'
          : 'Protects ${FinancialSimulatorCalculator.formatInr(result.input.emergencyReserve)} emergency reserve',
      badgeText: hasShortfall ? 'Shortfall' : 'Reserve Protected',
      badgeColor: hasShortfall ? _danger : _success,
    );

    final card2 = _ResultKpiCard(
      title: 'Projected Balance',
      value: FinancialSimulatorCalculator.formatInr(
        result.projectedBalanceAfterUpfront,
      ),
      accentColor: result.producesNegativeProjectedBalance
          ? _danger
          : (result.breachesEmergencyReserve ? _warning : _emerald),
      icon: LucideIcons.wallet,
      subtitle: isEmi
          ? 'Remaining liquid funds after ${FinancialSimulatorCalculator.formatInr(result.input.downPayment)} down payment'
          : 'Remaining liquid funds after full cash payment',
      badgeText: result.producesNegativeProjectedBalance
          ? 'Deficit'
          : (result.breachesEmergencyReserve ? 'Below Reserve' : 'Positive'),
      badgeColor: result.producesNegativeProjectedBalance
          ? _danger
          : (result.breachesEmergencyReserve ? _warning : _success),
    );

    final card3 = _ResultKpiCard(
      title: 'Remaining Spending Capacity',
      value: FinancialSimulatorCalculator.formatInr(
        result.remainingSafeSpendingCapacity,
      ),
      accentColor: result.exceedsSafeSpendingCapacity ? _warning : _success,
      icon: LucideIcons.gauge,
      subtitle: result.exceedsSafeSpendingCapacity
          ? 'Exceeds safe-spending capacity by ${FinancialSimulatorCalculator.formatInr(result.remainingSafeSpendingCapacity.abs())}'
          : 'Spendable headroom after proposed upfront outlay',
      badgeText: result.exceedsSafeSpendingCapacity
          ? 'Over Capacity'
          : 'Within Limit',
      badgeColor: result.exceedsSafeSpendingCapacity ? _warning : _success,
    );

    final card4 = _ResultKpiCard(
      title: 'Monthly Cash Flow',
      value: FinancialSimulatorCalculator.formatInr(
        isEmi
            ? result.monthlyCashFlowAfterNewEmi
            : result.monthlyCashFlowBeforeNewEmi,
        showPositiveSign: true,
      ),
      accentColor:
          (isEmi
              ? result.producesNegativeMonthlyCashFlow
              : result.monthlyCashFlowBeforeNewEmi < 0)
          ? _danger
          : _info,
      icon: LucideIcons.activity,
      subtitle: isEmi
          ? 'Before new EMI: ${FinancialSimulatorCalculator.formatInr(result.monthlyCashFlowBeforeNewEmi)}/mo'
          : 'Estimated 30-day surplus after bills, EMIs & savings',
      badgeText:
          (isEmi
              ? result.producesNegativeMonthlyCashFlow
              : result.monthlyCashFlowBeforeNewEmi < 0)
          ? 'Negative Flow'
          : 'Surplus',
      badgeColor:
          (isEmi
              ? result.producesNegativeMonthlyCashFlow
              : result.monthlyCashFlowBeforeNewEmi < 0)
          ? _danger
          : _info,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 4 Core Result Cards
        if (isMobile) ...[
          card1,
          const SizedBox(height: 12),
          card2,
          const SizedBox(height: 12),
          card3,
          const SizedBox(height: 12),
          card4,
        ] else ...[
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: card1),
                const SizedBox(width: 12),
                Expanded(child: card2),
              ],
            ),
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: card3),
                const SizedBox(width: 12),
                Expanded(child: card4),
              ],
            ),
          ),
        ],

        // EMI-only breakdown card (NEVER shown in Cash mode)
        if (isEmi) ...[
          const SizedBox(height: 16),
          _buildEmiBreakdownCard(result),
        ],

        // 12. Visual Scenario Comparison
        const SizedBox(height: 16),
        _buildComparisonVisualCard(result),

        // 13. Trade-off Analysis
        const SizedBox(height: 16),
        _buildTradeOffCard(result),
      ],
    );
  }

  Widget _buildEmiBreakdownCard(FinancialSimulatorResult result) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_forestGreen, Color(0xFF0A4736)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(LucideIcons.calendarClock, size: 16, color: _brightGreen),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'EMI Repayment Summary',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _EmiStatPill(
                label: 'Monthly EMI',
                value: FinancialSimulatorCalculator.formatInr(
                  result.monthlyEmi ?? 0,
                ),
                highlight: true,
              ),
              _EmiStatPill(
                label: 'Total Repayment',
                value: FinancialSimulatorCalculator.formatInr(
                  result.totalInstalments ?? 0,
                ),
              ),
              _EmiStatPill(
                label: 'Estimated Interest',
                value: FinancialSimulatorCalculator.formatInr(
                  result.estimatedInterest ?? 0,
                ),
              ),
              _EmiStatPill(
                label: 'Financed Principal',
                value: FinancialSimulatorCalculator.formatInr(
                  result.financedPrincipal ?? 0,
                ),
              ),
              _EmiStatPill(
                label: 'Total Purchase Cost',
                value: FinancialSimulatorCalculator.formatInr(
                  result.totalPurchaseCost,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Excludes lender processing fees, insurance, GST, or foreclosure charges unless added manually.',
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withValues(alpha: 0.78),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonVisualCard(FinancialSimulatorResult result) {
    final isEmi = result.input.paymentMode == SimulatorPaymentMode.emi;
    final purchaseAmt = result.input.purchaseAmount;
    final safeCap = result.safeSpendingCapacity;
    final maxCashScale = math.max(1.0, math.max(purchaseAmt, safeCap));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _mainCanvas,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Visual Comparison',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: _textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (!isEmi) ...[
            _ComparisonProgressBar(
              label: 'Safe Spending Capacity',
              amountText: FinancialSimulatorCalculator.formatInr(safeCap),
              fraction: (safeCap / maxCashScale).clamp(0.0, 1.0),
              color: _success,
            ),
            const SizedBox(height: 10),
            _ComparisonProgressBar(
              label: 'Proposed Cash Purchase',
              amountText: FinancialSimulatorCalculator.formatInr(purchaseAmt),
              fraction: (purchaseAmt / maxCashScale).clamp(0.0, 1.0),
              color: result.exceedsSafeSpendingCapacity ? _danger : _info,
            ),
            if (result.exceedsSafeSpendingCapacity) ...[
              const SizedBox(height: 8),
              Text(
                'Amount exceeding safe spending capacity: ${FinancialSimulatorCalculator.formatInr(purchaseAmt - safeCap)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _danger,
                ),
              ),
            ],
          ] else ...[
            // EMI Split Bar: Down Payment vs Financed Principal + Interest
            _ComparisonProgressBar(
              label: 'Down Payment',
              amountText: FinancialSimulatorCalculator.formatInr(
                result.input.downPayment,
              ),
              fraction: purchaseAmt > 0
                  ? (result.input.downPayment / purchaseAmt).clamp(0.0, 1.0)
                  : 0.0,
              color: _emerald,
            ),
            const SizedBox(height: 10),
            _ComparisonProgressBar(
              label: 'Financed Principal',
              amountText: FinancialSimulatorCalculator.formatInr(
                result.financedPrincipal ?? 0,
              ),
              fraction: purchaseAmt > 0
                  ? ((result.financedPrincipal ?? 0) / purchaseAmt).clamp(
                      0.0,
                      1.0,
                    )
                  : 0.0,
              color: _info,
            ),
            const SizedBox(height: 10),
            _ComparisonProgressBar(
              label: 'Estimated Interest Cost',
              amountText: FinancialSimulatorCalculator.formatInr(
                result.estimatedInterest ?? 0,
              ),
              fraction: result.totalPurchaseCost > 0
                  ? ((result.estimatedInterest ?? 0) / result.totalPurchaseCost)
                        .clamp(0.0, 1.0)
                  : 0.0,
              color: _warning,
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, color: _border),
            const SizedBox(height: 10),
            _MonthlySurplusCompareRow(
              beforeSurplus: result.monthlyCashFlowBeforeNewEmi,
              afterSurplus: result.monthlyCashFlowAfterNewEmi,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTradeOffCard(FinancialSimulatorResult result) {
    final isAlert =
        result.producesNegativeProjectedBalance ||
        result.producesNegativeMonthlyCashFlow;
    final isCaution =
        !isAlert &&
        (result.exceedsSafeSpendingCapacity || result.breachesEmergencyReserve);

    final Color accentColor = isAlert
        ? _danger
        : (isCaution ? _warning : _success);
    final Color bgTint = isAlert
        ? const Color(0xFFFEF2F2)
        : (isCaution ? const Color(0xFFFFFBEB) : _mintBg);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgTint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isAlert || isCaution
                    ? LucideIcons.alertTriangle
                    : LucideIcons.checkCircle2,
                size: 17,
                color: accentColor,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Trade-off Analysis',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: _textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            result.tradeOffTitle,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            result.tradeOffSummary,
            style: const TextStyle(
              fontSize: 12.5,
              color: _textPrimary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 8),
          ...result.tradeOffDetails.map(
            (line) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      line,
                      style: const TextStyle(
                        fontSize: 12,
                        color: _textSecondary,
                        height: 1.38,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Note: All results are local estimates based solely on your entered numbers and do not constitute financial advice or lender approval.',
            style: TextStyle(
              fontSize: 11,
              fontStyle: FontStyle.italic,
              color: _textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. Expandable Explanation: How Cliks Calculates Your Results
  // ---------------------------------------------------------------------------
  Widget _buildHowCliksCalculatesCard(bool isMobile) {
    final steps = [
      '1. Available liquid balance is the spendable cash or bank amount you enter.',
      '2. Expected confirmed income over the next 30 days is added.',
      '3. Upcoming bills, existing EMI commitments, and planned savings are deducted.',
      '4. Your emergency reserve is set aside and protected from the spendable pool.',
      '5. Your proposed Cash purchase or EMI down payment is simulated against this buffer.',
      '6. When EMI is chosen, monthly instalments and estimated interest are computed via reducing-balance amortization.',
      '7. Projected remaining balance and monthly cash flow are compared against your entered financial limits.',
    ];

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
            initiallyExpanded: _howItWorksExpanded,
            onExpansionChanged: (v) => setState(() => _howItWorksExpanded = v),
            tilePadding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 22,
              vertical: 6,
            ),
            childrenPadding: EdgeInsets.fromLTRB(
              isMobile ? 16 : 22,
              0,
              isMobile ? 16 : 22,
              18,
            ),
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _mintBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Icon(LucideIcons.info, size: 17, color: _forestGreen),
              ),
            ),
            title: const Text(
              'How Cliks Calculates Your Results',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _textPrimary,
              ),
            ),
            subtitle: const Text(
              'Plain-language summary of local cash and EMI formulas',
              style: TextStyle(fontSize: 12, color: _textSecondary),
            ),
            children: steps
                .map(
                  (step) => Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          LucideIcons.check,
                          size: 14,
                          color: _emerald,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            step,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: _textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ),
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
}

class _ResultKpiCard extends StatelessWidget {
  final String title;
  final String value;
  final Color accentColor;
  final IconData icon;
  final String subtitle;
  final String badgeText;
  final Color badgeColor;

  const _ResultKpiCard({
    required this.title,
    required this.value,
    required this.accentColor,
    required this.icon,
    required this.subtitle,
    required this.badgeText,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 6,
            runSpacing: 4,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Icon(icon, size: 15, color: accentColor),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: badgeColor,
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
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: accentColor,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11.5,
              color: Color(0xFF64748B),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmiStatPill extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _EmiStatPill({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 120),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: highlight ? Colors.white : Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(
          color: highlight
              ? Colors.white
              : Colors.white.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: highlight
                  ? const Color(0xFF64748B)
                  : Colors.white.withValues(alpha: 0.78),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: highlight ? const Color(0xFF07543F) : Colors.white,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonProgressBar extends StatelessWidget {
  final String label;
  final String amountText;
  final double fraction;
  final Color color;

  const _ComparisonProgressBar({
    required this.label,
    required this.amountText,
    required this.fraction,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF172033),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              amountText,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: color,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 8,
            backgroundColor: const Color(0xFFE2E8F0),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _MonthlySurplusCompareRow extends StatelessWidget {
  final double beforeSurplus;
  final double afterSurplus;

  const _MonthlySurplusCompareRow({
    required this.beforeSurplus,
    required this.afterSurplus,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 12,
      runSpacing: 6,
      children: [
        Text(
          'Monthly Surplus Before EMI: ${FinancialSimulatorCalculator.formatInr(beforeSurplus)}',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        Text(
          'After New EMI: ${FinancialSimulatorCalculator.formatInr(afterSurplus)}',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: afterSurplus < 0
                ? const Color(0xFFDC2626)
                : const Color(0xFF059669),
          ),
        ),
      ],
    );
  }
}
