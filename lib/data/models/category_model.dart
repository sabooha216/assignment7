import 'sync_status.dart';

class CategoryModel {
  /// المعرّف المحلي (ثابت دائمًا، يُستخدم كمفتاح في التخزين المحلي)
  final int localId;

  /// معرّف السيرفر (null إذا لم تُرسل بعد)
  final int? serverId;

  final String name;
  final DateTime? createAt;
  final SyncStatus status;

  CategoryModel({
    required this.localId,
    this.serverId,
    required this.name,
    this.createAt,
    this.status = SyncStatus.synced,
  });

  CategoryModel copyWith({
    int? serverId,
    String? name,
    DateTime? createAt,
    SyncStatus? status,
  }) =>
      CategoryModel(
        localId: localId,
        serverId: serverId ?? this.serverId,
        name: name ?? this.name,
        createAt: createAt ?? this.createAt,
        status: status ?? this.status,
      );

  /// من رد السيرفر (localId يُعطى عند الحفظ المحلي)
  factory CategoryModel.fromServer(Map<String, dynamic> json,
          {int localId = 0}) =>
      CategoryModel(
        localId: localId,
        serverId: json['id'] as int,
        name: json['name'] as String,
        createAt: json['createAt'] != null
            ? DateTime.tryParse(json['createAt'].toString())
            : null,
      );
}
