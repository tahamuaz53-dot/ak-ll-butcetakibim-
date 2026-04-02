import 'package:akll_bte_tabikim/core/validators.dart';
import 'package:akll_bte_tabikim/data/models/account_model.dart';
import 'package:akll_bte_tabikim/features/accounts/presentation/accounts_controller.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/async_value_builder.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/app_bar_add_button.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class AccountsManagerPage extends ConsumerWidget {
  const AccountsManagerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncAcc = ref.watch(accountsControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hesaplar'),
        actions: [
          AppBarAddButton(onPressed: () => _showEditor(context, ref)),
        ],
      ),
      body: AsyncValueBuilder<List<AccountModel>>(
        value: asyncAcc,
        data: (accounts) {
          if (accounts.isEmpty) {
            return const EmptyState(title: 'Hesap yok', subtitle: 'Nakit/Banka/Kredi Kartı gibi hesaplar ekleyebilirsin.', icon: Icons.account_balance_wallet);
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: accounts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final a = accounts[i];
              return Card(
                child: ListTile(
                  leading: Icon(_icon(a.type)),
                  title: Text(a.name),
                  subtitle: Text(_label(a.type)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Düzenle',
                        onPressed: () => _showEditor(context, ref, existing: a),
                        icon: const Icon(Icons.edit),
                      ),
                      IconButton(
                        tooltip: 'Sil',
                        onPressed: () async => ref.read(accountsControllerProvider.notifier).delete(a.id),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  IconData _icon(AccountType type) => switch (type) {
        AccountType.cash => Icons.payments_outlined,
        AccountType.bank => Icons.account_balance_outlined,
        AccountType.creditCard => Icons.credit_card,
      };
  String _label(AccountType type) => switch (type) {
        AccountType.cash => 'Nakit',
        AccountType.bank => 'Banka',
        AccountType.creditCard => 'Kredi Kartı',
      };

  Future<void> _showEditor(BuildContext context, WidgetRef ref, {AccountModel? existing}) async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _AccountEditor(existing: existing),
    );
  }
}

class _AccountEditor extends ConsumerStatefulWidget {
  const _AccountEditor({this.existing});
  final AccountModel? existing;

  @override
  ConsumerState<_AccountEditor> createState() => _AccountEditorState();
}

class _AccountEditorState extends ConsumerState<_AccountEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _balance;
  AccountType _type = AccountType.cash;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _balance = TextEditingController(text: (widget.existing?.initialBalance ?? 0).toStringAsFixed(2));
    _type = widget.existing?.type ?? AccountType.cash;
  }

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.existing == null ? 'Hesap Ekle' : 'Hesap Düzenle', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Ad'),
              validator: Validators.requiredText,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<AccountType>(
              value: _type,
              items: const [
                DropdownMenuItem(value: AccountType.cash, child: Text('Nakit')),
                DropdownMenuItem(value: AccountType.bank, child: Text('Banka')),
                DropdownMenuItem(value: AccountType.creditCard, child: Text('Kredi Kartı')),
              ],
              onChanged: (v) => setState(() => _type = v ?? AccountType.cash),
              decoration: const InputDecoration(labelText: 'Tür'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _balance,
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
              decoration: const InputDecoration(labelText: 'Başlangıç Bakiyesi', prefixText: '₺ '),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Zorunlu alan';
                final normalized = v.replaceAll('.', '').replaceAll(',', '.');
                if (double.tryParse(normalized) == null) return 'Geçersiz sayı';
                return null;
              },
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                final ok = _formKey.currentState?.validate() ?? false;
                if (!ok) return;
                final now = DateTime.now().toUtc();
                final id = widget.existing?.id ?? const Uuid().v4();
                final normalized = _balance.text.replaceAll('.', '').replaceAll(',', '.');
                final bal = double.parse(normalized);
                final model = AccountModel(
                  id: id,
                  name: _name.text.trim(),
                  type: _type,
                  initialBalance: bal,
                  createdAt: widget.existing?.createdAt ?? now,
                  updatedAt: now,
                );
                await ref.read(accountsControllerProvider.notifier).upsert(model);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}
