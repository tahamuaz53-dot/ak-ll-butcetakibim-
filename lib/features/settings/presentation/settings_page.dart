import 'package:akll_bte_tabikim/app/app_widget.dart';
import 'package:akll_bte_tabikim/core/formatters.dart';
import 'package:akll_bte_tabikim/data/models/category_model.dart';
import 'package:akll_bte_tabikim/data/models/transaction_model.dart';
import 'package:akll_bte_tabikim/features/categories/presentation/categories_controller.dart';
import 'package:akll_bte_tabikim/features/transactions/presentation/transactions_controller.dart';
import 'package:akll_bte_tabikim/nav.dart';
import 'package:collection/collection.dart';
import 'package:csv/csv.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.category),
                  title: const Text('Kategoriler'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('${AppRoutes.settings}/categories'),
                ),
                ListTile(
                  leading: const Icon(Icons.account_balance_wallet),
                  title: const Text('Hesaplar'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('${AppRoutes.settings}/accounts'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: themeMode == ThemeMode.dark,
                  onChanged: (v) => ref.read(themeModeProvider.notifier).state = v ? ThemeMode.dark : ThemeMode.light,
                  title: const Text('Koyu tema'),
                  secondary: Icon(Icons.dark_mode, color: cs.onSurface),
                ),
                ListTile(
                  leading: const Icon(Icons.download),
                  title: const Text('CSV Export (kopyala)'),
                  subtitle: const Text('İşlemleri CSV olarak panoya kopyalar'),
                  onTap: () async {
                    final csv = _buildCsv(
                      transactions: ref.read(transactionsControllerProvider).valueOrNull ?? const <TransactionModel>[],
                      categories: ref.read(categoriesControllerProvider).valueOrNull ?? const <CategoryModel>[],
                    );
                    await Clipboard.setData(ClipboardData(text: csv));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV panoya kopyalandı.')));
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Hakkında'),
              subtitle: const Text('Offline-first Budget Tracker MVP'),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'Akıllı Bütçe Takibi',
                applicationVersion: '1.0.0',
                applicationLegalese: 'Yerel (offline-first) çalışır. Veriler yalnızca cihazda saklanır.',
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Not: Uygulama tamamen offline çalışır ve tüm verileri sadece cihazda saklar.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _buildCsv({required List<TransactionModel> transactions, required List<CategoryModel> categories}) {
    final rows = <List<String>>[
      ['id', 'type', 'amount', 'date', 'category', 'note', 'tags'],
    ];
    for (final t in transactions) {
      final cat = categories.firstWhereOrNull((c) => c.id == t.categoryId);
      rows.add([
        t.id,
        t.type.name,
        t.amount.toStringAsFixed(2),
        Formatters.fullDate.format(t.date),
        cat?.name ?? '',
        t.note ?? '',
        t.tags.join('|'),
      ]);
    }
    return const ListToCsvConverter().convert(rows);
  }
}
