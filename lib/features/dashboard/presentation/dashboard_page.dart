import 'package:akll_bte_tabikim/app/providers.dart';
import 'package:akll_bte_tabikim/core/formatters.dart';
import 'package:akll_bte_tabikim/core/icon_registry.dart';
import 'package:akll_bte_tabikim/data/models/budget_model.dart';
import 'package:akll_bte_tabikim/data/models/category_model.dart';
import 'package:akll_bte_tabikim/data/models/transaction_model.dart';
import 'package:akll_bte_tabikim/domain/services/spending_insights_service.dart';
import 'package:akll_bte_tabikim/features/budgets/presentation/budgets_controller.dart';
import 'package:akll_bte_tabikim/features/categories/presentation/categories_controller.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/async_value_builder.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/empty_state.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/section_card.dart';
import 'package:akll_bte_tabikim/features/transactions/presentation/transactions_controller.dart';
import 'package:collection/collection.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tx = ref.watch(transactionsControllerProvider);
    final cats = ref.watch(categoriesControllerProvider);
    final budgets = ref.watch(budgetsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: () {
              ref.read(transactionsControllerProvider.notifier).refresh();
              ref.read(categoriesControllerProvider.notifier).refresh();
              ref.read(budgetsControllerProvider.notifier).refresh();
            },
            icon: Icon(Icons.refresh, color: Theme.of(context).colorScheme.onSurface),
          ),
        ],
      ),
      body: AsyncValueBuilder<List<TransactionModel>>(
        value: tx,
        data: (t) => AsyncValueBuilder<List<CategoryModel>>(
          value: cats,
          data: (c) => AsyncValueBuilder<List<BudgetModel>>(
            value: budgets,
            data: (b) {
              final data = _DashboardData(transactions: t, categories: c, budgets: b);
              if (data.transactions.isEmpty) {
                return const EmptyState(title: 'Henüz işlem yok', subtitle: 'İlk geliri/gideri ekleyerek başlayabilirsin.', icon: Icons.insights);
              }
              return _DashboardBody(data: data);
            },
          ),
        ),
      ),
    );
  }
}

class _DashboardData {
  _DashboardData({required this.transactions, required this.categories, required this.budgets});
  final List<TransactionModel> transactions;
  final List<CategoryModel> categories;
  final List<BudgetModel> budgets;
}

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody({required this.data});
  final _DashboardData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month);
    final nextMonth = DateTime(now.year, now.month + 1);
    final thisMonth = data.transactions.where((t) => t.date.isAfter(monthStart.subtract(const Duration(milliseconds: 1))) && t.date.isBefore(nextMonth)).toList();

    final income = thisMonth.where((t) => t.type == TransactionType.income).fold<double>(0, (s, t) => s + t.amount);
    final expense = thisMonth.where((t) => t.type == TransactionType.expense).fold<double>(0, (s, t) => s + t.amount);
    final net = income - expense;

    final insights = ref.read(spendingInsightsServiceProvider).analyze(now: now, transactions: data.transactions, budgets: data.budgets);

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(transactionsControllerProvider.notifier).refresh();
        await ref.read(categoriesControllerProvider.notifier).refresh();
        await ref.read(budgetsControllerProvider.notifier).refresh();
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SummaryHeader(income: income, expense: expense, net: net),
          const SizedBox(height: 12),
          _InsightsCard(insights: insights),
          const SizedBox(height: 12),
          _ExpensePie(transactions: thisMonth, categories: data.categories),
          const SizedBox(height: 12),
          _TrendLine(transactions: thisMonth),
          const SizedBox(height: 12),
          _TopCategories(transactions: thisMonth, categories: data.categories),
        ],
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.income, required this.expense, required this.net});
  final double income;
  final double expense;
  final double net;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(Formatters.monthYear.format(DateTime.now()), style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _MetricChip(label: 'Gelir', value: Formatters.money(income), color: Colors.green, onColor: Colors.white)),
              const SizedBox(width: 10),
              Expanded(child: _MetricChip(label: 'Gider', value: Formatters.money(expense), color: Colors.red, onColor: Colors.white)),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(Icons.account_balance_wallet, color: cs.onSurfaceVariant),
                const SizedBox(width: 10),
                Expanded(child: Text('Net', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant))),
                Text(
                  Formatters.money(net),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(color: net >= 0 ? Colors.green : Colors.red),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value, required this.color, required this.onColor});
  final String label;
  final String value;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: onColor.withValues(alpha: 0.85))),
          const SizedBox(height: 6),
          Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: onColor, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _InsightsCard extends StatelessWidget {
  const _InsightsCard({required this.insights});
  final SpendingInsights insights;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final (bg, fg, icon) = switch (insights.riskLevel) {
      RiskLevel.low => (cs.primaryContainer, cs.onPrimaryContainer, Icons.verified),
      RiskLevel.medium => (Colors.orange.withValues(alpha: 0.15), Colors.orange.shade800, Icons.warning_amber),
      RiskLevel.high => (Colors.red.withValues(alpha: 0.12), Colors.red.shade800, Icons.error_outline),
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: fg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Akıllı Öneriler', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: fg)),
                const SizedBox(height: 6),
                ...insights.messages.take(2).map(
                      (m) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• $m', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: fg)),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpensePie extends StatelessWidget {
  const _ExpensePie({required this.transactions, required this.categories});
  final List<TransactionModel> transactions;
  final List<CategoryModel> categories;

  @override
  Widget build(BuildContext context) {
    final expenses = transactions.where((t) => t.type == TransactionType.expense).toList();
    if (expenses.isEmpty) {
      return const SectionCard(child: EmptyState(title: 'Gider yok', subtitle: 'Bu ay henüz gider kaydı yok.', icon: Icons.pie_chart_outline));
    }

    final byCategory = <String, double>{};
    for (final e in expenses) {
      final cid = e.categoryId;
      if (cid == null) continue;
      byCategory[cid] = (byCategory[cid] ?? 0) + e.amount;
    }
    final total = byCategory.values.sum;
    final sorted = byCategory.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(6).toList();

    final sections = <PieChartSectionData>[];
    for (final e in top) {
      final cat = categories.firstWhereOrNull((c) => c.id == e.key);
      final color = cat?.color ?? Theme.of(context).colorScheme.primary;
      sections.add(
        PieChartSectionData(
          value: e.value,
          color: color,
          title: '${((e.value / total) * 100).round()}%',
          titleStyle: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
          radius: 46,
        ),
      );
    }

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Gider Dağılımı', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          SizedBox(
            height: 190,
            child: Row(
              children: [
                Expanded(
                  child: PieChart(
                    PieChartData(
                      sections: sections,
                      centerSpaceRadius: 42,
                      sectionsSpace: 2,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 140,
                  child: ListView.separated(
                    itemCount: top.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final e = top[i];
                      final cat = categories.firstWhereOrNull((c) => c.id == e.key);
                      final label = cat?.name ?? 'Kategori';
                      final color = cat?.color ?? Theme.of(context).colorScheme.primary;
                      return Row(
                        children: [
                          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(label, style: Theme.of(context).textTheme.bodySmall, overflow: TextOverflow.ellipsis),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendLine extends StatelessWidget {
  const _TrendLine({required this.transactions});
  final List<TransactionModel> transactions;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final expenses = transactions.where((t) => t.type == TransactionType.expense).toList();
    if (expenses.isEmpty) {
      return const SectionCard(child: EmptyState(title: 'Trend yok', subtitle: 'Bu ay için trend oluşturacak gider bulunamadı.', icon: Icons.show_chart));
    }

    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final byDay = List<double>.filled(daysInMonth, 0);
    for (final t in expenses) {
      final d = t.date.day;
      if (d >= 1 && d <= daysInMonth) byDay[d - 1] += t.amount;
    }

    final spots = <FlSpot>[];
    for (var i = 0; i < byDay.length; i++) {
      spots.add(FlSpot(i.toDouble(), byDay[i]));
    }

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Günlük Gider Trend', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          SizedBox(
            height: 170,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 5000),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 44,
                      getTitlesWidget: (v, meta) => Text(
                        v == 0 ? '0' : '${(v / 1000).round()}k',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 7,
                      getTitlesWidget: (v, meta) => Text(
                        '${v.toInt() + 1}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: cs.primary,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(show: true, color: cs.primary.withValues(alpha: 0.12)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopCategories extends StatelessWidget {
  const _TopCategories({required this.transactions, required this.categories});
  final List<TransactionModel> transactions;
  final List<CategoryModel> categories;

  @override
  Widget build(BuildContext context) {
    final expenses = transactions.where((t) => t.type == TransactionType.expense).toList();
    final map = <String, double>{};
    for (final e in expenses) {
      final cid = e.categoryId;
      if (cid == null) continue;
      map[cid] = (map[cid] ?? 0) + e.amount;
    }
    final top = map.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final first5 = top.take(5).toList();

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('En Çok Harcanan 5 Kategori', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          if (first5.isEmpty)
            Text('Bu ay kategorilere göre gider bulunamadı.', style: Theme.of(context).textTheme.bodyMedium)
          else
            ...first5.map((e) {
              final cat = categories.firstWhereOrNull((c) => c.id == e.key);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: (cat?.color ?? Theme.of(context).colorScheme.primary).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(IconRegistry.fromKey(cat?.iconKey ?? 'category'), color: cat?.color ?? Theme.of(context).colorScheme.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(cat?.name ?? 'Kategori', style: Theme.of(context).textTheme.bodyMedium)),
                    Text(Formatters.money(e.value), style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
