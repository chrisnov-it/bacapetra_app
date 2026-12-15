import '../utils/html_utils.dart';

/// Referensi ringan penulis/penerjemah yang melekat pada sebuah Post.
class ContributorRef {
  final int? id;
  final String name;
  final String slug;
  final bool isTag;

  const ContributorRef({
    this.id,
    required this.name,
    required this.slug,
    this.isTag = true,
  });
}

/// Model profil lengkap Penulis (berasal dari WordPress `post_tag`).
class Author {
  final int id;
  final String name;
  final String slug;
  final int count;
  final String description;
  final String? photoUrl;
  final String bioHtml;
  final String bioPlain;

  Author({
    required this.id,
    required this.name,
    required this.slug,
    required this.count,
    this.description = '',
    this.photoUrl,
    this.bioHtml = '',
    this.bioPlain = '',
  });

  bool get hasBio => bioPlain.isNotEmpty;

  factory Author.fromJson(Map<String, dynamic> json) {
    final rawDescription = (json['description'] as String?) ?? '';
    final parsed = parseAuthorTagDescription(rawDescription);

    return Author(
      id: json['id'] as int,
      name: unescape.convert((json['name'] as String?) ?? ''),
      slug: (json['slug'] as String?) ?? '',
      count: (json['count'] as int?) ?? 0,
      description: rawDescription,
      photoUrl: parsed.photoUrl,
      bioHtml: parsed.bioHtml,
      bioPlain: parsed.bioPlain,
    );
  }
}
