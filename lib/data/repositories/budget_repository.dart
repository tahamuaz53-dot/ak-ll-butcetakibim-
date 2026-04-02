import 'package:akll_bte_tabikim/data/db/app_database.dart';
import 'package:akll_bte_tabikim/data/models/budget_model.dart';

class BudgetRepository {
  BudgetRepository(this._db);
  final AppDatabase _db;

  Future<List<BudgetModel>> list() => _db.getBudgets();
  Future<void> upsert(BudgetModel budget) => _db.upsertBudget(budget);
  Future<void> delete(String id) => _db.deleteBudget(id);
}
