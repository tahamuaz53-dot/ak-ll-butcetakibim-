import 'package:akll_bte_tabikim/core/formatters.dart';
import 'package:akll_bte_tabikim/core/validators.dart';
import 'package:akll_bte_tabikim/data/models/budget_model.dart';
import 'package:akll_bte_tabikim/data/models/category_model.dart';
import 'package:akll_bte_tabikim/features/budgets/presentation/budgets_controller.dart';
import 'package:akll_bte_tabikim/features/categories/presentation/categories_controller.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/async_value_builder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:collection/collection.dart';
import 'package:uuid/uuid.dart';

class BudgetEditPage extends ConsumerStatefulWidget {
  const BudgetEditPage({super.key, this.editBudgetId});
  final String? editBudgetId;

  @override
  ConsumerState<BudgetEditPage> createState() => _BudgetEditPageState();
}

class _BudgetEditPageState extends ConsumerState<BudgetEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _limitController = TextEditingController();
  String? _categoryId;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  bool _initialized = false;

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final budgets = ref.watch(budgetsControllerProvider);
    final categories = ref.watch(categoriesControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.editBudgetId == null ? 'Bütçe Oluştur' : 'Bütçe Düzenle'),
        actions: [
          if (widget.editBudgetId != null)
            IconButton(
              tooltip: 'Sil',
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Silinsin mi?'),
                    content: const Text('Bu bütçe silinecek.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
                      FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sil')),
                    ],
                  ),
                );
                if (ok != true) return;
                await ref.read(budgetsControllerProvider.notifier).delete(widget.editBudgetId!);
                if (context.mounted) context.pop();
              },
              icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.onSurface),
            ),
        ],
      ),
      body: AsyncValueBuilder<List<BudgetModel>>(
        value: budgets,
        data: (list) => AsyncValueBuilder<List<CategoryModel>>(
          value: categories,
          data: (cats) {
            final editId = widget.editBudgetId;
            if (!_initialized) {
              if (editId != null) {
                final b = list.firstWhereOrNull((e) => e.id == editId);
                if (b != null) {
                  _month = _parseMonth(b.month);
                  _categoryId = b.categoryId;
                  _limitController.text = b.limitAmount.toStringAsFixed(2);
                }
              }
              _initialized = true;
            }

            return Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _MonthField(
                    value: _month,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2100),
                        initialDate: _month,
                        helpText: 'Bütçe ayı seç',
                      );
                      if (picked == null) return;
                      setState(() => _month = DateTime(picked.year, picked.month));
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    value: _categoryId,
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Toplam Aylık Bütçe')),
                      ...cats.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
                    ],
                    onChanged: (v) => setState(() => _categoryId = v),
                    decoration: const InputDecoration(labelText: 'Kategori (opsiyonel)'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _limitController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Limit', prefixText: '₺ '),
                    validator: Validators.positiveAmount,
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () async {
                      final ok = _formKey.currentState?.validate() ?? false;
                      if (!ok) return;
                      final amountText = _limitController.text.replaceAll('.', '').replaceAll(',', '.');
                      final limit = double.parse(amountText);
                      final now = DateTime.now().toUtc();
                      final monthKey = Formatters.monthKey(_month);
                      final existing = editId == null ? null : list.firstWhereOrNull((e) => e.id == editId);
                      final id = editId ?? const Uuid().v4();

                      final budget = BudgetModel(
                        id: id,
                        month: monthKey,
                        categoryId: _categoryId,
                        limitAmount: limit,
                        createdAt: existing?.createdAt ?? now,
                        updatedAt: now,
                      );
                      await ref.read(budgetsControllerProvider.notifier).upsert(budget);
                      if (context.mounted) context.pop();
                    },
                    child: Text(editId == null ? 'Oluştur' : 'Güncelle'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  DateTime _parseMonth(String key) {
    final parts = key.split('-');
    final y = int.tryParse(parts.first) ?? DateTime.now().year;
    final m = int.tryParse(parts.length > 1 ? parts[1] : '') ?? DateTime.now().month;
    return DateTime(y, m);
  }
}

class _MonthField extends StatelessWidget {
  const _MonthField({required this.value, required this.onTap});
  final DateTime value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      child: InputDecorator(
        decoration: const InputDecoration(labelText: 'Ay'),
        child: Row(
          children: [
            Expanded(child: Text(Formatters.monthYear.format(value))),
            Icon(Icons.calendar_month, color: Theme.of(context).colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
