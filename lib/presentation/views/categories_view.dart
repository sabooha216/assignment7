import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) => c.load());
  }

  Future<void> _showDialog({int? id, String? current}) async {
    final ctrl = TextEditingController(text: current);
    await Get.defaultDialog(
      title: id == null ? 'إضافة قسم' : 'تعديل القسم',
      content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'اسم القسم')),
      textConfirm: 'حفظ',
      textCancel: 'إلغاء',
      onConfirm: () {
        final name = ctrl.text.trim();
        if (name.isEmpty) return;
        id == null ? c.add(name) : c.edit(id, name);
        Get.back();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأقسام'), actions: [
        IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Get.find<AuthController>().logout()),
      ]),
      floatingActionButton: FloatingActionButton(
          onPressed: () => _showDialog(), child: const Icon(Icons.add)),
      body: Obx(() {
        if (c.isLoading.value && c.categories.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (c.error.value != null) {
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(c.error.value!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 8),
              ElevatedButton(onPressed: c.load, child: const Text('إعادة')),
            ]),
          );
        }
        return RefreshIndicator(
          onRefresh: c.load,
          child: c.categories.isEmpty
              ? ListView(children: const [
                  SizedBox(height: 200),
                  Center(child: Text('لا توجد أقسام')),
                ])
              : ListView.builder(
                  itemCount: c.categories.length,
                  itemBuilder: (_, i) {
                    final cat = c.categories[i];
                    return ListTile(
                      title: Text(cat.name),
                      subtitle: Text('#${cat.id}'),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () =>
                                _showDialog(id: cat.id, current: cat.name)),
                        IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => c.remove(cat.id)),
                      ]),
                    );
                  },
                ),
        );
      }),
    );
  }
}