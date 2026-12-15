import 'package:html_unescape/html_unescape.dart';

final unescape = HtmlUnescape();

/// Menghapus semua tag HTML dan menormalkan spasi.
String stripHtml(String html) {
  if (html.isEmpty) return '';
  final withoutScripts = html
      .replaceAll(RegExp(r'<script[\s\S]*?<\/script>', caseSensitive: false), ' ')
      .replaceAll(RegExp(r'<style[\s\S]*?<\/style>', caseSensitive: false), ' ');
  final stripped = withoutScripts
      .replaceAll(RegExp(r'<[^>]+>'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return unescape.convert(stripped);
}

/// Memotong teks dengan rapi di batas kata.
String truncateText(String text, {int maxLength = 160}) {
  final clean = text.trim();
  if (clean.length <= maxLength) return clean;
  final sliced = clean.substring(0, maxLength);
  final lastSpace = sliced.lastIndexOf(' ');
  final cut = lastSpace > 40 ? sliced.substring(0, lastSpace) : sliced;
  return '${cut.trim()}…';
}

/// Estimasi waktu baca dalam bahasa Indonesia.
/// Puisi dibaca lebih perlahan (130 kpm), prosa/esai ~210 kpm.
String calculateReadingTime(
  String htmlContent, {
  int wordsPerMinute = 200,
  bool isPoetry = false,
}) {
  try {
    final plainText = stripHtml(htmlContent);
    final words = plainText
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    final wordCount = words.length;

    if (wordCount == 0) return '1 mnt baca';

    final effectiveWpm = isPoetry ? 130 : wordsPerMinute;
    final readingTimeMinutes = (wordCount / effectiveWpm).ceil().clamp(1, 999);

    if (readingTimeMinutes < 60) {
      return '$readingTimeMinutes mnt baca';
    } else {
      final hours = readingTimeMinutes ~/ 60;
      final remainingMinutes = readingTimeMinutes % 60;
      if (remainingMinutes == 0) {
        return '$hours jam baca';
      }
      return '$hours jam $remainingMinutes mnt baca';
    }
  } catch (_) {
    return '3 mnt baca';
  }
}

const List<String> _bulanPendek = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

const List<String> _bulanPanjang = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// Format tanggal ISO WP menjadi format Indonesia (mis. "15 Des 2026" atau "15 Desember 2026").
String formatIndonesianDate(String? isoDate, {bool short = true}) {
  if (isoDate == null || isoDate.trim().isEmpty) return '';
  final dt = DateTime.tryParse(isoDate.trim());
  if (dt == null) return isoDate.length >= 10 ? isoDate.substring(0, 10) : isoDate;
  final monthList = short ? _bulanPendek : _bulanPanjang;
  final monthName = monthList[(dt.month - 1).clamp(0, 11)];
  return '${dt.day} $monthName ${dt.year}';
}

/// Mengekstrak cuplikan bersih yang tidak pernah membocorkan blok "Oleh: ... | bio".
/// Porting langsung dari web Next.js (`src/lib/html.ts`).
String extractCleanExcerpt(
  String excerptHtml,
  String contentHtml, {
  int maxLength = 170,
}) {
  final raw = stripHtml(excerptHtml);
  if (raw.isNotEmpty) {
    final beforeOleh = raw
        .split(RegExp(r'\s*Oleh:\s*', caseSensitive: false))
        .first
        .replaceAll(RegExp(r'\|\s*$'), '')
        .trim();
    if (beforeOleh.length >= 25) {
      return truncateText(beforeOleh, maxLength: maxLength);
    }
  }

  // Fallback: ambil paragraf substantif pertama setelah blok bio <hr />
  if (contentHtml.isNotEmpty) {
    final hrParts = contentHtml.split(RegExp(r'<hr\s*\/?>', caseSensitive: false));
    final bodyPart = hrParts.length >= 3
        ? hrParts.sublist(2).join(' ')
        : (hrParts.isNotEmpty ? hrParts.last : contentHtml);
    final bodyPlain = stripHtml(bodyPart)
        .replaceFirst(RegExp(r'^Oleh:\s*[^|]+\|\s*', caseSensitive: false), '')
        .trim();
    if (bodyPlain.isNotEmpty) {
      return truncateText(bodyPlain, maxLength: maxLength);
    }
  }

  return truncateText(
    raw.replaceAll(RegExp(r'\s*Oleh:[\s\S]*$', caseSensitive: false), '').trim(),
    maxLength: maxLength,
  );
}

/// Mengekstrak 3–4 larik pertama puisi (menjaga jeda baris) dengan melewati
/// teaser redaksi dan blok "Oleh: ... | bio".
List<String> extractPoetryPreview(String contentHtml, {int maxLines = 4}) {
  if (contentHtml.isEmpty) return const [];

  final hrParts = contentHtml.split(RegExp(r'<hr\s*\/?>', caseSensitive: false));
  final bodyHtml = hrParts.length >= 3 ? hrParts.sublist(2).join('\n') : contentHtml;

  final pRegex = RegExp(r'<p\b[^>]*>([\s\S]*?)<\/p>', caseSensitive: false);
  final pMatches = pRegex.allMatches(bodyHtml).toList();

  RegExpMatch? stanzaMatch;
  for (final m in pMatches) {
    final inner = m.group(1) ?? '';
    if (RegExp(r'<br\s*\/?>', caseSensitive: false).hasMatch(inner) &&
        !RegExp(r'Oleh:', caseSensitive: false).hasMatch(inner)) {
      stanzaMatch = m;
      break;
    }
  }

  stanzaMatch ??= pMatches.cast<RegExpMatch?>().firstWhere(
    (m) {
      if (m == null) return false;
      final plain = stripHtml(m.group(1) ?? '');
      return plain.length > 15 &&
          !RegExp(r'Oleh:|Ilustrasi', caseSensitive: false).hasMatch(plain);
    },
    orElse: () => null,
  );

  if (stanzaMatch == null) return const [];

  final inner = stanzaMatch.group(1) ?? '';
  final lines = inner
      .replaceAll(RegExp(r'<br\s*\/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .split('\n')
      .map((line) => unescape.convert(line).trim())
      .where((line) => line.isNotEmpty)
      .toList();

  if (lines.isEmpty) return const [];
  return lines.take(maxLines).toList();
}

/// Data biografi & potret penulis hasil parsing `tag.description`.
class AuthorBioData {
  final String? photoUrl;
  final String bioHtml;
  final String bioPlain;

  const AuthorBioData({
    required this.photoUrl,
    required this.bioHtml,
    required this.bioPlain,
  });

  bool get hasBio => bioPlain.isNotEmpty;
}

/// Mem-parsing `tag.description` milik 447+ penulis Bacapetra yang berisi
/// `<img ...>` potret (150x150) + biografi HTML.
AuthorBioData parseAuthorTagDescription(String? rawHtml) {
  if (rawHtml == null || rawHtml.trim().isEmpty) {
    return const AuthorBioData(photoUrl: null, bioHtml: '', bioPlain: '');
  }

  final imgMatch = RegExp(
    r'''<img\b[^>]*\bsrc=["']([^"']+)["'][^>]*>''',
    caseSensitive: false,
  ).firstMatch(rawHtml);
  final photoUrl = imgMatch?.group(1)?.trim();

  var cleaned = rawHtml
      .replaceAll(
        RegExp(
          r'<p[^>]*>\s*(?:<a\b[^>]*>\s*)?<img\b[^>]*>(?:\s*<\/a>)?\s*<\/p>',
          caseSensitive: false,
        ),
        '',
      )
      .replaceAll(
        RegExp(r'(?:<a\b[^>]*>\s*)?<img\b[^>]*>(?:\s*<\/a>)?', caseSensitive: false),
        '',
      )
      .replaceAll(
        RegExp(r'\s*text-align:\s*(?:center|left|right|justify);?', caseSensitive: false),
        '',
      )
      .replaceAll(RegExp(r'\s*style="\s*"', caseSensitive: false), '')
      .trim();

  if (cleaned.isNotEmpty && !RegExp(r'<p\b', caseSensitive: false).hasMatch(cleaned)) {
    cleaned = '<p>${cleaned.replaceAll(RegExp(r'\r?\n\s*\r?\n'), '</p><p>')}</p>';
  }

  final bioHtml = processWpContentForApp(cleaned);
  final bioPlain = stripHtml(cleaned);

  return AuthorBioData(
    photoUrl: photoUrl,
    bioHtml: bioHtml,
    bioPlain: bioPlain,
  );
}

/// Menormalkan konten HTML WordPress untuk rendering optimal di Flutter (Light & Dark Mode):
/// - Menghapus inline color keras (#999, #000, #333, dll) yang merusak kontras Dark Mode
/// - Menghapus pipe `|` tersisa pada byline `Oleh: <a ...>Penulis</a> |`
/// - Menggabungkan blok thumbnail galeri klasik menjadi `<wp-gallery>` agar bisa dirender dalam Grid 2–3 kolom
/// - Mempertahankan indentasi underscore pada puisi menjadi `&nbsp;`
String processWpContentForApp(String html, {bool isPoetry = false}) {
  if (html.isEmpty) return '';

  var out = html;

  // 1. Hapus inline color yang bertabrakan dengan tema Light/Dark Mode
  out = out.replaceAllMapped(
    RegExp(
      r'style="([^"]*?)color:\s*(?:#999999|#999|#888888|#888|#777777|#666666|#000000|#000|#333333|#222222|rgb\(\s*153\s*,\s*153\s*,\s*153\s*\)|rgb\(\s*0\s*,\s*0\s*,\s*0\s*\));?([^"]*)"',
      caseSensitive: false,
    ),
    (m) {
      final rest = '${m.group(1) ?? ''}${m.group(2) ?? ''}'.trim();
      return rest.isNotEmpty ? 'style="$rest"' : '';
    },
  );

  // 2. Bersihkan pipe "|" liar di byline "Oleh: Nama |"
  out = out.replaceAllMapped(
    RegExp(
      r'(Oleh:[\s\u00a0]*(?:<a\b[^>]*>[\s\S]*?<\/a>|[^<|]+?))[\s\u00a0]*(?:&nbsp;)*\|[\s\u00a0]*(?:&nbsp;)*(?=<\/strong>|<\/p>|<\/em>|<br)',
      caseSensitive: false,
    ),
    (m) => m.group(1) ?? m.group(0)!,
  );

  // 3. Gabungkan paragraf-paragraf berisi thumbnail foto saja menjadi <wp-gallery>
  bool isThumbOnlyParagraph(String inner) {
    if (!RegExp(r'<img\b[^>]*class="[^"]*(?:size-thumbnail|alignleft|wp-image)[^"]*"',
            caseSensitive: false)
        .hasMatch(inner)) {
      return false;
    }
    final withoutMedia = inner
        .replaceAll(RegExp(r'<a\b[^>]*>\s*<img\b[^>]*>\s*<\/a>', caseSensitive: false), '')
        .replaceAll(RegExp(r'<img\b[^>]*>', caseSensitive: false), '')
        .replaceAll(RegExp(r'<br\s*\/?>', caseSensitive: false), '')
        .replaceAll(RegExp(r'&nbsp;', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s+'), '');
    return withoutMedia.isEmpty;
  }

  out = out.replaceAllMapped(
    RegExp(r'(?:<p\b[^>]*>[\s\S]*?<\/p>\s*){2,}', caseSensitive: false),
    (blockMatch) {
      final block = blockMatch.group(0)!;
      final parts = RegExp(r'<p\b[^>]*>([\s\S]*?)<\/p>', caseSensitive: false)
          .allMatches(block)
          .toList();
      if (parts.isEmpty) return block;

      final outputChunks = <String>[];
      final galleryBuffer = <String>[];

      void flushGallery() {
        if (galleryBuffer.isEmpty) return;
        final combined = galleryBuffer.join('');
        final tiles = RegExp(
          r'<a\b[^>]*>\s*<img\b[^>]*>\s*<\/a>|<img\b[^>]*>',
          caseSensitive: false,
        ).allMatches(combined).map((m) => m.group(0)!).toList();

        if (tiles.length >= 2) {
          outputChunks.add('<wp-gallery>${tiles.join('')}</wp-gallery>');
        } else {
          outputChunks.add('<p>$combined</p>');
        }
        galleryBuffer.clear();
      }

      for (final m in parts) {
        final inner = m.group(1) ?? '';
        if (isThumbOnlyParagraph(inner)) {
          galleryBuffer.add(inner);
        } else {
          flushGallery();
          outputChunks.add(m.group(0)!);
        }
      }
      flushGallery();
      return outputChunks.join('\n');
    },
  );

  // 4. Konversi juga <div class="gallery ..."> klasik WP menjadi <wp-gallery>
  out = out.replaceAllMapped(
    RegExp(r'<div\b[^>]*class="[^"]*\bgallery\b[^"]*"[^>]*>([\s\S]*?)<\/div>',
        caseSensitive: false),
    (m) {
      final inner = m.group(1) ?? '';
      final tiles = RegExp(
        r'<a\b[^>]*>\s*<img\b[^>]*>\s*<\/a>|<img\b[^>]*>',
        caseSensitive: false,
      ).allMatches(inner).map((t) => t.group(0)!).toList();
      if (tiles.length >= 2) {
        return '<wp-gallery>${tiles.join('')}</wp-gallery>';
      }
      return m.group(0)!;
    },
  );

  // 5. Khusus Puisi: jaga indentasi underscore menjadi &nbsp;
  if (isPoetry) {
    out = out.replaceAllMapped(
      RegExp(r'(?<=>)([^<]+)'),
      (m) {
        final textNode = m.group(1) ?? '';
        return textNode.replaceAllMapped(
          RegExp(r'[_\s]{2,}'),
          (ws) {
            final val = ws.group(0)!;
            return val.contains('_') ? '&nbsp;' * val.length : val;
          },
        );
      },
    );
  }

  return out;
}

/// Mengekstrak daftar URL gambar (thumb & full) dari isi tag `<wp-gallery>`.
class GalleryImageItem {
  final String thumbUrl;
  final String fullUrl;

  const GalleryImageItem({required this.thumbUrl, required this.fullUrl});
}

List<GalleryImageItem> extractGalleryItems(String galleryInnerHtml) {
  final items = <GalleryImageItem>[];
  final linkImgRegex = RegExp(
    r'''<a\b[^>]*href=["']([^"']+)["'][^>]*>\s*<img\b[^>]*src=["']([^"']+)["'][^>]*>\s*<\/a>|<img\b[^>]*src=["']([^"']+)["'][^>]*>''',
    caseSensitive: false,
  );

  for (final m in linkImgRegex.allMatches(galleryInnerHtml)) {
    final href = m.group(1);
    final linkedImgSrc = m.group(2);
    final standaloneSrc = m.group(3);

    if (linkedImgSrc != null) {
      final isImageHref = href != null &&
          RegExp(r'\.(jpe?g|png|webp|gif)(\?.*)?$', caseSensitive: false)
              .hasMatch(href);
      items.add(
        GalleryImageItem(
          thumbUrl: linkedImgSrc,
          fullUrl: isImageHref ? href : linkedImgSrc,
        ),
      );
    } else if (standaloneSrc != null) {
      items.add(
        GalleryImageItem(thumbUrl: standaloneSrc, fullUrl: standaloneSrc),
      );
    }
  }
  return items;
}
