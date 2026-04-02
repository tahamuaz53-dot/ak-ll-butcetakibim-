import 'package:akll_bte_tabikim/data/models/account_model.dart';
import 'package:akll_bte_tabikim/data/models/budget_model.dart';
import 'package:akll_bte_tabikim/data/models/category_model.dart';
import 'package:akll_bte_tabikim/data/models/transaction_model.dart';

abstract class AppDatabase {
  Future<void> init();
  Future<void> seedIfNeeded();

  /// Clears all locally stored user-entered data for this app.
  ///
  /// This is used by "Verileri sıfırla" flows and must never require any
  /// backend connectivity.
  Future<void> clearAll();

  Future<List<TransactionModel>> getTransactions();
  Future<void> upsertTransaction(TransactionModel tx);
  Future<void> deleteTransaction(String id);

  Future<List<CategoryModel>> getCategories();
  Future<void> upsertCategory(CategoryModel category);
  Future<void> deleteCategory(String id);

  Future<List<AccountModel>> getAccounts();
  Future<void> upsertAccount(AccountModel account);
  Future<void> deleteAccount(String id);

  Future<List<BudgetModel>> getBudgets();
  Future<void> upsertBudget(BudgetModel budget);
  Future<void> deleteBudget(String id);
}
