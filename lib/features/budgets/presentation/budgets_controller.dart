import 'package:akll_bte_tabikim/app/providers.dart';
import 'package:akll_bte_tabikim/core/state/async_list_controller.dart';
import 'package:akll_bte_tabikim/data/models/budget_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final budgetsControllerProvider = StateNotifierProvider<BudgetsController, AsyncValue<List<BudgetModel>>>(
  (ref) => BudgetsController(ref)..refresh(),
);

class BudgetsController extends AsyncListController<BudgetModel> {
  BudgetsController(this._ref);
  final Ref _ref;

  @override
  Future<List<BudgetModel>> load() => _ref.read(budgetRepositoryProvider).list();

  Future<void> upsert(BudgetModel budget) async {
    await _ref.read(budgetRepositoryProvider).upsert(budget);
    await refresh();
  }

  Future<void> delete(String id) async {
    await _ref.read(budgetRepositoryProvider).delete(id);
    await refresh();
  }
}
