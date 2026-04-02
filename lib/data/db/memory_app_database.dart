import 'package:akll_bte_tabikim/data/db/app_database.dart';
import 'package:akll_bte_tabikim/data/models/account_model.dart';
import 'package:akll_bte_tabikim/data/models/budget_model.dart';
import 'package:akll_bte_tabikim/data/models/category_model.dart';
import 'package:akll_bte_tabikim/data/models/transaction_model.dart';
import 'package:flutter/foundation.dart';

/// Simple in-memory fallback database.
///
/// Used only when Hive cannot be initialized in the current runtime
/// environment (e.g. certain embedded web previews).
class MemoryAppDatabase implements AppDatabase {
  final Map<String, Map<String, dynamic>> _meta = {};
  final Map<String, Map<String, dynamic>> _transactions = {};
  final Map<String, Map<String, dynamic>> _categories = {};
  final Map<String, Map<String, dynamic>> _accounts = {};
  final Map<String, Map<String, dynamic>> _budgets = {};

  @override
  Future<void> init() async {
    // No-op.
  }

  @override
  Future<void> seedIfNeeded() async {
    // Keep usable defaults without adding demo transactions.
    final seeded = _meta['seeded']?['value'] == true;
    if (!seeded) {
      _meta['seeded'] = {'value': true};
    }

    if (_categories.isNotEmpty) return;
    final now = DateTime.now().toUtc();
    final defaults = <CategoryModel>[
      CategoryModel(id: 'cat_default_market', name: 'Market', iconKey: 'shopping_cart', colorValue: 0xFF2563EB, isDefault: true, createdAt: now, updatedAt: now),
      CategoryModel(id: 'cat_default_transport', name: 'Ulaşım', iconKey: 'directions_bus', colorValue: 0xFF0EA5E9, isDefault: true, createdAt: now, updatedAt: now),
      CategoryModel(id: 'cat_default_bills', name: 'Faturalar', iconKey: 'receipt_long', colorValue: 0xFFF97316, isDefault: true, createdAt: now, updatedAt: now),
      CategoryModel(id: 'cat_default_home', name: 'Ev', iconKey: 'home', colorValue: 0xFF7C3AED, isDefault: true, createdAt: now, updatedAt: now),
      CategoryModel(id: 'cat_default_health', name: 'Sağlık', iconKey: 'health_and_safety', colorValue: 0xFF16A34A, isDefault: true, createdAt: now, updatedAt: now),
      CategoryModel(id: 'cat_default_fun', name: 'Eğlence', iconKey: 'movie', colorValue: 0xFFEF4444, isDefault: true, createdAt: now, updatedAt: now),
    ];
    for (final c in defaults) {
      _categories[c.id] = c.toJson();
    }
    debugPrint('Seeded default categories (${defaults.length})');
  }

  @override
  Future<void> clearAll() async {
    _meta.clear();
    _transactions.clear();
    _categories.clear();
    _accounts.clear();
    _budgets.clear();
  }

  @override
  Future<List<TransactionModel>> getTransactions() async => _transactions.values
      .map((e) => TransactionModel.fromJson(Map<String, dynamic>.from(e)))
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  @override
  Future<void> upsertTransaction(TransactionModel tx) async => _transactions[tx.id] = tx.toJson();

  @override
  Future<void> deleteTransaction(String id) async => _transactions.remove(id);

  @override
  Future<List<CategoryModel>> getCategories() async => _categories.values
      .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
      .toList()
    ..sort((a, b) => a.name.compareTo(b.name));

  @override
  Future<void> upsertCategory(CategoryModel category) async => _categories[category.id] = category.toJson();

  @override
  Future<void> deleteCategory(String id) async => _categories.remove(id);

  @override
  Future<List<AccountModel>> getAccounts() async => _accounts.values
      .map((e) => AccountModel.fromJson(Map<String, dynamic>.from(e)))
      .toList()
    ..sort((a, b) => a.name.compareTo(b.name));

  @override
  Future<void> upsertAccount(AccountModel account) async => _accounts[account.id] = account.toJson();

  @override
  Future<void> deleteAccount(String id) async => _accounts.remove(id);

  @override
  Future<List<BudgetModel>> getBudgets() async => _budgets.values
      .map((e) => BudgetModel.fromJson(Map<String, dynamic>.from(e)))
      .toList()
    ..sort((a, b) => a.month.compareTo(b.month));

  @override
  Future<void> upsertBudget(BudgetModel budget) async => _budgets[budget.id] = budget.toJson();

  @override
  Future<void> deleteBudget(String id) async => _budgets.remove(id);
}
