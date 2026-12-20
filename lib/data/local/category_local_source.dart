import '../models/category_model.dart';
import '../models/sync_status.dart';

abstract class CategoryLocalSource {
  Future<void> init();

  /// كل السجلات ما عدا pendingDelete (للعرض)
  Stream<List<CategoryModel>> watchVisible();

  Future<List<CategoryModel>> getAll();
  Future<List<CategoryModel>> getByStatus(SyncStatus status);

  /// يضيف سجلًا جديدًا ويرجّع الـ localId
  Future<int> insert(String name, SyncStatus status,
      {int? serverId, DateTime? createAt});

  Future<void> update(CategoryModel category);
  Future<void> deleteByLocalId(int localId);
  Future<void> clear();
}
