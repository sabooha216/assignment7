import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/category_model.dart';
import '../../data/models/sync_status.dart';
import '../controllers/auth_controller.dart';
import '../controllers/category_controller.dart';

class CategoriesView extends StatefulWidget {
  const CategoriesView({super.key});

  @override
  State<CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<CategoriesView> {
  final c = Get.find<CategoryController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => c.sync());
  }

  Color _color(SyncStatus s) => switch (s) {
        SyncStatus.synced => Colors.green,
        SyncStatus.pendingCreate => Colors.blue,
        SyncStatus.pendingUpdate => Colors.amber.shade800,
        SyncStatus.pendingDelete => Colors.red,
      };

  String _label(SyncStatus s) => switch (s) {
        SyncStatus.synced => 'متزامن',
        SyncStatus.pendingCreate => 'بانتظار الإضافة',
        SyncStatus.pendingUpdate => 'بانتظار التعديل',
        SyncStatus.pendingDelete => 'بانتظار الحذف',
      };

  Future<void> _showDialog({CategoryModel? item}) async {
    final ctrl = TextEditingController(text: item?.name);
    await Get.defaultDialog(
      title: item == null ? 'إضافة قسم' : 'تعديل القسم',
      content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'اسم القسم')),
      textConfirm: 'حفظ',
      textCancel: 'إلغاء',
      onConfirm: () {
        final name = ctrl.text.trim();
        if (name.isEmpty) return;
        item == null ? c.add(name) : c.edit(item, name);
        Get.back();
      },
    );
  }

  Future<void> _confirmDelete(CategoryModel item) async {
    await Get.defaultDialog(
      title: 'حذف "${item.name}"',
      middleText: 'اختر نوع الحذف:',
      actions: [
        TextButton(
          onPressed: () {
            c.removeLocalOnly(item);
            Get.back();
          },
          child: const Text('إزالة من الهاتف فقط'),
        ),
        TextButton(
          onPressed: () {
            c.removeEverywhere(item);
            Get.back();
          },
          child: const Text('حذف نهائي',
              style: TextStyle(color: Colors.red)),
        ),
        TextButton(onPressed: Get.back, child: const Text('إلغاء')),
      ],
    );
  }

  Widget _stat(String label, int value, Color color) => Column(
        children: [
          Text('$value',
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأقسام'), actions: [
        Obx(() => c.isSyncing.value
            ? const Padding(
                padding: EdgeInsets.all(14),
                child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2)))
            : IconButton(
                icon: const Icon(Icons.sync), onPressed: c.refreshAll)),
        IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Get.find<AuthController>().logout()),
      ]),
      floatingActionButton: FloatingActionButton(
          onPressed: () => _showDialog(), child: const Icon(Icons.add)),
      body: Column(children: [
        Obx(() => Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              color: Colors.grey.shade100,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _stat('الكل', c.categories.length, Colors.black87),
                  _stat('متزامن', c.syncedCount, Colors.green),
                  _stat('معلّق', c.pendingCount, Colors.amber.shade800),
                ],
              ),
            )),
        Expanded(
          child: Obx(() {
            if (c.error.value != null && c.categories.isEmpty) {
              return Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(c.error.value!,
                      style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 8),
                  ElevatedButton(
                      onPressed: c.refreshAll, child: const Text('إعادة')),
                ]),
              );
            }
            return RefreshIndicator(
              onRefresh: c.refreshAll,
              child: c.categories.isEmpty
                  ? ListView(children: [
                      const SizedBox(height: 200),
                      Center(
                          child: Text(c.isSyncing.value
                              ? 'جارٍ التحميل...'
                              : 'لا توجد أقسام')),
                    ])
                  : ListView.builder(
                      itemCount: c.categories.length,
                      itemBuilder: (_, i) {
                        final cat = c.categories[i];
                        return ListTile(
                          leading: CircleAvatar(
                              radius: 6,
                              backgroundColor: _color(cat.status)),
                          title: Text(cat.name),
                          subtitle: Text(_label(cat.status),
                              style: TextStyle(color: _color(cat.status))),
                          trailing:
                              Row(mainAxisSize: MainAxisSize.min, children: [
                            IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () => _showDialog(item: cat)),
                            IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () => _confirmDelete(cat)),
                          ]),
                        );
                      },
                    ),
            );
          }),
        ),
      ]),
    );
  }
}
