import 'dart:io';

import 'package:clicks_business_frontend/data/expense_provider.dart';
import 'package:clicks_business_frontend/features/billing/pages/expenses_page.dart';
import 'package:clicks_business_frontend/widgets/modals/add_transaction_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class _SpyHttpOverrides extends HttpOverrides {
  int requests = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    requests++;
    return super.createHttpClient(context);
  }
}

void main() {
  group('ExpensesPage & Add Expense Modal Tests', () {
    Future<void> pumpExpenses(
      WidgetTester tester, {
      required Size size,
      ProviderContainer? container,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const app = MaterialApp(home: ExpensesPage());
      await tester.pumpWidget(
        container == null
            ? const ProviderScope(child: app)
            : UncontrolledProviderScope(container: container, child: app),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'renders header, 3 KPI cards, search/filters, empty table & makes zero HTTP calls',
      (tester) async {
        final spyHttp = _SpyHttpOverrides();
        final prevHttp = HttpOverrides.current;
        HttpOverrides.global = spyHttp;
        addTearDown(() => HttpOverrides.global = prevHttp);

        await pumpExpenses(tester, size: const Size(1440, 900));

        expect(find.text('Expenses'), findsOneWidget);
        expect(
          find.text('Monitor and control your spending habits'),
          findsOneWidget,
        );
        expect(find.text('Add Expense'), findsOneWidget);

        expect(find.text('Total Spend'), findsOneWidget);
        expect(find.text('Updated live'), findsOneWidget);
        expect(find.text('Daily Average'), findsOneWidget);
        expect(find.text('Per day analysis'), findsOneWidget);
        expect(find.text('Total Transactions'), findsOneWidget);
        expect(find.text('Across 0 categories'), findsOneWidget);
        expect(find.text('₹0'), findsNWidgets(2));
        expect(find.text('0'), findsOneWidget);

        expect(find.text('Search expenses...'), findsOneWidget);
        expect(find.text('All categories'), findsOneWidget);
        expect(find.text('All dates'), findsOneWidget);

        expect(find.text('DESCRIPTION'), findsOneWidget);
        expect(find.text('CATEGORY'), findsOneWidget);
        expect(find.text('DATE'), findsOneWidget);
        expect(find.text('METHOD'), findsOneWidget);
        expect(find.text('AMOUNT'), findsOneWidget);
        expect(find.text('ACTION'), findsOneWidget);
        expect(find.text('No expenses found.'), findsOneWidget);
        expect(spyHttp.requests, 0);
      },
    );

    testWidgets(
      'opens Add Expense modal, saves new entry into expenseEntriesProvider & updates KPIs + table',
      (tester) async {
        await pumpExpenses(tester, size: const Size(1440, 900));

        await tester.tap(find.text('Add Expense'));
        await tester.pumpAndSettle();

        expect(find.byType(AddTransactionModal), findsOneWidget);
        expect(find.text('Expense / Paid To Description *'), findsOneWidget);
        expect(find.text('Save Expense Entry'), findsOneWidget);

        final textFields = find.descendant(
          of: find.byType(AddTransactionModal),
          matching: find.byType(TextField),
        );
        await tester.enterText(textFields.at(0), 'Office Coffee & Pantry');
        await tester.enterText(textFields.at(1), '2400');
        await tester.enterText(textFields.at(2), 'INV-881');
        await tester.pumpAndSettle();

        await tester.tap(find.text('Save Expense Entry'));
        await tester.pumpAndSettle();

        expect(find.byType(AddTransactionModal), findsNothing);
        expect(find.text('No expenses found.'), findsNothing);
        expect(find.text('Office Coffee & Pantry'), findsOneWidget);
        expect(find.text('INV-881'), findsOneWidget);
        expect(find.text('Office Rent'), findsOneWidget);
        expect(find.text('UPI'), findsOneWidget);
        expect(find.text('₹2,400'), findsWidgets);
        expect(find.text('Across 1 categories'), findsOneWidget);
      },
    );

    testWidgets(
      'supports search, category/date filters, daily average across days, and delete row',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final today = DateTime.now();
        final threeDaysAgo = today.subtract(const Duration(days: 3));

        container
            .read(expenseEntriesProvider.notifier)
            .addRecord(
              ExpenseRecord(
                id: 'exp-1',
                description: 'Printer Toner Cartridge',
                amount: 3000,
                category: 'Hardware Supplies',
                date: today,
                paymentMode: 'UPI',
                notes: 'HP LaserJet',
              ),
            );
        container
            .read(expenseEntriesProvider.notifier)
            .addRecord(
              ExpenseRecord(
                id: 'exp-2',
                description: 'Airport Cab',
                amount: 1000,
                category: 'Travel',
                date: threeDaysAgo,
                paymentMode: 'Card',
              ),
            );

        await pumpExpenses(
          tester,
          size: const Size(1440, 900),
          container: container,
        );

        // Total = 4,000 across 2 distinct days -> Daily Average = 2,000
        expect(find.text('₹4,000'), findsOneWidget);
        expect(find.text('₹2,000'), findsOneWidget);
        expect(find.text('2'), findsOneWidget);
        expect(find.text('Across 2 categories'), findsOneWidget);

        // Search filter
        await tester.enterText(find.byType(TextField).first, 'Printer');
        await tester.pumpAndSettle();
        expect(find.text('Printer Toner Cartridge'), findsOneWidget);
        expect(find.text('Airport Cab'), findsNothing);

        // Clear search
        await tester.enterText(find.byType(TextField).first, '');
        await tester.pumpAndSettle();
        expect(find.text('Airport Cab'), findsOneWidget);

        // Date filter: Today
        await tester.tap(find.text('All dates'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Today').last);
        await tester.pumpAndSettle();
        expect(find.text('Printer Toner Cartridge'), findsOneWidget);
        expect(find.text('Airport Cab'), findsNothing);

        // Reset date filter & test category filter
        await tester.tap(find.text('Today'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('All dates').last);
        await tester.pumpAndSettle();

        await tester.tap(find.text('All categories'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Travel').last);
        await tester.pumpAndSettle();
        expect(find.text('Airport Cab'), findsOneWidget);
        expect(find.text('Printer Toner Cartridge'), findsNothing);

        // Delete remaining visible item
        await tester.tap(find.byIcon(LucideIcons.trash2).first);
        await tester.pumpAndSettle();
        expect(find.text('No expenses found.'), findsOneWidget);
        expect(container.read(expenseEntriesProvider).length, 1);
      },
    );

    for (final size in const [
      Size(320, 640),
      Size(360, 780),
      Size(768, 1024),
      Size(1440, 900),
    ]) {
      testWidgets(
        'zero overflow at ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
          await pumpExpenses(tester, size: size);
          await tester.ensureVisible(find.text('No expenses found.'));
          await tester.pumpAndSettle();
          expect(find.text('Expenses'), findsOneWidget);
        },
      );
    }
  });
}
