import 'package:get/get.dart';

import '../../core/network/api_error_handler.dart';
import '../../core/network/network_service.dart';
import '../../data/models/category_model.dart';
import '../../data/models/sync_status.dart';
import '../../data/repositories/category_repository.dart';

class CategoryController extends GetxController {
  final CategoryRepository repo;
  final NetworkService network;
  CategoryController(this.repo, this.network);

  final categories = <CategoryModel>[].obs;
  final isSyncing = false.obs;
  final error = RxnString();

  int get syncedCount =>
      categories.where((c) => c.status == SyncStatus.synced).length;
  int get pendingCount =>
      categories.where((c) => c.status != SyncStatus.synced).length;

  @override
  void onInit() {
    super.onInit();
    categories.bindStream(repo.watch());
    // مزامنة تلقائية عند عودة الاتصال
    ever(network.isOnline, (bool online) {
      if (online) sync();
    });
  }

  Future<void> sync() async {
    if (isSyncing.value || !network.isOnline.value) return;
    isSyncing.value = true;
    error.value = null;
    try {
      await repo.sync();
    } catch (e) {
      error.value = ApiErrorHandler.parse(e);
    } finally {
      isSyncing.value = false;
    }
  }

  Future<void> refreshAll() async {
    await network.check();
    await sync();
  }

  Future<void> add(String name) async {
    await repo.add(name);
    sync();
  }

  Future<void> edit(CategoryModel c, String name) async {
    await repo.edit(c, name);
    sync();
  }

  Future<void> removeLocalOnly(CategoryModel c) => repo.removeLocalOnly(c);

  Future<void> removeEverywhere(CategoryModel c) async {
    await repo.removeEverywhere(c);
    sync();
  }
}
