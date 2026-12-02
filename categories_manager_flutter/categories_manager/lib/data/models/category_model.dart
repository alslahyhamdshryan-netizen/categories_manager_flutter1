import '../../domain/entities/category.dart';

class CategoryModel extends Category {
  const CategoryModel({required super.id, required super.name});
  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: json['id'] ?? json['categoryId'] ?? json['Id'],
    name: (json['name'] ?? json['categoryName'] ?? json['Name'] ?? '').toString());
  Map<String, dynamic> toJson() => {'name': name};
}
