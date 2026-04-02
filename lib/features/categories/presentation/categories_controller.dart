import 'package:akll_bte_tabikim/app/providers.dart';
import 'package:akll_bte_tabikim/core/state/async_list_controller.dart';
import 'package:akll_bte_tabikim/data/models/category_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final categoriesControllerProvider = StateNotifierProvider<CategoriesController, AsyncValue<List<CategoryModel>>>(
  (ref) => CategoriesController(ref)..refresh(),
);

class CategoriesController extends AsyncListController<CategoryModel> {
  CategoriesController(this._ref);
  final Ref _ref;

  @override
  Future<List<CategoryModel>> load() => _ref.read(categoryRepositoryProvider).list();

  Future<void> upsert(CategoryModel category) async {
    await _ref.read(categoryRepositoryProvider).upsert(category);
    await refresh();
  }

  Future<void> delete(String id) async {
    await _ref.read(categoryRepositoryProvider).delete(id);
    await refresh();
  }
}
