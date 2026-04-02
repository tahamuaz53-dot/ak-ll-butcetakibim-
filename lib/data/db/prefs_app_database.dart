import 'dart:convert';

import 'package:akll_bte_tabikim/data/db/app_database.dart';
import 'package:akll_bte_tabikim/data/models/account_model.dart';
import 'package:akll_bte_tabikim/data/models/budget_model.dart';
import 'package:akll_bte_tabikim/data/models/category_model.dart';
import 'package:akll_bte_tabikim/data/models/transaction_model.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Web-friendly local database backed by SharedPreferences.
///
/// Data is stored as simple `List<String>` values where each entry is a JSON
/// string for a single model.
class PrefsAppDatabase implements AppDatabase {
  static const _kSeeded = 'db.seeded.v1';
  static const _kTransactions = 'db.transactions.v1';
  static const _kCategories = 'db.categories.v1';
  static const _kAccounts = 'db.accounts.v1';
  static const _kBudgets = 'db.budgets.v1';
  static const _kProfileTitle = 'profile.title.v1';

  SharedPreferences? _prefs;

  SharedPreferences get _p => _prefs ?? (throw StateError('PrefsAppDatabase not initialized'));

  @override
  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (e, st) {
      debugPrint('SharedPreferences init failed: $e');
      debugPrint('$st');
      rethrow;
    }
  }

  @override
  Future<void> seedIfNeeded() async {
    // Keep the app usable out-of-the-box (especially for first-time users)
    // without adding demo transactions. We only ensure there are some sensible
    // default expense categories when none exist.
    final seeded = _p.getBool(_kSeeded) ?? false;
    if (!seeded) {
      await _p.setBool(_kSeeded, true);
    }

    final existingCats = _p.getStringList(_kCategories) ?? const <String>[];
    if (existingCats.isNotEmpty) return;

    final now = DateTime.now().toUtc();
    final defaults = <CategoryModel>[
      CategoryModel(id: 'cat_default_market', name: 'Market', iconKey: 'shopping_cart', colorValue: 0xFF2563EB, isDefault: true, createdAt: now, updatedAt: now),
      CategoryModel(id: 'cat_default_transport', name: 'Ulaşım', iconKey: 'directions_bus', colorValue: 0xFF0EA5E9, isDefault: true, createdAt: now, updatedAt: now),
      CategoryModel(id: 'cat_default_bills', name: 'Faturalar', iconKey: 'receipt_long', colorValue: 0xFFF97316, isDefault: true, createdAt: now, updatedAt: now),
      CategoryModel(id: 'cat_default_home', name: 'Ev', iconKey: 'home', colorValue: 0xFF7C3AED, isDefault: true, createdAt: now, updatedAt: now),
      CategoryModel(id: 'cat_default_health', name: 'Sağlık', iconKey: 'health_and_safety', colorValue: 0xFF16A34A, isDefault: true, createdAt: now, updatedAt: now),
      CategoryModel(id: 'cat_default_fun', name: 'Eğlence', iconKey: 'movie', colorValue: 0xFFEF4444, isDefault: true, createdAt: now, updatedAt: now),
    ];

    try {
      await _p.setStringList(_kCategories, defaults.map((c) => jsonEncode(c.toJson())).toList());
      debugPrint('Seeded default categories (${defaults.length})');
    } catch (e, st) {
      debugPrint('Failed seeding default categories: $e');
      debugPrint('$st');
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      await _p.remove(_kTransactions);
      await _p.remove(_kCategories);
      await _p.remove(_kAccounts);
      await _p.remove(_kBudgets);
      await _p.remove(_kProfileTitle);
      await _p.remove(_kSeeded);
    } catch (e, st) {
      debugPrint('PrefsAppDatabase.clearAll failed: $e');
      debugPrint('$st');
      rethrow;
    }
  }

  Future<String?> getProfileTitle() async => _p.getString(_kProfileTitle);

  Future<void> setProfileTitle(String title) async => _p.setString(_kProfileTitle, title);

  @override
  Future<List<TransactionModel>> getTransactions() async => _readModels(
        key: _kTransactions,
        fromJson: (m) => TransactionModel.fromJson(m),
        sort: (a, b) => b.date.compareTo(a.date),
      );

  @override
  Future<void> upsertTransaction(TransactionModel tx) async => _upsert(
        key: _kTransactions,
        id: tx.id,
        json: tx.toJson(),
        requiredId: (m) => m['id'] as String?,
      );

  @override
  Future<void> deleteTransaction(String id) async => _delete(key: _kTransactions, id: id, requiredId: (m) => m['id'] as String?);

  @override
  Future<List<CategoryModel>> getCategories() async => _readModels(
        key: _kCategories,
        fromJson: (m) => CategoryModel.fromJson(m),
        sort: (a, b) => a.name.compareTo(b.name),
      );

  @override
  Future<void> upsertCategory(CategoryModel category) async =>
      _upsert(key: _kCategories, id: category.id, json: category.toJson(), requiredId: (m) => m['id'] as String?);

  @override
  Future<void> deleteCategory(String id) async => _delete(key: _kCategories, id: id, requiredId: (m) => m['id'] as String?);

  @override
  Future<List<AccountModel>> getAccounts() async => _readModels(
        key: _kAccounts,
        fromJson: (m) => AccountModel.fromJson(m),
        sort: (a, b) => a.name.compareTo(b.name),
      );

  @override
  Future<void> upsertAccount(AccountModel account) async =>
      _upsert(key: _kAccounts, id: account.id, json: account.toJson(), requiredId: (m) => m['id'] as String?);

  @override
  Future<void> deleteAccount(String id) async => _delete(key: _kAccounts, id: id, requiredId: (m) => m['id'] as String?);

  @override
  Future<List<BudgetModel>> getBudgets() async => _readModels(
        key: _kBudgets,
        fromJson: (m) => BudgetModel.fromJson(m),
        sort: (a, b) => a.month.compareTo(b.month),
      );

  @override
  Future<void> upsertBudget(BudgetModel budget) async =>
      _upsert(key: _kBudgets, id: budget.id, json: budget.toJson(), requiredId: (m) => m['id'] as String?);

  @override
  Future<void> deleteBudget(String id) async => _delete(key: _kBudgets, id: id, requiredId: (m) => m['id'] as String?);

  Future<List<T>> _readModels<T>({
    required String key,
    required T Function(Map<String, dynamic> json) fromJson,
    int Function(T a, T b)? sort,
  }) async {
    final raw = _p.getStringList(key) ?? const <String>[];
    var hadCorruption = false;
    final items = <T>[];

    for (final s in raw) {
      try {
        final decoded = jsonDecode(s);
        if (decoded is! Map) {
          hadCorruption = true;
          continue;
        }
        final map = Map<String, dynamic>.from(decoded as Map);
        items.add(fromJson(map));
      } catch (e) {
        hadCorruption = true;
        debugPrint('Corrupted item in $key skipped: $e');
      }
    }

    if (sort != null) items.sort(sort);

    if (hadCorruption) {
      // Write back a clean list so subsequent loads don't keep failing.
      try {
        // Best-effort: re-encode only if T is one of our models.
        // If not, just keep the list as-is.
        // (In this DB, we only store known models.)
        final clean = items
            .map((e) {
              if (e is TransactionModel) return jsonEncode(e.toJson());
              if (e is CategoryModel) return jsonEncode(e.toJson());
              if (e is AccountModel) return jsonEncode(e.toJson());
              if (e is BudgetModel) return jsonEncode(e.toJson());
              return null;
            })
            .whereType<String>()
            .toList();
        await _p.setStringList(key, clean);
      } catch (e, st) {
        debugPrint('Failed to sanitize corrupted list for $key: $e');
        debugPrint('$st');
      }
    }
    return items;
  }

  Future<void> _upsert({
    required String key,
    required String id,
    required Map<String, dynamic> json,
    required String? Function(Map<String, dynamic> json) requiredId,
  }) async {
    final list = _p.getStringList(key)?.toList() ?? <String>[];
    final mapById = <String, String>{};
    for (final s in list) {
      try {
        final decoded = jsonDecode(s);
        if (decoded is! Map) continue;
        final m = Map<String, dynamic>.from(decoded as Map);
        final existingId = requiredId(m);
        if (existingId == null) continue;
        mapById[existingId] = s;
      } catch (_) {
        // Ignore corrupted entries; will be overwritten on next read sanitize.
      }
    }

    mapById[id] = jsonEncode(json);
    await _p.setStringList(key, mapById.values.toList());
  }

  Future<void> _delete({
    required String key,
    required String id,
    required String? Function(Map<String, dynamic> json) requiredId,
  }) async {
    final list = _p.getStringList(key) ?? const <String>[];
    final kept = <String>[];
    for (final s in list) {
      try {
        final decoded = jsonDecode(s);
        if (decoded is! Map) continue;
        final m = Map<String, dynamic>.from(decoded as Map);
        final existingId = requiredId(m);
        if (existingId == null || existingId == id) continue;
        kept.add(s);
      } catch (_) {
        // Drop corrupted entries during delete.
      }
    }
    await _p.setStringList(key, kept);
  }

  Future<void> _writeList(
    String key,
    List<Map<String, dynamic>> jsonList,
    String? Function(Map<String, dynamic> json) requiredId,
  ) async {
    final mapById = <String, String>{};
    for (final m in jsonList) {
      final id = requiredId(m);
      if (id == null) continue;
      mapById[id] = jsonEncode(m);
    }
    await _p.setStringList(key, mapById.values.toList());
  }
}
