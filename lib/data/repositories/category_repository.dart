import 'package:dio/dio.dart';

import '../local/category_local_source.dart';
import '../models/category_model.dart';
import '../models/sync_status.dart';

class CategoryRepository {
  final Dio dio;
  final CategoryLocalSource local;
  CategoryRepository(this.dio, this.local);

  Stream<List<CategoryModel>> watch() => local.watchVisible();

  bool _is4xx(Object e) =>
      e is DioException &&
      (e.response?.statusCode ?? 0) >= 400 &&
      (e.response?.statusCode ?? 0) < 500 &&
      e.response?.statusCode != 401;

  // ---------- العمليات المحلية أولًا ----------
  Future<void> add(String name) async {
    await local.insert(name, SyncStatus.pendingCreate);
  }

  Future<void> edit(CategoryModel c, String name) async {
    final status = c.status == SyncStatus.pendingCreate
        ? SyncStatus.pendingCreate
        : SyncStatus.pendingUpdate;
    await local.update(c.copyWith(name: name, status: status));
  }

  /// حذف من الهاتف فقط (السيرفر يبقى)
  Future<void> removeLocalOnly(CategoryModel c) =>
      local.deleteByLocalId(c.localId);

  /// حذف نهائي: لو ما انرسل للسيرفر نحذفه محليًا، وإلا نعلّمه للحذف
  Future<void> removeEverywhere(CategoryModel c) async {
    if (c.serverId == null) {
      await local.deleteByLocalId(c.localId);
    } else {
      await local.update(c.copyWith(status: SyncStatus.pendingDelete));
    }
  }

  // ---------- المزامنة ----------
  /// المرحلة 1: Push — المرحلة 2: Pull & Merge
  Future<void> sync() async {
    await _push();
    await _pull();
  }

  Future<void> _push() async {
    // إنشاء
    for (final c in await local.getByStatus(SyncStatus.pendingCreate)) {
      try {
        final res = await dio.post('/api/Categories', data: {'name': c.name});
        final data = res.data;
        if (data is Map<String, dynamic> && data['id'] != null) {
          await local.update(c.copyWith(
            serverId: data['id'] as int,
            status: SyncStatus.synced,
          ));
        } else {
          // السيرفر ما رجّع id: نعلّمه synced ويُصحّح في Pull
          await local.update(c.copyWith(status: SyncStatus.synced));
        }
      } catch (e) {
        if (_is4xx(e)) {
          await local.deleteByLocalId(c.localId); // Rollback
        }
        // غير ذلك (شبكة/500): يبقى pending للمحاولة لاحقًا
      }
    }

    // تعديل
    for (final c in await local.getByStatus(SyncStatus.pendingUpdate)) {
      if (c.serverId == null) continue;
      try {
        await dio.put('/api/Categories/${c.serverId}',
            data: {'id': c.serverId, 'name': c.name});
        await local.update(c.copyWith(status: SyncStatus.synced));
      } catch (e) {
        if (_is4xx(e)) {
          // Rollback: نرجّع الاسم القديم من السيرفر في Pull
          await local.update(c.copyWith(status: SyncStatus.synced));
        }
      }
    }

    // حذف
    for (final c in await local.getByStatus(SyncStatus.pendingDelete)) {
      if (c.serverId == null) {
        await local.deleteByLocalId(c.localId);
        continue;
      }
      try {
        await dio.delete('/api/Categories/${c.serverId}');
        await local.deleteByLocalId(c.localId);
      } catch (e) {
        if (_is4xx(e)) {
          // 404 = محذوف أصلًا، غيره: Rollback
          final code = (e as DioException).response?.statusCode;
          if (code == 404) {
            await local.deleteByLocalId(c.localId);
          } else {
            await local.update(c.copyWith(status: SyncStatus.synced));
          }
        }
      }
    }
  }

  Future<void> _pull() async {
    final res = await dio.get('/api/Categories');
    final remote = (res.data as List)
        .map((e) => CategoryModel.fromServer(e as Map<String, dynamic>))
        .toList();

    final localAll = await local.getAll();
    final byServerId = {
      for (final c in localAll)
        if (c.serverId != null) c.serverId!: c
    };
    final remoteIds = remote.map((r) => r.serverId).toSet();

    // إضافة/تحديث من السيرفر (لا نلمس السجلات المعلّقة)
    for (final r in remote) {
      final existing = byServerId[r.serverId];
      if (existing == null) {
        await local.insert(r.name, SyncStatus.synced,
            serverId: r.serverId, createAt: r.createAt);
      } else if (existing.status == SyncStatus.synced) {
        await local.update(
            existing.copyWith(name: r.name, createAt: r.createAt));
      }
    }

    // سجلات synced اختفت من السيرفر = انحذفت هناك
    for (final c in localAll) {
      if (c.status == SyncStatus.synced &&
          c.serverId != null &&
          !remoteIds.contains(c.serverId)) {
        await local.deleteByLocalId(c.localId);
      }
    }
  }
}
