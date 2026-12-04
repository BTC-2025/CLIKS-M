import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExpenseRecord {
  final String id;
  final String description;
  final double amount;
  final String category;
  final DateTime date;
  final String paymentMode;
  final String? notes;

  const ExpenseRecord({
    required this.id,
    required this.description,
    required this.amount,
    required this.category,
    required this.date,
    required this.paymentMode,
    this.notes,
  });

  ExpenseRecord copyWith({
    String? id,
    String? description,
    double? amount,
    String? category,
    DateTime? date,
    String? paymentMode,
    String? notes,
  }) {
    return ExpenseRecord(
      id: id ?? this.id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      paymentMode: paymentMode ?? this.paymentMode,
      notes: notes ?? this.notes,
    );
  }
}

class ExpenseEntriesNotifier extends StateNotifier<List<ExpenseRecord>> {
  ExpenseEntriesNotifier() : super([]);

  void addRecord(ExpenseRecord record) {
    state = [record, ...state];
  }

  void removeRecord(String id) {
    state = state.where((item) => item.id != id).toList();
  }

  void clear() {
    state = [];
  }
}

final expenseEntriesProvider =
    StateNotifierProvider<ExpenseEntriesNotifier, List<ExpenseRecord>>((ref) {
      return ExpenseEntriesNotifier();
    });
