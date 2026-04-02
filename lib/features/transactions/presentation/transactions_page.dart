import 'package:akll_bte_tabikim/core/formatters.dart';
import 'package:akll_bte_tabikim/core/icon_registry.dart';
import 'package:akll_bte_tabikim/data/models/category_model.dart';
import 'package:akll_bte_tabikim/data/models/transaction_model.dart';
import 'package:akll_bte_tabikim/features/categories/presentation/categories_controller.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/async_value_builder.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/empty_state.dart';
import 'package:akll_bte_tabikim/features/transactions/presentation/transactions_controller.dart';
import 'package:akll_bte_tabikim/features/transactions/presentation/transactions_filter_sheet.dart';
import 'package:akll_bte_tabikim/nav.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TransactionsPage extends ConsumerWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tx = ref.watch(filteredTransactionsProvider);
    final cats = ref.watch(categoriesControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('İşlemler'),
        actions: [
          IconButton(
            tooltip: 'Filtre',
            onPressed: () => showModalBottomSheet(
              context: context,
              showDragHandle: true,
              isScrollControlled: true,
              builder: (_) => const TransactionsFilterSheet(),
            ),
            icon: Icon(Icons.tune, color: Theme.of(context).colorScheme.onSurface),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('${AppRoutes.transactions}/add'),
        icon: const Icon(Icons.add),
        label: const Text('Ekle'),
      ),
      body: AsyncValueBuilder<List<TransactionModel>>(
        value: tx,
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(title: 'İşlem yok', subtitle: 'Gelir/gider/transfer ekleyerek başlayabilirsin.', icon: Icons.swap_horiz);
          }
          return AsyncValueBuilder<List<CategoryModel>>(
            value: cats,
            data: (categories) => ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final t = items[i];
                final cat = categories.firstWhereOrNull((c) => c.id == t.categoryId);
                return _TransactionTile(tx: t, category: cat);
              },
            ),
          );
        },
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.tx, required this.category});
  final TransactionModel tx;
  final CategoryModel? category;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isIncome = tx.type == TransactionType.income;
    final isExpense = tx.type == TransactionType.expense;
    final color = isIncome
        ? Colors.green
        : isExpense
            ? Colors.red
            : cs.primary;
    final label = switch (tx.type) {
      TransactionType.income => 'Gelir',
      TransactionType.expense => 'Gider',
      TransactionType.transfer => 'Transfer',
    };
    final icon = tx.type == TransactionType.transfer ? Icons.swap_horiz : IconRegistry.fromKey(category?.iconKey ?? 'category');
    final iconBg = (category?.color ?? color).withValues(alpha: 0.14);
    final iconFg = category?.color ?? color;

    return GestureDetector(
      onTap: () => context.push('${AppRoutes.transactions}/${tx.id}'),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: iconFg),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category?.name ?? label,
                      style: Theme.of(context).textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${Formatters.fullDate.format(tx.date)} • $label',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                    ),
                    if ((tx.note ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(tx.note!, style: Theme.of(context).textTheme.bodySmall, overflow: TextOverflow.ellipsis),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                (isExpense ? '-' : '+') + Formatters.money(tx.amount),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}