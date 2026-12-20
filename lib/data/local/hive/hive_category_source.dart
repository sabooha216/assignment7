import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';

import '../../models/category_model.dart';
import '../../models/sync_status.dart';
import '../category_local_source.dart';

class HiveCategorySource implements CategoryLocalSource {
  static const _boxName = 'categories_box';
  late Box _box;
  final _controller = StreamController<List<CategoryModel>>.broadcast();

  @override
  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(_boxName);
  }

  CategoryModel _fromMap(int key, Map m) => CategoryModel(
        localId: key,
        serverId: m['serverId'] as int?,
        name: m['name'] as String,
        createAt: m['createAt'] != null
            ? DateTime.tryParse(m['createAt'] as String)
            : null,
        status: SyncStatus.values[m['status'] as int],
      );

  Map<String, dynamic> _toMap(CategoryModel c) => {
        'serverId': c.serverId,
        'name': c.name,
        'createAt': c.createAt?.toIso8601String(),
        'status': c.status.index,
      };

  List<CategoryModel> _all() => _box.keys
      .map((k) => _fromMap(k as int, Map.from(_box.get(k) as Map)))
      .toList();

  void _emit() => _controller.add(
      _all().where((c) => c.status != SyncStatus.pendingDelete).toList());

  @override
  Stream<List<CategoryModel>> watchVisible() async* {
    yield _all().where((c) => c.status != SyncStatus.pendingDelete).toList();
    yield* _controller.stream;
  }

  @override
  Future<List<CategoryModel>> getAll() async => _all();

  @override
  Future<List<CategoryModel>> getByStatus(SyncStatus status) async =>
      _all().where((c) => c.status == status).toList();

  @override
  Future<int> insert(String name, SyncStatus status,
      {int? serverId, DateTime? createAt}) async {
    final key = await _box.add({
      'serverId': serverId,
      'name': name,
      'createAt': createAt?.toIso8601String(),
      'status': status.index,
    });
    _emit();
    return key;
  }

  @override
  Future<void> update(CategoryModel c) async {
    await _box.put(c.localId, _toMap(c));
    _emit();
  }

  @override
  Future<void> deleteByLocalId(int localId) async {
    await _box.delete(localId);
    _emit();
  }

  @override
  Future<void> clear() async {
    await _box.clear();
    _emit();
  }
}
