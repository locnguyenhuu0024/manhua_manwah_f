// lib/models/category.dart
class Category {
  final String sId;
  final String name;
  final String slug;

  Category({
    required this.sId,
    required this.name,
    required this.slug,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      sId: json['_id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
    );
  }
}