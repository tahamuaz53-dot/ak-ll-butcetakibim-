import 'package:akll_bte_tabikim/core/formatters.dart';
import 'package:akll_bte_tabikim/data/models/budget_model.dart';
import 'package:akll_bte_tabikim/data/models/category_model.dart';
import 'package:akll_bte_tabikim/data/models/transaction_model.dart';
import 'package:akll_bte_tabikim/domain/services/budget_calculator.dart';
import 'package:akll_bte_tabikim/features/budgets/presentation/budgets_controller.dart';
import 'package:akll_bte_tabikim/features/categories/presentation/categories_controller.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/async_value_builder.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/app_bar_add_button.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/empty_state.dart';
import 'package:akll_bte_tabikim/features/transactions/presentation/transactions_controller.dart';
import 'package:akll_bte_tabikim/nav.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class BudgetsPage extends ConsumerWidget {
  const BudgetsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(budgetsControllerProvider);
    final cats = ref.watch(categoriesControllerProvider);
    final tx = ref.watch(transactionsControllerProvider);
    final now = DateTime.now();
    final monthKey = BudgetCalculator.currentMonthKey(now);

    return Scaffold(
      appBar: AppBar(
        title: Text('Bütçeler • ${Formatters.monthYear.format(now)}'),
        actions: [
          AppBarAddButton(onPressed: () => context.push('${AppRoutes.budgets}/edit')),
        ],
      ),
      body: AsyncValueBuilder<List<BudgetModel>>(
        value: budgets,
        data: (budgetList) {
          final thisMonthBudgets = budgetList.where((b) => b.month == monthKey).toList();
          if (thisMonthBudgets.isEmpty) {
            return const EmptyState(title: 'Bu ay bütçe yok', subtitle: 'Kategori bazlı veya toplam bütçe ekleyebilirsin.', icon: Icons.pie_chart_outline);
          }
          return AsyncValueBuilder<List<CategoryModel>>(
            value: cats,
            data: (categories) => AsyncValueBuilder<List<TransactionModel>>(
              value: tx,
              data: (transactions) => ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: thisMonthBudgets.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final b = thisMonthBudgets[i];
                  final cat = b.categoryId == null ? null : categories.firstWhereOrNull((c) => c.id == b.categoryId);
                  final progress = BudgetCalculator.progress(budget: b, transactions: transactions, now: now);
                  return _BudgetTile(budget: b, category: cat, progress: progress);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BudgetTile extends StatelessWidget {
  const _BudgetTile({required this.budget, required this.category, required this.progress});
  final BudgetModel budget;
  final CategoryModel? category;
  final BudgetProgress progress;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final label = category?.name ?? 'Toplam Bütçe';
    final percent = (progress.percent * 100).clamp(0, 200).toDouble();
    final color = percent >= 100
        ? Colors.red
        : percent >= 80
            ? Colors.orange
            : cs.primary;

    return GestureDetector(
      onTap: () => context.push('${AppRoutes.budgets}/edit?id=${budget.id}'),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(label, style: Theme.of(context).textTheme.titleMedium, overflow: TextOverflow.ellipsis)),
                  Text('${percent.toStringAsFixed(0)}%', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color)),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress.percent.clamp(0, 1),
                  minHeight: 10,
                  backgroundColor: cs.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation(color),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Harcanan: ${Formatters.money(progress.spent)} / ${Formatters.money(progress.limit)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                  Text(
                    '${progress.daysLeft} gün kaldı',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                progress.remaining >= 0 ? 'Kalan bütçe: ${Formatters.money(progress.remaining)}' : 'Aşıldı: ${Formatters.money(-progress.remaining)}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
