import 'package:akll_bte_tabikim/nav.dart';
import 'package:akll_bte_tabikim/features/ads/presentation/admob_banner_footer.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});
  final Widget child;

  int _indexForLocation(String location) {
    if (location.startsWith(AppRoutes.transactions)) return 1;
    if (location.startsWith(AppRoutes.budgets)) return 2;
    if (location.startsWith(AppRoutes.profile)) return 3;
    if (location.startsWith(AppRoutes.settings)) return 4;
    return 0;
  }

  void _go(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(AppRoutes.dashboard);
        return;
      case 1:
        context.go(AppRoutes.transactions);
        return;
      case 2:
        context.go(AppRoutes.budgets);
        return;
      case 3:
        context.go(AppRoutes.profile);
        return;
      case 4:
        context.go(AppRoutes.settings);
        return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final index = _indexForLocation(location);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: KeyedSubtree(key: ValueKey(location), child: child),
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              color: cs.surface,
              border: Border(top: BorderSide(color: cs.outline.withValues(alpha: 0.15), width: 1)),
            ),
            child: BottomNavigationBar(
              currentIndex: index,
              onTap: (i) => _go(context, i),
              selectedItemColor: cs.primary,
              unselectedItemColor: cs.onSurfaceVariant,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
                BottomNavigationBarItem(icon: Icon(Icons.swap_horiz), label: 'İşlemler'),
                BottomNavigationBarItem(icon: Icon(Icons.pie_chart_outline), label: 'Bütçeler'),
                BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profil'),
                BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Ayarlar'),
              ],
            ),
          ),
          const AdMobBannerFooter(),
        ],
      ),
    );
  }
}
