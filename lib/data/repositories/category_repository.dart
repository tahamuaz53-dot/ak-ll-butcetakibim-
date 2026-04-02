import 'package:akll_bte_tabikim/data/db/app_database.dart';
import 'package:akll_bte_tabikim/data/models/category_model.dart';

class CategoryRepository {
  CategoryRepository(this._db);
  final AppDatabase _db;

  Future<List<CategoryModel>> list() => _db.getCategories();
  Future<void> upsert(CategoryModel category) => _db.upsertCategory(category);
  Future<void> delete(String id) => _db.deleteCategory(id);
}
