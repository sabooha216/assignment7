class CategoryModel {
  final int id;
  final String name;
  final DateTime? createAt;

  CategoryModel({required this.id, required this.name, this.createAt});

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as int,
        name: json['name'] as String,
        createAt: json['createAt'] != null
            ? DateTime.tryParse(json['createAt'].toString())
            : null,
      );
}