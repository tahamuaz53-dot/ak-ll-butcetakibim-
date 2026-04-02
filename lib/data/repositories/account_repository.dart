import 'package:akll_bte_tabikim/data/db/app_database.dart';
import 'package:akll_bte_tabikim/data/models/account_model.dart';

class AccountRepository {
  AccountRepository(this._db);
  final AppDatabase _db;

  Future<List<AccountModel>> list() => _db.getAccounts();
  Future<void> upsert(AccountModel account) => _db.upsertAccount(account);
  Future<void> delete(String id) => _db.deleteAccount(id);
}
