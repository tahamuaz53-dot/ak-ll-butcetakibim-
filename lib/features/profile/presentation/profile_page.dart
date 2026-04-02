import 'package:akll_bte_tabikim/data/db/app_database.dart';
import 'package:akll_bte_tabikim/data/db/prefs_app_database.dart';
import 'package:akll_bte_tabikim/app/app_bootstrap.dart';
import 'package:akll_bte_tabikim/features/shared/presentation/section_card.dart';
import 'package:akll_bte_tabikim/nav.dart';
import 'package:akll_bte_tabikim/features/accounts/presentation/accounts_controller.dart';
import 'package:akll_bte_tabikim/features/budgets/presentation/budgets_controller.dart';
import 'package:akll_bte_tabikim/features/categories/presentation/categories_controller.dart';
import 'package:akll_bte_tabikim/features/transactions/presentation/transactions_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _controller = TextEditingController();
  bool _loadingTitle = true;
  bool _savingTitle = false;

  @override
  void initState() {
    super.initState();
    _loadTitle();
  }

  Future<void> _loadTitle() async {
    try {
      final db = ref.read(appDatabaseProvider);
      String? title;
      if (db is PrefsAppDatabase) title = await db.getProfileTitle();
      if (!mounted) return;
      _controller.text = (title?.trim().isNotEmpty ?? false) ? title!.trim() : 'Profil';
    } catch (e, st) {
      debugPrint('Profile title load failed: $e');
      debugPrint('$st');
      if (!mounted) return;
      _controller.text = 'Profil';
    } finally {
      if (!mounted) return;
      setState(() => _loadingTitle = false);
    }
  }

  Future<void> _saveTitle() async {
    final value = _controller.text.trim();
    if (value.isEmpty) return;

    setState(() => _savingTitle = true);
    try {
      final db = ref.read(appDatabaseProvider);
      if (db is PrefsAppDatabase) {
        await db.setProfileTitle(value);
      }
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profil başlığı güncellendi.')),
      );
    } catch (e, st) {
      debugPrint('Profile title save failed: $e');
      debugPrint('$st');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kaydedilemedi: $e')),
      );
    } finally {
      if (!mounted) return;
      setState(() => _savingTitle = false);
    }
  }

  Future<void> _confirmAndReset() async {
    final cs = Theme.of(context).colorScheme;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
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
              Text('Verileri sıfırla', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                'Tüm işlemler, hesaplar, kategoriler, bütçeler ve profil başlığı cihazından silinecek. Bu işlem geri alınamaz.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.4),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.pop(false),
                      child: const Text('Vazgeç'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: cs.error, foregroundColor: cs.onError),
                      onPressed: () => context.pop(true),
                      child: const Text('Sıfırla'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    if (ok != true) return;

    try {
      final AppDatabase db = ref.read(appDatabaseProvider);
      await db.clearAll();

      // Make sure list screens reflect the reset immediately.
      ref.invalidate(transactionsControllerProvider);
      ref.invalidate(categoriesControllerProvider);
      ref.invalidate(accountsControllerProvider);
      ref.invalidate(budgetsControllerProvider);
      ref.invalidate(transactionsFilterProvider);

      if (mounted) {
        _controller.text = 'Profil';
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veriler sıfırlandı.')),
        );
      }
    } catch (e, st) {
      debugPrint('Reset failed: $e');
      debugPrint('$st');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sıfırlama başarısız: $e')),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 44,
                      width: 44,
                      decoration: BoxDecoration(
                        color: cs.primaryContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: Icon(Icons.person, color: cs.onPrimaryContainer),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Profil başlığı', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: cs.onSurfaceVariant)),
                          const SizedBox(height: 6),
                          _loadingTitle
                              ? Container(
                                  height: 16,
                                  width: 160,
                                  decoration: BoxDecoration(
                                    color: cs.surfaceContainerHighest.withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                )
                              : Text(
                                  _controller.text,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _saveTitle(),
                  decoration: InputDecoration(
                    labelText: 'Başlık',
                    hintText: 'Örn: Ayşe’nin Bütçesi',
                    suffixIcon: IconButton(
                      tooltip: 'Kaydet',
                      onPressed: _savingTitle ? null : _saveTitle,
                      icon: _savingTitle
                          ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.check),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, color: cs.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Text('Uygulama hakkında', style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Bu uygulama tamamen offline çalışır. Girdiğin veriler yalnızca cihazında saklanır; herhangi bir hesap açmana veya harici bir veritabanına bağlanmana gerek yoktur.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.45),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.tune, color: cs.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Text('Kısayollar', style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 12),
                _ProfileActionTile(
                  icon: Icons.settings,
                  title: 'Ayarlar',
                  subtitle: 'Kategoriler ve hesaplar',
                  onTap: () => context.go(AppRoutes.settings),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.delete_outline, color: cs.error),
                    const SizedBox(width: 8),
                    Text('Veri yönetimi', style: Theme.of(context).textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Tüm verileri sıfırlamak istersen aşağıdaki butonu kullanabilirsin.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant, height: 1.45),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonal(
                    onPressed: _confirmAndReset,
                    style: FilledButton.styleFrom(foregroundColor: cs.error),
                    child: const Text('Verileri sıfırla'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (kIsWeb)
            Text(
              'Not: Dreamflow Preview/Web ortamında reklam alanı “placeholder” olarak görünür.',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ProfileActionTile extends StatefulWidget {
  const _ProfileActionTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  State<_ProfileActionTile> createState() => _ProfileActionTileState();
}

class _ProfileActionTileState extends State<_ProfileActionTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bg = _pressed ? cs.surfaceContainerHighest.withValues(alpha: 0.75) : cs.surfaceContainerHighest.withValues(alpha: 0.45);

    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cs.outline.withValues(alpha: 0.12), width: 1),
        ),
        child: Row(
          children: [
            Icon(widget.icon, color: cs.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.title, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(widget.subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
