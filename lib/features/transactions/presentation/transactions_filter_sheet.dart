import 'package:akll_bte_tabikim/core/formatters.dart';
import 'package:akll_bte_tabikim/core/icon_registry.dart';
import 'package:akll_bte_tabikim/data/models/category_model.dart';
import 'package:akll_bte_tabikim/data/models/account_model.dart';
import 'package:akll_bte_tabikim/data/models/transaction_model.dart';
import 'package:akll_bte_tabikim/features/accounts/presentation/accounts_controller.dart';
import 'package:akll_bte_tabikim/features/categories/presentation/categories_controller.dart';
import 'package:akll_bte_tabikim/features/transactions/presentation/transactions_controller.dart';
import 'package:akll_bte_tabikim/features/transactions/presentation/transactions_filter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:collection/collection.dart';

class TransactionsFilterSheet extends ConsumerStatefulWidget {
  const TransactionsFilterSheet({super.key});

  @override
  ConsumerState<TransactionsFilterSheet> createState() => _TransactionsFilterSheetState();
}

class _TransactionsFilterSheetState extends ConsumerState<TransactionsFilterSheet> {
  late TransactionsFilter _draft;

  final _minController = TextEditingController();
  final _maxController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _draft = ref.read(transactionsFilterProvider);
    if (_draft.minAmount != null) _minController.text = _draft.minAmount!.toStringAsFixed(2);
    if (_draft.maxAmount != null) _maxController.text = _draft.maxAmount!.toStringAsFixed(2);
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final categories = ref.watch(categoriesControllerProvider).valueOrNull ?? const <CategoryModel>[];
    final accounts = ref.watch(accountsControllerProvider).valueOrNull ?? const <AccountModel>[];

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Filtreler', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Chip(
                label: _draft.type == null
                    ? 'Tür: Hepsi'
                    : 'Tür: ${switch (_draft.type!) { TransactionType.income => 'Gelir', TransactionType.expense => 'Gider', TransactionType.transfer => 'Transfer' }}',
                onTap: () async {
                  final selected = await showModalBottomSheet<TransactionType?>(
                    context: context,
                    showDragHandle: true,
                    builder: (_) => _TypePicker(selected: _draft.type),
                  );
                  if (!mounted) return;
                  setState(() => _draft = _draft.copyWith(type: selected, clearType: selected == null));
                },
              ),
              _Chip(
                label: _draft.categoryId == null
                    ? 'Kategori: Hepsi'
                    : 'Kategori: ${categories.firstWhereOrNull((c) => c.id == _draft.categoryId)?.name ?? 'Seçili'}',
                onTap: () async {
                  final selected = await showModalBottomSheet<String?>(
                    context: context,
                    showDragHandle: true,
                    builder: (_) => _CategoryPicker(categories: categories, selectedId: _draft.categoryId),
                  );
                  if (!mounted) return;
                  setState(() => _draft = _draft.copyWith(categoryId: selected, clearCategory: selected == null));
                },
              ),
              _Chip(
                label: _draft.accountId == null
                    ? 'Hesap: Hepsi'
                    : 'Hesap: ${accounts.firstWhereOrNull((a) => a.id == _draft.accountId)?.name ?? 'Seçili'}',
                onTap: () async {
                  final selected = await showModalBottomSheet<String?>(
                    context: context,
                    showDragHandle: true,
                    builder: (_) => _AccountPicker(accounts: accounts, selectedId: _draft.accountId),
                  );
                  if (!mounted) return;
                  setState(() => _draft = _draft.copyWith(accountId: selected, clearAccount: selected == null));
                },
              ),
              _Chip(
                label: _draft.from == null ? 'Başlangıç: -' : 'Başlangıç: ${Formatters.fullDate.format(_draft.from!)}',
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    initialDate: _draft.from ?? DateTime.now(),
                  );
                  if (picked == null) return;
                  setState(() => _draft = _draft.copyWith(from: picked));
                },
              ),
              _Chip(
                label: _draft.to == null ? 'Bitiş: -' : 'Bitiş: ${Formatters.fullDate.format(_draft.to!)}',
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                    initialDate: _draft.to ?? DateTime.now(),
                  );
                  if (picked == null) return;
                  setState(() => _draft = _draft.copyWith(to: picked));
                },
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _minController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Min tutar', prefixText: '₺ '),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _maxController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Max tutar', prefixText: '₺ '),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    ref.read(transactionsFilterProvider.notifier).state = TransactionsFilter.empty;
                    Navigator.of(context).pop();
                  },
                  style: OutlinedButton.styleFrom(foregroundColor: cs.onSurface),
                  child: const Text('Sıfırla'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    final min = double.tryParse(_minController.text.replaceAll(',', '.'));
                    final max = double.tryParse(_maxController.text.replaceAll(',', '.'));
                    ref.read(transactionsFilterProvider.notifier).state = _draft.copyWith(minAmount: min, maxAmount: max);
                    Navigator.of(context).pop();
                  },
                  child: const Text('Uygula'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(label, style: Theme.of(context).textTheme.labelLarge),
      ),
    );
  }
}

class _TypePicker extends StatelessWidget {
  const _TypePicker({required this.selected});
  final TransactionType? selected;

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      children: [
        ListTile(title: const Text('Hepsi'), trailing: selected == null ? const Icon(Icons.check) : null, onTap: () => Navigator.pop(context, null)),
        ListTile(title: const Text('Gelir'), trailing: selected == TransactionType.income ? const Icon(Icons.check) : null, onTap: () => Navigator.pop(context, TransactionType.income)),
        ListTile(title: const Text('Gider'), trailing: selected == TransactionType.expense ? const Icon(Icons.check) : null, onTap: () => Navigator.pop(context, TransactionType.expense)),
        ListTile(title: const Text('Transfer'), trailing: selected == TransactionType.transfer ? const Icon(Icons.check) : null, onTap: () => Navigator.pop(context, TransactionType.transfer)),
      ],
    );
  }
}

class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({required this.categories, required this.selectedId});
  final List<CategoryModel> categories;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      children: [
        ListTile(title: const Text('Hepsi'), trailing: selectedId == null ? const Icon(Icons.check) : null, onTap: () => Navigator.pop(context, null)),
        ...categories.map(
          (c) => ListTile(
            leading: CircleAvatar(backgroundColor: c.color.withValues(alpha: 0.2), child: Icon(IconRegistry.fromKey(c.iconKey), color: c.color)),
            title: Text(c.name),
            trailing: selectedId == c.id ? const Icon(Icons.check) : null,
            onTap: () => Navigator.pop(context, c.id),
          ),
        ),
      ],
    );
  }
}

class _AccountPicker extends StatelessWidget {
  const _AccountPicker({required this.accounts, required this.selectedId});
  final List<AccountModel> accounts;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    return ListView(
      shrinkWrap: true,
      children: [
        ListTile(title: const Text('Hepsi'), trailing: selectedId == null ? const Icon(Icons.check) : null, onTap: () => Navigator.pop(context, null)),
        ...accounts.map(
          (a) => ListTile(
            leading: const Icon(Icons.account_balance_wallet),
            title: Text(a.name),
            trailing: selectedId == a.id ? const Icon(Icons.check) : null,
            onTap: () => Navigator.pop(context, a.id),
          ),
        ),
      ],
    );
  }
}
