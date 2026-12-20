import 'package:drift/drift.dart';

import '../../models/category_model.dart';
import '../../models/sync_status.dart';
import '../category_local_source.dart';
import 'app_database.dart';

class DriftCategorySource implements CategoryLocalSource {
  final AppDatabase db;
  DriftCategorySource(this.db);

  CategoryModel _map(CategoriesTableData r) => CategoryModel(
        localId: r.localId,
        serverId: r.serverId,
        name: r.name,
        createAt: r.createAt,
        status: SyncStatus.values[r.status],
      );

  @override
  Future<void> init() async {}

  @override
  Stream<List<CategoryModel>> watchVisible() {
    final q = db.select(db.categoriesTable)
      ..where((t) => t.status.equals(SyncStatus.pendingDelete.index).not());
    return q.watch().map((rows) => rows.map(_map).toList());
  }

  @override
  Future<List<CategoryModel>> getAll() async =>
      (await db.select(db.categoriesTable).get()).map(_map).toList();

  @override
  Future<List<CategoryModel>> getByStatus(SyncStatus status) async {
    final q = db.select(db.categoriesTable)
      ..where((t) => t.status.equals(status.index));
    return (await q.get()).map(_map).toList();
  }

  @override
  Future<int> insert(String name, SyncStatus status,
      {int? serverId, DateTime? createAt}) {
    return db.into(db.categoriesTable).insert(CategoriesTableCompanion.insert(
          name: name,
          status: status.index,
          serverId: Value(serverId),
          createAt: Value(createAt),
        ));
  }

  @override
  Future<void> update(CategoryModel c) async {
    await (db.update(db.categoriesTable)
          ..where((t) => t.localId.equals(c.localId)))
        .write(CategoriesTableCompanion(
      serverId: Value(c.serverId),
      name: Value(c.name),
      createAt: Value(c.createAt),
      status: Value(c.status.index),
    ));
  }

  @override
  Future<void> deleteByLocalId(int localId) async {
    await (db.delete(db.categoriesTable)
          ..where((t) => t.localId.equals(localId)))
        .go();
  }

  @override
  Future<void> clear() async => db.delete(db.categoriesTable).go();
}
