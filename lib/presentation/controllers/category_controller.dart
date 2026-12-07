import 'package:get/get.dart';
import '../../core/network/api_error_handler.dart';
import '../../data/models/category_model.dart';
import '../../data/repositories/category_repository.dart';

class CategoryController extends GetxController {
  final CategoryRepository repo;
  CategoryController(this.repo);

  final categories = <CategoryModel>[].obs;
  final isLoading = false.obs;
  final error = RxnString();

  Future<void> load() async {
    isLoading.value = true;
    error.value = null;
    try {
      categories.assignAll(await repo.getAll());
    } catch (e) {
      error.value = ApiErrorHandler.parse(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> add(String name) => _run(() => repo.create(name));
  Future<void> edit(int id, String name) => _run(() => repo.update(id, name));
  Future<void> remove(int id) => _run(() => repo.delete(id));

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
      await load();
    } catch (e) {
      Get.snackbar('خطأ', ApiErrorHandler.parse(e));
    }
  }
}
