import 'package:dio/dio.dart';
import '../models/category_model.dart';

class CategoryRepository {
  final Dio dio;
  CategoryRepository(this.dio);

  Future<List<CategoryModel>> getAll() async {
    final res = await dio.get('/api/Categories');
    return (res.data as List)
        .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> create(String name) =>
      dio.post('/api/Categories', data: {'name': name});

  Future<void> update(int id, String name) =>
      dio.put('/api/Categories/$id', data: {'id': id, 'name': name});

  Future<void> delete(int id) => dio.delete('/api/Categories/$id');
}