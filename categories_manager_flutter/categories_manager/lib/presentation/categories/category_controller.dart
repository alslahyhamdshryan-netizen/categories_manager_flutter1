import 'package:get/get.dart';
import '../../core/errors/api_error_handler.dart';
import '../../data/repositories/category_repository.dart';
import '../../domain/entities/category.dart';

class CategoryController extends GetxController {
  CategoryController(this._repo);
  final CategoryRepository _repo;
  final categories = <Category>[].obs;
  final loading = false.obs;
  final saving = false.obs;
  final error = ''.obs;

  @override
  void onInit() { super.onInit(); fetchCategories(); }
  Future<void> fetchCategories() async {
    loading.value = true; error.value = '';
    try { categories.assignAll(await _repo.getAll()); }
    catch (e) { error.value = ApiErrorHandler.message(e); }
    finally { loading.value = false; }
  }
  Future<bool> save({dynamic id, required String name}) async {
    saving.value = true; error.value = '';
    try {
      if (id == null) { await _repo.add(name); } else { await _repo.update(id, name); }
      await fetchCategories(); return true;
    } catch (e) { error.value = ApiErrorHandler.message(e); return false; }
    finally { saving.value = false; }
  }
  Future<void> remove(dynamic id) async {
    try { await _repo.delete(id); categories.removeWhere((c) => c.id == id); }
    catch (e) { error.value = ApiErrorHandler.message(e); }
  }
}
