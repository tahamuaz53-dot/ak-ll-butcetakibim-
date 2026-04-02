import 'package:akll_bte_tabikim/core/formatters.dart';
import 'package:akll_bte_tabikim/data/models/budget_model.dart';
import 'package:akll_bte_tabikim/data/models/transaction_model.dart';

enum RiskLevel { low, medium, high }

class SpendingInsights {
  const SpendingInsights({required this.riskLevel, required this.messages});
  final RiskLevel riskLevel;
  final List<String> messages;
}

class SpendingInsightsService {
  SpendingInsights analyze({required DateTime now, required List<TransactionModel> transactions, required List<BudgetModel> budgets}) {
    final messages = <String>[];
    var risk = RiskLevel.low;

    final monthKey = Formatters.monthKey(now);
    final monthStart = DateTime(now.year, now.month);
    final nextMonth = DateTime(now.year, now.month + 1);

    final thisMonth = transactions.where((t) => t.date.isAfter(monthStart.subtract(const Duration(milliseconds: 1))) && t.date.isBefore(nextMonth)).toList();
    final thisMonthIncome = thisMonth.where((t) => t.type == TransactionType.income).fold<double>(0, (s, t) => s + t.amount);
    final thisMonthExpense = thisMonth.where((t) => t.type == TransactionType.expense).fold<double>(0, (s, t) => s + t.amount);
    final net = thisMonthIncome - thisMonthExpense;

    if (net < 0) {
      messages.add('Bu ay net bakiyen negatif görünüyor. Giderleri kısman faydalı olabilir.');
      risk = _maxRisk(risk, RiskLevel.medium);
    }

    final monthBudgets = budgets.where((b) => b.month == monthKey).toList();
    final dayOfMonth = now.day;

    for (final b in monthBudgets) {
      if (b.categoryId == null) continue;
      final spentThisMonth = thisMonth
          .where((t) => t.type == TransactionType.expense && t.categoryId == b.categoryId)
          .fold<double>(0, (s, t) => s + t.amount);
      if (b.limitAmount <= 0) continue;
      final ratio = spentThisMonth / b.limitAmount;
      if (ratio >= 0.8 && dayOfMonth <= 15) {
        messages.add('Bir kategoride bütçenin %80\'ini ayın ilk yarısında tükettin. Bu ay aşma riski yüksek.');
        risk = _maxRisk(risk, RiskLevel.high);
      }
    }

    // Last 3 months average vs current month per category
    final last3Start = DateTime(now.year, now.month - 3);
    final last3 = transactions.where((t) => t.type == TransactionType.expense && t.date.isAfter(last3Start.subtract(const Duration(milliseconds: 1))) && t.date.isBefore(monthStart)).toList();
    final last3ByMonth = <String, List<TransactionModel>>{};
    for (final t in last3) {
      final k = Formatters.monthKey(t.date);
      (last3ByMonth[k] ??= []).add(t);
    }

    final thisMonthByCategory = <String, double>{};
    for (final t in thisMonth.where((e) => e.type == TransactionType.expense)) {
      final cid = t.categoryId;
      if (cid == null) continue;
      thisMonthByCategory[cid] = (thisMonthByCategory[cid] ?? 0) + t.amount;
    }

    for (final entry in thisMonthByCategory.entries) {
      final cid = entry.key;
      final current = entry.value;
      var total = 0.0;
      var months = 0;
      for (final monthEntries in last3ByMonth.values) {
        final mSum = monthEntries.where((t) => t.categoryId == cid).fold<double>(0, (s, t) => s + t.amount);
        if (mSum <= 0) continue;
        months++;
        total += mSum;
      }
      if (months == 0) continue;
      final avg = total / months;
      if (avg <= 0) continue;

      final diff = (current - avg) / avg;
      if (diff >= 0.15) {
        final pct = (diff * 100).round();
        messages.add('Bir kategoride harcaman, son 3 ay ortalamanın %$pct üzerinde. Bu ay bütçeyi aşma riski var.');
        risk = _maxRisk(risk, diff >= 0.30 ? RiskLevel.high : RiskLevel.medium);
      }
    }

    if (messages.isEmpty) {
      messages.add('Harika gidiyorsun. Bütçelerine göre görünür bir risk yok.');
    }

    return SpendingInsights(riskLevel: risk, messages: messages);
  }

  RiskLevel _maxRisk(RiskLevel a, RiskLevel b) {
    if (a == RiskLevel.high || b == RiskLevel.high) return RiskLevel.high;
    if (a == RiskLevel.medium || b == RiskLevel.medium) return RiskLevel.medium;
    return RiskLevel.low;
  }
}
