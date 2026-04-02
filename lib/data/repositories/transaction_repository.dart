import 'package:akll_bte_tabikim/data/db/app_database.dart';
import 'package:akll_bte_tabikim/data/models/transaction_model.dart';

class TransactionRepository {
  TransactionRepository(this._db);
  final AppDatabase _db;

  Future<List<TransactionModel>> list() => _db.getTransactions();
  Future<void> upsert(TransactionModel tx) => _db.upsertTransaction(tx);
  Future<void> delete(String id) => _db.deleteTransaction(id);
}
