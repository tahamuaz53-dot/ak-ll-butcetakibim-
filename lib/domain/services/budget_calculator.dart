import 'package:butceson/core/formatters.dart';
import 'package:butceson/data/models/budget_model.dart';
import 'package:butceson/data/models/transaction_model.dart';

class BudgetProgress {
  const BudgetProgress(
      {required this.spent,
      required this.limit,
      required this.percent,
      required this.remaining,
      required this.daysLeft});
  final double spent;
  final double limit;
  final double percent;
  final double remaining;
  final int daysLeft;
}

class BudgetCalculator {
  static BudgetProgress progress(
      {required BudgetModel budget,
      required List<TransactionModel> transactions,
      required DateTime now}) {
    final monthStart = DateTime(now.year, now.month);
    final nextMonth = DateTime(now.year, now.month + 1);

    final spent = transactions
        .where((t) => t.type == TransactionType.expense)
        .where((t) =>
            t.date.isAfter(
                monthStart.subtract(const Duration(milliseconds: 1))) &&
            t.date.isBefore(nextMonth))
        .where((t) => budget.categoryId == null
            ? true
            : t.categoryId == budget.categoryId)
        .fold<double>(0, (sum, t) => sum + t.amount);

    final limit = budget.limitAmount;
    final percent =
        limit <= 0 ? 0.0 : (spent / limit).clamp(0.0, 2.0).toDouble();
    final remaining = (limit - spent);
    final endOfMonth = nextMonth.subtract(const Duration(days: 1));
    final daysLeft =
        endOfMonth.difference(DateTime(now.year, now.month, now.day)).inDays +
            1;

    return BudgetProgress(
        spent: spent,
        limit: limit,
        percent: percent,
        remaining: remaining,
        daysLeft: daysLeft);
  }

  static String currentMonthKey(DateTime now) => Formatters.monthKey(now);
}
