import 'package:butceson/domain/services/budget_calculator.dart';
import 'package:butceson/data/models/budget_model.dart';
import 'package:butceson/data/models/transaction_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Budget progress calculates percent and remaining', () {
    final now = DateTime(2026, 3, 10);
    final budget = BudgetModel(
      id: 'b1',
      month: '2026-03',
      categoryId: 'market',
      limitAmount: 1000,
      createdAt: DateTime(2026, 3, 1),
      updatedAt: DateTime(2026, 3, 1),
    );

    final tx = [
      TransactionModel(
        id: 't1',
        type: TransactionType.expense,
        amount: 250,
        date: DateTime(2026, 3, 2),
        categoryId: 'market',
        accountId: 'a1',
        toAccountId: null,
        note: null,
        tags: const [],
        createdAt: DateTime(2026, 3, 2),
        updatedAt: DateTime(2026, 3, 2),
      ),
      TransactionModel(
        id: 't2',
        type: TransactionType.expense,
        amount: 100,
        date: DateTime(2026, 3, 3),
        categoryId: 'market',
        accountId: 'a1',
        toAccountId: null,
        note: null,
        tags: const [],
        createdAt: DateTime(2026, 3, 3),
        updatedAt: DateTime(2026, 3, 3),
      ),
    ];

    final p =
        BudgetCalculator.progress(budget: budget, transactions: tx, now: now);
    expect(p.spent, 350);
    expect(p.remaining, 650);
    expect(p.percent, closeTo(0.35, 0.0001));
  });
}
