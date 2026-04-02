import 'package:akll_bte_tabikim/core/formatters.dart';
import 'package:akll_bte_tabikim/data/models/account_model.dart';
import 'package:akll_bte_tabikim/data/models/category_model.dart';
import 'package:akll_bte_tabikim/data/models/transaction_model.dart';
import 'package:akll_bte_tabikim/features/accounts/presentation/accounts_controller.dart';
import 'package:akll_bte_tabikim/features/categories/presentation/categories_controller.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/async_value_builder.dart';
import 'package:akll_bte_tabikim/features/transactions/presentation/transactions_controller.dart';
import 'package:akll_bte_tabikim/nav.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TransactionDetailPage extends ConsumerWidget {
  const TransactionDetailPage({super.key, required this.transactionId});
  final String transactionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txAsync = ref.watch(transactionsControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('İşlem Detayı'),
        actions: [
          IconButton(
            tooltip: 'Düzenle',
            onPressed: () => context.push('${AppRoutes.transactions}/$transactionId/edit'),
            icon: Icon(Icons.edit, color: Theme.of(context).colorScheme.onSurface),
          ),
          IconButton(
            tooltip: 'Sil',
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Silinsin mi?'),
                  content: const Text('Bu işlem geri alınamaz.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
                    FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sil')),
                  ],
                ),
              );
              if (ok != true) return;
              await ref.read(transactionsControllerProvider.notifier).delete(transactionId);
              if (context.mounted) context.pop();
            },
            icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.onSurface),
          ),
        ],
      ),
      body: AsyncValueBuilder<List<TransactionModel>>(
        value: txAsync,
        data: (items) {
          final tx = items.firstWhereOrNull((e) => e.id == transactionId);
          if (tx == null) {
            return const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('İşlem bulunamadı.')));
          }
          final cats = ref.watch(categoriesControllerProvider);
          final accs = ref.watch(accountsControllerProvider);
          return AsyncValueBuilder<List<CategoryModel>>(
            value: cats,
            data: (categories) => AsyncValueBuilder<List<AccountModel>>(
              value: accs,
              data: (accounts) {
                final cat = categories.firstWhereOrNull((c) => c.id == tx.categoryId);
                final from = accounts.firstWhereOrNull((a) => a.id == tx.accountId);
                final to = tx.toAccountId == null ? null : accounts.firstWhereOrNull((a) => a.id == tx.toAccountId);
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(cat?.name ?? _typeLabel(tx.type), style: Theme.of(context).textTheme.titleLarge),
                            const SizedBox(height: 10),
                            _Row(label: 'Tutar', value: Formatters.money(tx.amount), strong: true),
                            _Row(label: 'Tarih', value: Formatters.fullDate.format(tx.date)),
                            _Row(label: 'Tür', value: _typeLabel(tx.type)),
                            if (tx.type != TransactionType.transfer) _Row(label: 'Kategori', value: cat?.name ?? '-'),
                            _Row(label: 'Hesap', value: from?.name ?? '-'),
                            if (tx.type == TransactionType.transfer) _Row(label: 'Hedef Hesap', value: to?.name ?? '-'),
                            if ((tx.note ?? '').trim().isNotEmpty) _Row(label: 'Not', value: tx.note!),
                            if (tx.tags.isNotEmpty) _Row(label: 'Etiket', value: tx.tags.join(', ')),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _typeLabel(TransactionType t) => switch (t) {
        TransactionType.income => 'Gelir',
        TransactionType.expense => 'Gider',
        TransactionType.transfer => 'Transfer',
      };
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.strong = false});
  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant))),
          Expanded(
            child: Text(
              value,
              style: strong ? Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w800) : Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
