import '../utils/html_utils.dart';

class Category {
  final int id;
  final String name;
  final String slug;
  final int count;
  final int parent;
  final String description;

  Category({
    required this.id,
    required this.name,
    this.slug = '',
    required this.count,
    this.parent = 0,
    this.description = '',
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      name: unescape.convert((json['name'] as String?) ?? ''),
      slug: (json['slug'] as String?) ?? '',
      count: (json['count'] as int?) ?? 0,
      parent: (json['parent'] as int?) ?? 0,
      description: stripHtml((json['description'] as String?) ?? ''),
    );
  }
}
