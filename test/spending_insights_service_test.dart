import 'package:akll_bte_tabikim/data/models/budget_model.dart';
import 'package:akll_bte_tabikim/data/models/transaction_model.dart';
import 'package:akll_bte_tabikim/domain/services/spending_insights_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('High risk when 80% budget spent before day 15', () {
    final now = DateTime(2026, 3, 10);
    final budgets = [
      BudgetModel(
        id: 'b1',
        month: '2026-03',
        categoryId: 'market',
        limitAmount: 1000,
        createdAt: DateTime(2026, 3, 1),
        updatedAt: DateTime(2026, 3, 1),
      ),
    ];
    final tx = [
      TransactionModel(
        id: 't1',
        type: TransactionType.expense,
        amount: 850,
        date: DateTime(2026, 3, 9),
        categoryId: 'market',
        accountId: 'a1',
        toAccountId: null,
        note: null,
        tags: const [],
        createdAt: DateTime(2026, 3, 9),
        updatedAt: DateTime(2026, 3, 9),
      ),
    ];

    final insights = SpendingInsightsService().analyze(now: now, transactions: tx, budgets: budgets);
    expect(insights.riskLevel, RiskLevel.high);
  });

  test('Medium risk when spending is 15% above last 3 months avg', () {
    final now = DateTime(2026, 3, 20);
    final budgets = <BudgetModel>[];

    final tx = <TransactionModel>[];
    // last 3 months avg: 1000
    for (final month in [12, 1, 2]) {
      tx.add(
        TransactionModel(
          id: 'm$month',
          type: TransactionType.expense,
          amount: 1000,
          date: DateTime(2025, month, 10),
          categoryId: 'market',
          accountId: 'a1',
          toAccountId: null,
          note: null,
          tags: const [],
          createdAt: DateTime(2025, month, 10),
          updatedAt: DateTime(2025, month, 10),
        ),
      );
    }
    // current month: 1200 => +20%
    tx.add(
      TransactionModel(
        id: 'cur',
        type: TransactionType.expense,
        amount: 1200,
        date: DateTime(2026, 3, 5),
        categoryId: 'market',
        accountId: 'a1',
        toAccountId: null,
        note: null,
        tags: const [],
        createdAt: DateTime(2026, 3, 5),
        updatedAt: DateTime(2026, 3, 5),
      ),
    );

    final insights = SpendingInsightsService().analyze(now: now, transactions: tx, budgets: budgets);
    expect(insights.riskLevel, anyOf(RiskLevel.medium, RiskLevel.high));
  });

  test('Warns when net is negative', () {
    final now = DateTime(2026, 3, 15);
    final budgets = <BudgetModel>[];
    final tx = [
      TransactionModel(
        id: 'i',
        type: TransactionType.income,
        amount: 1000,
        date: DateTime(2026, 3, 1),
        categoryId: 'salary',
        accountId: 'a1',
        toAccountId: null,
        note: null,
        tags: const [],
        createdAt: DateTime(2026, 3, 1),
        updatedAt: DateTime(2026, 3, 1),
      ),
      TransactionModel(
        id: 'e',
        type: TransactionType.expense,
        amount: 1500,
        date: DateTime(2026, 3, 2),
        categoryId: 'market',
        accountId: 'a1',
        toAccountId: null,
        note: null,
        tags: const [],
        createdAt: DateTime(2026, 3, 2),
        updatedAt: DateTime(2026, 3, 2),
      ),
    ];

    final insights = SpendingInsightsService().analyze(now: now, transactions: tx, budgets: budgets);
    expect(insights.messages.any((m) => m.toLowerCase().contains('net')), true);
  });
}
