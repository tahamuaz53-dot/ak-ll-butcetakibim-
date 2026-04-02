import 'package:akll_bte_tabikim/app/providers.dart';
import 'package:akll_bte_tabikim/core/state/async_list_controller.dart';
import 'package:akll_bte_tabikim/data/models/transaction_model.dart';
import 'package:akll_bte_tabikim/features/transactions/presentation/transactions_filter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final transactionsControllerProvider = StateNotifierProvider<TransactionsController, AsyncValue<List<TransactionModel>>>(
  (ref) => TransactionsController(ref)..refresh(),
);

final transactionsFilterProvider = StateProvider<TransactionsFilter>((ref) => TransactionsFilter.empty);

final filteredTransactionsProvider = Provider<AsyncValue<List<TransactionModel>>>((ref) {
  final asyncTx = ref.watch(transactionsControllerProvider);
  final filter = ref.watch(transactionsFilterProvider);

  return asyncTx.whenData((items) {
    Iterable<TransactionModel> it = items;
    if (filter.from != null) it = it.where((t) => !t.date.isBefore(filter.from!));
    if (filter.to != null) it = it.where((t) => !t.date.isAfter(filter.to!));
    if (filter.categoryId != null) it = it.where((t) => t.categoryId == filter.categoryId);
    if (filter.accountId != null) it = it.where((t) => t.accountId == filter.accountId || t.toAccountId == filter.accountId);
    if (filter.type != null) it = it.where((t) => t.type == filter.type);
    if (filter.minAmount != null) it = it.where((t) => t.amount >= filter.minAmount!);
    if (filter.maxAmount != null) it = it.where((t) => t.amount <= filter.maxAmount!);
    return it.toList();
  });
});

class TransactionsController extends AsyncListController<TransactionModel> {
  TransactionsController(this._ref);
  final Ref _ref;

  @override
  Future<List<TransactionModel>> load() => _ref.read(transactionRepositoryProvider).list();

  Future<void> upsert(TransactionModel tx) async {
    await _ref.read(transactionRepositoryProvider).upsert(tx);
    await refresh();
  }

  Future<void> delete(String id) async {
    await _ref.read(transactionRepositoryProvider).delete(id);
    await refresh();
  }
}
