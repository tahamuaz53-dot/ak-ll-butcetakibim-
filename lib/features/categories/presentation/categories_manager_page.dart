import 'package:akll_bte_tabikim/core/icon_registry.dart';
import 'package:akll_bte_tabikim/core/validators.dart';
import 'package:akll_bte_tabikim/data/models/category_model.dart';
import 'package:akll_bte_tabikim/features/categories/presentation/categories_controller.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/async_value_builder.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/app_bar_add_button.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

class CategoriesManagerPage extends ConsumerWidget {
  const CategoriesManagerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncCats = ref.watch(categoriesControllerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kategoriler'),
        actions: [
          AppBarAddButton(onPressed: () => _showEditor(context, ref)),
        ],
      ),
      body: AsyncValueBuilder<List<CategoryModel>>(
        value: asyncCats,
        data: (cats) {
          if (cats.isEmpty) {
            return const EmptyState(title: 'Kategori yok', subtitle: 'Yeni kategori ekleyebilirsin.', icon: Icons.category);
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: cats.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final c = cats[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: c.color.withValues(alpha: 0.18), child: Icon(IconRegistry.fromKey(c.iconKey), color: c.color)),
                  title: Text(c.name),
                  subtitle: c.isDefault ? const Text('Varsayılan') : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Düzenle',
                        onPressed: () => _showEditor(context, ref, existing: c),
                        icon: const Icon(Icons.edit),
                      ),
                      IconButton(
                        tooltip: 'Sil',
                        onPressed: c.isDefault
                            ? null
                            : () async {
                                await ref.read(categoriesControllerProvider.notifier).delete(c.id);
                              },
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

  Future<void> _showEditor(BuildContext context, WidgetRef ref, {CategoryModel? existing}) async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _CategoryEditor(existing: existing),
    );
  }
}

class _CategoryEditor extends ConsumerStatefulWidget {
  const _CategoryEditor({this.existing});
  final CategoryModel? existing;

  @override
  ConsumerState<_CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends ConsumerState<_CategoryEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  int _colorValue = 0xFF2563EB;
  String _iconKey = 'category';

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _colorValue = widget.existing?.colorValue ?? 0xFF2563EB;
    _iconKey = widget.existing?.iconKey ?? 'category';
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final iconOptions = const ['shopping_cart', 'directions_bus', 'receipt_long', 'movie', 'health_and_safety', 'home', 'payments', 'category'];
    final colorOptions = const [0xFF2563EB, 0xFF0EA5E9, 0xFF7C3AED, 0xFFF97316, 0xFFEF4444, 0xFF16A34A, 0xFF334155, 0xFF64748B];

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
            Text(widget.existing == null ? 'Kategori Ekle' : 'Kategori Düzenle', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Ad'),
              validator: Validators.requiredText,
            ),
            const SizedBox(height: 12),
            Text('İkon', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final key in iconOptions)
                  ChoiceChip(
                    label: Icon(IconRegistry.fromKey(key)),
                    selected: _iconKey == key,
                    onSelected: (_) => setState(() => _iconKey = key),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Renk', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: cs.onSurfaceVariant)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final v in colorOptions)
                  ChoiceChip(
                    label: Container(width: 18, height: 18, decoration: BoxDecoration(color: Color(v), borderRadius: BorderRadius.circular(6))),
                    selected: _colorValue == v,
                    onSelected: (_) => setState(() => _colorValue = v),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                final ok = _formKey.currentState?.validate() ?? false;
                if (!ok) return;
                final now = DateTime.now().toUtc();
                final id = widget.existing?.id ?? const Uuid().v4();
                final model = CategoryModel(
                  id: id,
                  name: _name.text.trim(),
                  iconKey: _iconKey,
                  colorValue: _colorValue,
                  isDefault: widget.existing?.isDefault ?? false,
                  createdAt: widget.existing?.createdAt ?? now,
                  updatedAt: now,
                );
                await ref.read(categoriesControllerProvider.notifier).upsert(model);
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
