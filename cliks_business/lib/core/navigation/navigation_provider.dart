import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppModule { books, payments, social, profile }

enum AppRoute {
  dashboard,
  profile,
  manageAccount,
  meetup,
  billing,
  simpleBilling,
  people,
  accounting,
  expenses,
  income,
  gst,
  sales,
  customers,
  returns,
  purchase,
  suppliers,
  registerSupplier,
  inventory,
  products,
  stock,
  warehouse,
  hr,
  staff,
  attendance,
  payroll,
  pos,
  reports,
  marketing,
  rewards,
  barcodeGen,
  auditHub,
  fintech,
  subscription,
  settings,
  storage,
  help,
  tradingDocs,
  betaClub,
  wallet,
  transaction,
  segregation,
  referral,
  splitCollect,
  planner,
  newInvoice,
  recordExpense,
  lodgeStaffClaim,
  generateEWayBill,
  generateEInvoice,
  invoiceTemplates,
  newSalesOrder,
  addCustomer,
  newCustomerReturn,
  newSupplierReturn,
  newPO,
  newPurchaseBill,
  purchaseReturn,
  registerProduct,
  adjustStock,
  warehouseTransfer,
  registerWarehouse,
  goodsInwardReceipt,
  interWarehouseTransfer,
  secureAuditExport,
  recordAccountingEntry,
  manualPunchEntry,
  regularizeMissedPunch,
  allocateEmployeeLoan,
  processMonthlyPayroll,
  scheduleReturnReminder,
  track,
  subscriptionVault,
  eventVault,
  debtPayoff,
  goalBuckets,
  documents,
  gratitudeJournal,
  noSpendChallenge,
  cashFlowHeatmap,
  financialSimulator,
  inflationCalculator,
  retirementPlanner,
  portfolioRebalancing,
  sipCalculator,
  personalDocumentVault,
  purchaseDetails,
  staffDetails,
  taxDeductions,
}

class NavigationState {
  final AppModule currentModule;
  final AppRoute currentRoute;

  NavigationState({
    this.currentModule = AppModule.books,
    this.currentRoute = AppRoute.dashboard,
  });

  NavigationState copyWith({AppModule? currentModule, AppRoute? currentRoute}) {
    return NavigationState(
      currentModule: currentModule ?? this.currentModule,
      currentRoute: currentRoute ?? this.currentRoute,
    );
  }
}

class NavigationNotifier extends StateNotifier<NavigationState> {
  NavigationNotifier() : super(NavigationState());

  void setModule(AppModule module) {
    state = state.copyWith(currentModule: module);
  }

  void setRoute(AppRoute route) {
    AppModule module = state.currentModule;
    switch (route) {
      case AppRoute.wallet:
      case AppRoute.transaction:
      case AppRoute.segregation:
      case AppRoute.planner:
      case AppRoute.cashFlowHeatmap:
      case AppRoute.financialSimulator:
      case AppRoute.inflationCalculator:
      case AppRoute.retirementPlanner:
      case AppRoute.portfolioRebalancing:
      case AppRoute.sipCalculator:
      case AppRoute.personalDocumentVault:
        module = AppModule.payments;
        break;
      case AppRoute.meetup:
      case AppRoute.betaClub:
      case AppRoute.rewards:
      case AppRoute.tradingDocs:
        module = AppModule.social;
        break;
      case AppRoute.profile:
      case AppRoute.settings:
      case AppRoute.manageAccount:
      case AppRoute.storage:
        module = AppModule.profile;
        break;
      default:
        if (route == AppRoute.referral &&
            state.currentModule == AppModule.social) {
          module = AppModule.social;
        } else {
          module = AppModule.books;
        }
        break;
    }
    state = state.copyWith(currentRoute: route, currentModule: module);
  }

  void setModuleAndRoute(AppModule module, AppRoute route) {
    state = state.copyWith(currentModule: module, currentRoute: route);
  }
}

final navigationProvider =
    StateNotifierProvider<NavigationNotifier, NavigationState>((ref) {
      return NavigationNotifier();
    });

/// Dedicated split-screen provider for mobile calculator view
final mobileCalculatorSplitScreenProvider = StateProvider<bool>((ref) => false);

/// Controls visibility of the FIN-PRO button in the top navigation bar (defaults to true)
final finProTopButtonVisibleProvider = StateProvider<bool>((ref) => true);
