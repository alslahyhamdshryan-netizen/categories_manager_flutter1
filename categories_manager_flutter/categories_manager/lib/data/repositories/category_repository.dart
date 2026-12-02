import 'package:dio/dio.dart';
import '../../domain/entities/category.dart';
import '../models/category_model.dart';

class CategoryRepository {
  CategoryRepository(this._dio, this.path);
  final Dio _dio;
  final String path;

  Future<List<Category>> getAll() async {
    final response = await _dio.get(path);
    final raw = response.data is List ? response.data as List :
      (response.data is Map ? ((response.data['data'] ?? response.data['items'] ?? response.data['categories'] ?? []) as List) : <dynamic>[]);
    return raw.whereType<Map>().map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }
  Future<void> add(String name) async { await _dio.post(path, data: {'name': name}); }
  Future<void> update(dynamic id, String name) async { await _dio.put('$path/$id', data: {'id': id, 'name': name}); }
  Future<void> delete(dynamic id) async { await _dio.delete('$path/$id'); }
}
