import '../theme/rubrik_colors.dart';
import '../utils/constants.dart';
import '../utils/html_utils.dart';
import 'author.dart';

class Post {
  final int id;
  final String slug;
  final String title;
  final String excerpt;
  final String content;
  final String? imageUrl;
  final List<dynamic> tags; // Tag IDs for author identification
  final String link;
  final List<String> categories;
  final List<String> categorySlugs;
  final int commentCount;

  // Field v2.0 (Editorial & Headless WP)
  final String date;
  final bool sticky;
  final String commentStatus;
  final bool isPoetry;
  final bool isTranslation;
  final ContributorRef? contributor;
  final ContributorRef? translator;
  final String cleanExcerpt;
  final List<String> poetryLines;
  final String? primaryCategorySlug;
  final String? primaryCategoryName;

  Post({
    required this.id,
    this.slug = '',
    required this.title,
    required this.excerpt,
    required this.content,
    this.imageUrl,
    required this.tags,
    required this.link,
    required this.categories,
    this.categorySlugs = const [],
    this.commentCount = 0,
    this.date = '',
    this.sticky = false,
    this.commentStatus = 'open',
    this.isPoetry = false,
    this.isTranslation = false,
    this.contributor,
    this.translator,
    String? cleanExcerpt,
    List<String>? poetryLines,
    this.primaryCategorySlug,
    this.primaryCategoryName,
  })  : cleanExcerpt = cleanExcerpt ?? extractCleanExcerpt(excerpt, content),
        poetryLines = poetryLines ??
            (isPoetry ? extractPoetryPreview(content, maxLines: 4) : const []);

  /// Format kredit penulis & penerjemah:
  /// - Karya biasa: "Nama Penulis"
  /// - Terjemahan: "Penulis Asli, terj. Penerjemah"
  String get bylineText {
    if (contributor == null) return '';
    if (translator != null) {
      return '${contributor!.name}, terj. ${translator!.name}';
    }
    return contributor!.name;
  }

  /// Kategori utama untuk badge rubrik
  String? get displayCategoryName =>
      primaryCategoryName ?? (categories.isNotEmpty ? categories.first : null);

  /// URL publik yang selalu dinormalisasi ke https://www.bacapetra.co
  String get publicUrl => AppConstants.normalizePublicUrl(link, slug: slug);

  Post copyWith({
    int? commentCount,
    bool? sticky,
  }) {
    return Post(
      id: id,
      slug: slug,
      title: title,
      excerpt: excerpt,
      content: content,
      imageUrl: imageUrl,
      tags: tags,
      link: link,
      categories: categories,
      categorySlugs: categorySlugs,
      commentCount: commentCount ?? this.commentCount,
      date: date,
      sticky: sticky ?? this.sticky,
      commentStatus: commentStatus,
      isPoetry: isPoetry,
      isTranslation: isTranslation,
      contributor: contributor,
      translator: translator,
      cleanExcerpt: cleanExcerpt,
      poetryLines: poetryLines,
      primaryCategorySlug: primaryCategorySlug,
      primaryCategoryName: primaryCategoryName,
    );
  }

  factory Post.fromJson(Map<String, dynamic> json) {
    final embedded = json['_embedded'] as Map<String, dynamic>?;

    // 1. Featured Image (prefer large/medium_large agar hemat kuota, fallback source_url)
    String? imageUrl;
    final mediaList = embedded?['wp:featuredmedia'] as List?;
    if (mediaList != null && mediaList.isNotEmpty && mediaList[0] is Map) {
      final media = mediaList[0] as Map<String, dynamic>;
      final sizes = media['media_details']?['sizes'] as Map<String, dynamic>?;
      imageUrl = (sizes?['medium_large']?['source_url'] as String?) ??
          (sizes?['large']?['source_url'] as String?) ??
          (media['source_url'] as String?);
    }

    // 2. Extract categories & tags from _embedded['wp:term']
    final categories = <String>[];
    final categorySlugs = <String>[];
    final categoryMaps = <Map<String, dynamic>>[];
    final tagMaps = <Map<String, dynamic>>[];

    final termGroups = embedded?['wp:term'] as List?;
    if (termGroups != null) {
      for (final group in termGroups) {
        if (group is! List) continue;
        for (final item in group) {
          if (item is! Map<String, dynamic>) continue;
          final taxonomy = item['taxonomy'] as String?;
          final slug = (item['slug'] as String?) ?? '';
          if (taxonomy == 'category' && slug != 'uncategorized') {
            final name = unescape.convert((item['name'] as String?) ?? '');
            categories.add(name);
            categorySlugs.add(slug);
            categoryMaps.add(item);
          } else if (taxonomy == 'post_tag') {
            tagMaps.add(item);
          }
        }
      }
    }

    // Prefer child category as primary category (lebih spesifik, mis. "Cerpen Terjemahan")
    Map<String, dynamic>? primaryCat;
    for (final c in categoryMaps) {
      if (((c['parent'] as int?) ?? 0) > 0) {
        primaryCat = c;
        break;
      }
    }
    primaryCat ??= categoryMaps.isNotEmpty ? categoryMaps.first : null;

    final isPoetry = categorySlugs.any(RubrikColors.isPoetrySlug);
    final isTranslation = categorySlugs.any(RubrikColors.isTranslationSlug);

    final rawTitle = (json['title']?['rendered'] as String?) ?? '';
    final plainTitle = stripHtml(rawTitle);
    final rawExcerpt = (json['excerpt']?['rendered'] as String?) ?? '';
    final rawContent = (json['content']?['rendered'] as String?) ?? '';

    // 3. Extract Contributor & Translator (ported from web src/lib/wp-rest.ts)
    final extracted = _extractContributors(
      contentHtml: rawContent,
      tagMaps: tagMaps,
      isTranslation: isTranslation,
      plainTitle: plainTitle,
      embeddedAuthors: embedded?['author'] as List?,
    );

    final slug = (json['slug'] as String?) ?? '';
    final normalizedLink = AppConstants.normalizePublicUrl(
      json['link'] as String?,
      slug: slug,
    );

    return Post(
      id: json['id'] as int,
      slug: slug,
      title: rawTitle,
      excerpt: rawExcerpt,
      content: rawContent,
      imageUrl: imageUrl,
      tags: (json['tags'] as List?) ?? [],
      link: normalizedLink,
      categories: categories,
      categorySlugs: categorySlugs,
      commentCount: (json['comment_count'] as int?) ?? 0,
      date: (json['date'] as String?) ?? '',
      sticky: (json['sticky'] as bool?) ?? false,
      commentStatus: (json['comment_status'] as String?) ?? 'open',
      isPoetry: isPoetry,
      isTranslation: isTranslation,
      contributor: extracted.contributor,
      translator: extracted.translator,
      cleanExcerpt: extractCleanExcerpt(rawExcerpt, rawContent, maxLength: 170),
      poetryLines:
          isPoetry ? extractPoetryPreview(rawContent, maxLines: 4) : const [],
      primaryCategorySlug: primaryCat?['slug'] as String?,
      primaryCategoryName: primaryCat != null
          ? unescape.convert((primaryCat['name'] as String?) ?? '')
          : null,
    );
  }

  static ({ContributorRef? contributor, ContributorRef? translator})
      _extractContributors({
    required String contentHtml,
    required List<Map<String, dynamic>> tagMaps,
    required bool isTranslation,
    required String plainTitle,
    required List? embeddedAuthors,
  }) {
    final authorTags = tagMaps.where((t) {
      final slug = ((t['slug'] as String?) ?? '').toLowerCase();
      return slug.isNotEmpty && !RubrikColors.nonAuthorTagSlugs.contains(slug);
    }).toList();

    ContributorRef toRef(Map<String, dynamic> tag) => ContributorRef(
          id: tag['id'] as int?,
          name: unescape.convert((tag['name'] as String?) ?? ''),
          slug: (tag['slug'] as String?) ?? '',
          isTag: true,
        );

    if (isTranslation && authorTags.length >= 2) {
      final olehMatch = RegExp(
        r'''Oleh:\s*<a\b[^>]*href=["'][^"']*\/(?:tag|penulis)\/([^/"']+)\/?["']''',
        caseSensitive: false,
      ).firstMatch(contentHtml);
      final olehSlug = olehMatch?.group(1)?.toLowerCase();
      final titleLower = plainTitle.toLowerCase();

      Map<String, dynamic>? translatorTag;
      if (olehSlug != null) {
        for (final t in authorTags) {
          if (((t['slug'] as String?) ?? '').toLowerCase() == olehSlug) {
            translatorTag = t;
            break;
          }
        }
      }

      Map<String, dynamic>? originalTag;
      for (final t in authorTags) {
        if (t == translatorTag) continue;
        final name = unescape.convert((t['name'] as String?) ?? '').toLowerCase();
        if (name.isNotEmpty && titleLower.contains(name)) {
          originalTag = t;
          break;
        }
      }

      if (originalTag == null && translatorTag != null) {
        originalTag = authorTags.firstWhere(
          (t) => t != translatorTag,
          orElse: () => authorTags.first,
        );
      }
      if (translatorTag == null && originalTag != null) {
        translatorTag = authorTags.firstWhere(
          (t) => t != originalTag,
          orElse: () => authorTags.last,
        );
      }

      if (originalTag != null &&
          translatorTag != null &&
          originalTag != translatorTag) {
        return (
          contributor: toRef(originalTag),
          translator: toRef(translatorTag),
        );
      }
    }

    if (authorTags.isNotEmpty) {
      return (contributor: toRef(authorTags.first), translator: null);
    }

    if (embeddedAuthors != null &&
        embeddedAuthors.isNotEmpty &&
        embeddedAuthors.first is Map<String, dynamic>) {
      final wpAuthor = embeddedAuthors.first as Map<String, dynamic>;
      return (
        contributor: ContributorRef(
          id: wpAuthor['id'] as int?,
          name: unescape.convert((wpAuthor['name'] as String?) ?? 'Redaksi Bacapetra'),
          slug: (wpAuthor['slug'] as String?) ?? 'bacapetra-co',
          isTag: false,
        ),
        translator: null,
      );
    }

    return (contributor: null, translator: null);
  }
}
