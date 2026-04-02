import 'package:akll_bte_tabikim/features/accounts/presentation/accounts_manager_page.dart';
import 'package:akll_bte_tabikim/features/budgets/presentation/budget_edit_page.dart';
import 'package:akll_bte_tabikim/features/budgets/presentation/budgets_page.dart';
import 'package:akll_bte_tabikim/features/categories/presentation/categories_manager_page.dart';
import 'package:akll_bte_tabikim/features/dashboard/presentation/dashboard_page.dart';
import 'package:akll_bte_tabikim/features/profile/presentation/profile_page.dart';
import 'package:akll_bte_tabikim/features/settings/presentation/settings_page.dart';
import 'package:akll_bte_tabikim/features/shell/presentation/app_shell.dart';
import 'package:akll_bte_tabikim/features/transactions/presentation/add_edit_transaction_page.dart';
import 'package:akll_bte_tabikim/features/transactions/presentation/transaction_detail_page.dart';
import 'package:akll_bte_tabikim/features/transactions/presentation/transactions_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  static GoRouter createRouter() => GoRouter(
    initialLocation: AppRoutes.dashboard,
    routes: [
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            pageBuilder: (context, state) => const NoTransitionPage(child: DashboardPage()),
          ),
          GoRoute(
            path: AppRoutes.transactions,
            pageBuilder: (context, state) => const NoTransitionPage(child: TransactionsPage()),
            routes: [
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) => const MaterialPage(child: AddEditTransactionPage()),
              ),
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return MaterialPage(child: TransactionDetailPage(transactionId: id));
                },
                routes: [
                  GoRoute(
                    path: 'edit',
                    pageBuilder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return MaterialPage(child: AddEditTransactionPage(editTransactionId: id));
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.budgets,
            pageBuilder: (context, state) => const NoTransitionPage(child: BudgetsPage()),
            routes: [
              GoRoute(
                path: 'edit',
                pageBuilder: (context, state) {
                  final budgetId = state.uri.queryParameters['id'];
                  return MaterialPage(child: BudgetEditPage(editBudgetId: budgetId));
                },
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.settings,
            pageBuilder: (context, state) => const NoTransitionPage(child: SettingsPage()),
            routes: [
              GoRoute(
                path: 'categories',
                pageBuilder: (context, state) => const MaterialPage(child: CategoriesManagerPage()),
              ),
              GoRoute(
                path: 'accounts',
                pageBuilder: (context, state) => const MaterialPage(child: AccountsManagerPage()),
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (context, state) => const NoTransitionPage(child: ProfilePage()),
          ),
        ],
      ),
    ],
    errorPageBuilder: (context, state) => MaterialPage(
      child: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Sayfa bulunamadı: ${state.uri}'),
          ),
        ),
      ),
    ),
  );
}

class AppRoutes {
  static const dashboard = '/dashboard';
  static const transactions = '/transactions';
  static const budgets = '/budgets';
  static const settings = '/settings';
  static const profile = '/profile';
}
