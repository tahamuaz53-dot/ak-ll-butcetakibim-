import 'package:akll_bte_tabikim/core/formatters.dart';
import 'package:akll_bte_tabikim/core/validators.dart';
import 'package:akll_bte_tabikim/data/models/account_model.dart';
import 'package:akll_bte_tabikim/data/models/category_model.dart';
import 'package:akll_bte_tabikim/data/models/transaction_model.dart';
import 'package:akll_bte_tabikim/features/accounts/presentation/accounts_controller.dart';
import 'package:akll_bte_tabikim/features/categories/presentation/categories_controller.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/async_value_builder.dart';
import 'package:akll_bte_tabikim/features/transactions/presentation/transactions_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:collection/collection.dart';
import 'package:uuid/uuid.dart';

class AddEditTransactionPage extends ConsumerStatefulWidget {
  const AddEditTransactionPage({super.key, this.editTransactionId});
  final String? editTransactionId;

  @override
  ConsumerState<AddEditTransactionPage> createState() => _AddEditTransactionPageState();
}

class _AddEditTransactionPageState extends ConsumerState<AddEditTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _tagsController = TextEditingController();

  TransactionType _type = TransactionType.expense;
  DateTime _date = DateTime.now();
  String? _categoryId;
  String? _accountId;
  String? _toAccountId;

  final Map<TransactionType, _TypeDraft> _drafts = {};

  bool _initialized = false;

  void _applyDefaultsForType({required List<CategoryModel> cats, required List<AccountModel> accs}) {
    // Account is always required.
    if (_accountId == null || accs.every((a) => a.id != _accountId)) {
      _accountId = accs.isNotEmpty ? accs.first.id : null;
    }

    if (_type == TransactionType.transfer) {
      _categoryId = null;
      final candidates = accs.where((a) => a.id != _accountId).toList();
      if (_toAccountId == null || candidates.every((a) => a.id != _toAccountId)) {
        _toAccountId = candidates.isNotEmpty ? candidates.first.id : null;
      }
    } else if (_type == TransactionType.income) {
      // Income doesn't require category in this app.
      _categoryId = null;
      _toAccountId = null;
    } else {
      _toAccountId = null;
      if (_categoryId == null || cats.every((c) => c.id != _categoryId)) {
        _categoryId = cats.isNotEmpty ? cats.first.id : null;
      }
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _initFrom(TransactionModel tx) {
    _type = tx.type;
    _date = tx.date;
    _categoryId = tx.categoryId;
    _accountId = tx.accountId;
    _toAccountId = tx.toAccountId;
    _amountController.text = tx.amount.toStringAsFixed(2);
    _noteController.text = tx.note ?? '';
    _tagsController.text = tx.tags.join(', ');

    _drafts[_type] = _TypeDraft(
      amountText: _amountController.text,
      noteText: _noteController.text,
      tagsText: _tagsController.text,
      date: _date,
      categoryId: _categoryId,
      accountId: _accountId,
      toAccountId: _toAccountId,
    );
    _initialized = true;
  }

  void _saveDraftForCurrentType() {
    _drafts[_type] = _TypeDraft(
      amountText: _amountController.text,
      noteText: _noteController.text,
      tagsText: _tagsController.text,
      date: _date,
      categoryId: _categoryId,
      accountId: _accountId,
      toAccountId: _toAccountId,
    );
  }

  void _loadDraftForType(TransactionType type) {
    final draft = _drafts[type];
    if (draft == null) {
      _amountController.text = '';
      _noteController.text = '';
      _tagsController.text = '';
      _date = DateTime.now();
      _categoryId = null;
      _toAccountId = null;
      // Keep account selection when switching to avoid frustration.
      return;
    }
    _amountController.text = draft.amountText;
    _noteController.text = draft.noteText;
    _tagsController.text = draft.tagsText;
    _date = draft.date;
    _categoryId = draft.categoryId;
    _accountId = draft.accountId ?? _accountId;
    _toAccountId = draft.toAccountId;
  }

  @override
  Widget build(BuildContext context) {
    final txAsync = ref.watch(transactionsControllerProvider);
    final catsAsync = ref.watch(categoriesControllerProvider);
    final accAsync = ref.watch(accountsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(widget.editTransactionId == null ? 'İşlem Ekle' : 'İşlem Düzenle')),
      body: AsyncValueBuilder<List<TransactionModel>>(
        value: txAsync,
        data: (txs) => AsyncValueBuilder<List<CategoryModel>>(
          value: catsAsync,
          data: (cats) => AsyncValueBuilder<List<AccountModel>>(
            value: accAsync,
            data: (accs) {
              final editId = widget.editTransactionId;
              if (!_initialized) {
                if (editId != null) {
                  final existing = txs.firstWhereOrNull((e) => e.id == editId);
                  if (existing != null) {
                    _initFrom(existing);
                  } else {
                    _initialized = true;
                  }
                } else {
                  _initialized = true;
                  _accountId ??= accs.isNotEmpty ? accs.first.id : null;
                  _categoryId ??= cats.firstWhereOrNull((c) => c.name == 'Market')?.id ?? (cats.isNotEmpty ? cats.first.id : null);
                }
              }

              // Keep selections valid if the underlying lists changed.
              _applyDefaultsForType(cats: cats, accs: accs);

              return Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _TypeSegment(
                      value: _type,
                      onChanged: (v) {
                        setState(() {
                          _saveDraftForCurrentType();
                          _type = v;
                          _loadDraftForType(v);
                          _applyDefaultsForType(cats: cats, accs: accs);
                        });

                        // Clear lingering validation errors when switching between
                        // Income/Expense/Transfer. (Controllers keep their text.)
                        _formKey.currentState?.reset();
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Tutar', prefixText: '₺ '),
                      validator: Validators.positiveAmount,
                    ),
                    const SizedBox(height: 12),
                    _DateField(
                      value: _date,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                          initialDate: _date,
                        );
                        if (picked == null) return;
                        setState(() => _date = DateTime(picked.year, picked.month, picked.day, 12));
                      },
                    ),
                    const SizedBox(height: 12),
                    if (_type == TransactionType.expense)
                      DropdownButtonFormField<String>(
                        key: ValueKey('category_${_type.name}'),
                        value: _categoryId,
                        items: cats
                            .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                            .toList(),
                        onChanged: (v) => setState(() => _categoryId = v),
                        decoration: const InputDecoration(labelText: 'Kategori'),
                        validator: Validators.requiredText,
                      ),
                    if (_type == TransactionType.expense) ...[
                      const SizedBox(height: 8),
                      _CategoriesHint(catsEmpty: cats.isEmpty),
                      const SizedBox(height: 12),
                    ],
                    DropdownButtonFormField<String>(
                      key: ValueKey('account_${_type.name}'),
                      value: _accountId,
                      items: accs.map((a) => DropdownMenuItem(value: a.id, child: Text(a.name))).toList(),
                      onChanged: (v) {
                        setState(() {
                          _accountId = v;
                          // If we're in transfer mode, ensure the "to" account is still valid.
                          if (_type == TransactionType.transfer) {
                            _applyDefaultsForType(cats: cats, accs: accs);
                          }
                        });
                      },
                      decoration: InputDecoration(labelText: _type == TransactionType.transfer ? 'Kaynak Hesap' : 'Hesap'),
                      validator: Validators.requiredText,
                    ),
                    const SizedBox(height: 8),
                    _AccountsHint(accsEmpty: accs.isEmpty),
                    const SizedBox(height: 12),
                    if (_type == TransactionType.transfer) ...[
                      DropdownButtonFormField<String>(
                        key: const ValueKey('toAccount_transfer'),
                        value: _toAccountId,
                        items: accs
                            .where((a) => a.id != _accountId)
                            .map((a) => DropdownMenuItem(value: a.id, child: Text(a.name)))
                            .toList(),
                        onChanged: (v) => setState(() => _toAccountId = v),
                        decoration: const InputDecoration(labelText: 'Hedef Hesap'),
                        validator: (v) => Validators.requiredText(v, message: 'Transfer için hedef hesap zorunlu'),
                      ),
                    ],
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _noteController,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Not (opsiyonel)'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _tagsController,
                      decoration: const InputDecoration(labelText: 'Etiketler (virgülle)', hintText: 'ör: ev, düzenli'),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () async {
                        final ok = _formKey.currentState?.validate() ?? false;
                        if (!ok) return;
                        final amountText = _amountController.text.replaceAll('.', '').replaceAll(',', '.');
                        final amount = double.parse(amountText);
                        final now = DateTime.now().toUtc();
                        final tags = _tagsController.text
                            .split(',')
                            .map((e) => e.trim())
                            .where((e) => e.isNotEmpty)
                            .toList();
                        final id = widget.editTransactionId ?? const Uuid().v4();
                        final existing = widget.editTransactionId == null
                            ? null
                            : txs.firstWhereOrNull((e) => e.id == widget.editTransactionId);

                        final tx = TransactionModel(
                          id: id,
                          type: _type,
                          amount: amount,
                          date: _date,
                          categoryId: _type == TransactionType.expense ? _categoryId : null,
                          accountId: _accountId!,
                          toAccountId: _type == TransactionType.transfer ? _toAccountId : null,
                          note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
                          tags: tags,
                          createdAt: existing?.createdAt ?? now,
                          updatedAt: now,
                        );

                        await ref.read(transactionsControllerProvider.notifier).upsert(tx);
                        if (context.mounted) context.pop();
                      },
                      child: Text(widget.editTransactionId == null ? 'Kaydet' : 'Güncelle'),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Not: Transfer işlemlerinde hedef hesap zorunludur.',
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TypeSegment extends StatelessWidget {
  const _TypeSegment({required this.value, required this.onChanged});
  final TransactionType value;
  final ValueChanged<TransactionType> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<TransactionType>(
      segments: const [
        ButtonSegment(value: TransactionType.expense, label: Text('Gider'), icon: Icon(Icons.remove_circle_outline)),
        ButtonSegment(value: TransactionType.income, label: Text('Gelir'), icon: Icon(Icons.add_circle_outline)),
        ButtonSegment(value: TransactionType.transfer, label: Text('Transfer'), icon: Icon(Icons.swap_horiz)),
      ],
      selected: {value},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.value, required this.onTap});
  final DateTime value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      child: InputDecorator(
        decoration: const InputDecoration(labelText: 'Tarih'),
        child: Row(
          children: [
            Expanded(child: Text(Formatters.fullDate.format(value))),
            Icon(Icons.calendar_month, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

class _TypeDraft {
  const _TypeDraft({
    required this.amountText,
    required this.noteText,
    required this.tagsText,
    required this.date,
    required this.categoryId,
    required this.accountId,
    required this.toAccountId,
  });

  final String amountText;
  final String noteText;
  final String tagsText;
  final DateTime date;
  final String? categoryId;
  final String? accountId;
  final String? toAccountId;
}

class _CategoriesHint extends StatelessWidget {
  const _CategoriesHint({required this.catsEmpty});
  final bool catsEmpty;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = catsEmpty
        ? 'Kategori listesi boş. Devam etmek için bir kategori ekle.'
        : 'Yeni kategori eklemek için Ayarlar → Kategoriler.';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.info_outline, size: 18, color: cs.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant))),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => context.push('/settings/categories'),
              style: TextButton.styleFrom(foregroundColor: cs.primary, padding: const EdgeInsets.symmetric(horizontal: 10)),
              child: const Text('Aç'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountsHint extends StatelessWidget {
  const _AccountsHint({required this.accsEmpty});
  final bool accsEmpty;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = accsEmpty
        ? 'Hesap listesi boş. Devam etmek için en az bir hesap ekle.'
        : 'Yeni hesap eklemek için Ayarlar → Hesaplar.';
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.info_outline, size: 18, color: cs.onSurfaceVariant),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant))),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => context.push('/settings/accounts'),
              style: TextButton.styleFrom(foregroundColor: cs.primary, padding: const EdgeInsets.symmetric(horizontal: 10)),
              child: const Text('Aç'),
            ),
          ],
        ),
      ),
    );
  }
}
