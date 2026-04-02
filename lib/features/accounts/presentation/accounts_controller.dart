import 'package:akll_bte_tabikim/app/providers.dart';
import 'package:akll_bte_tabikim/core/state/async_list_controller.dart';
import 'package:akll_bte_tabikim/data/models/account_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final accountsControllerProvider = StateNotifierProvider<AccountsController, AsyncValue<List<AccountModel>>>(
  (ref) => AccountsController(ref)..refresh(),
);

class AccountsController extends AsyncListController<AccountModel> {
  AccountsController(this._ref);
  final Ref _ref;

  @override
  Future<List<AccountModel>> load() => _ref.read(accountRepositoryProvider).list();

  Future<void> upsert(AccountModel account) async {
    await _ref.read(accountRepositoryProvider).upsert(account);
    await refresh();
  }

  Future<void> delete(String id) async {
    await _ref.read(accountRepositoryProvider).delete(id);
    await refresh();
  }
}
