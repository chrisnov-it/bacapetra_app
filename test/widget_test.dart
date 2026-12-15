import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bacapetra_app/models/author.dart';
import 'package:bacapetra_app/models/post.dart';
import 'package:bacapetra_app/theme/rubrik_colors.dart';
import 'package:bacapetra_app/utils/constants.dart';
import 'package:bacapetra_app/utils/html_utils.dart';

void main() {
  group('AppConstants.normalizePublicUrl', () {
    test('rewrites redaksi.bacapetra.co to www.bacapetra.co', () {
      expect(
        AppConstants.normalizePublicUrl('https://redaksi.bacapetra.co/senja-di-ruteng/'),
        'https://www.bacapetra.co/senja-di-ruteng/',
      );
    });

    test('falls back to slug when rawUrl is empty', () {
      expect(
        AppConstants.normalizePublicUrl('', slug: 'puisi-hujan'),
        'https://www.bacapetra.co/puisi-hujan',
      );
    });
  });

  group('HTML & Editorial Parsers', () {
    test('extractCleanExcerpt removes Oleh: ... | bio prefix', () {
      const excerptHtml =
          '<p>Oleh: Maria M. | Penulis tinggal di Ruteng, Flores.</p>';
      const contentHtml =
          '<p>Teaser</p><hr/><p>Oleh: Maria M. | Bio</p><hr/><p>Hujan turun perlahan di beranda rumah kayu itu sejak sore.</p>';

      final clean = extractCleanExcerpt(excerptHtml, contentHtml);
      expect(clean, contains('Hujan turun perlahan'));
      expect(clean, isNot(contains('Oleh:')));
    });

    test('extractPoetryPreview extracts first 4 verse lines cleanly', () {
      const poemHtml = '''
<p>Teaser</p>
<hr />
<p>Oleh: Penyair | Bio</p>
<hr />
<p>Di antara kabut pagi<br />
burung-burung pulang ke lembah<br />
angin menyisir atap seng<br />
dan kopi masih hangat<br />
baris kelima tidak ikut</p>
''';
      final lines = extractPoetryPreview(poemHtml, maxLines: 4);
      expect(lines.length, 4);
      expect(lines.first, 'Di antara kabut pagi');
      expect(lines.last, 'dan kopi masih hangat');
    });

    test('parseAuthorTagDescription extracts portrait URL and cleans HTML bio', () {
      const rawDesc =
          '<p style="text-align: center;"><img src="https://www.bacapetra.co/wp-content/uploads/penulis.jpg" width="150" height="150" /></p><p>Lahir di Ruteng, bergiat di Klub Buku Petra.</p>';
      final author = Author.fromJson({
        'id': 42,
        'name': 'Armin Bell',
        'slug': 'armin-bell',
        'count': 12,
        'description': rawDesc,
      });

      expect(author.photoUrl, 'https://www.bacapetra.co/wp-content/uploads/penulis.jpg');
      expect(author.bioPlain, 'Lahir di Ruteng, bergiat di Klub Buku Petra.');
      expect(author.bioHtml, isNot(contains('<img')));
    });
  });

  group('Post.fromJson Contributors & Translators', () {
    test('filters non-author program tags and separates author vs translator', () {
      final post = Post.fromJson({
        'id': 999,
        'slug': 'cerpen-oscar-wilde',
        'date': '2026-12-10T08:00:00',
        'sticky': false,
        'comment_status': 'open',
        'link': 'https://redaksi.bacapetra.co/cerpen-oscar-wilde/',
        'title': {'rendered': 'Raksasa Egois — Cerpen Oscar Wilde'},
        'excerpt': {'rendered': '<p>Sebuah dongeng klasik tentang taman.</p>'},
        'content': {
          'rendered':
              '<p>Oleh: <a href="https://www.bacapetra.co/tag/penerjemah-hebat/">Penerjemah Hebat</a> | Bio</p><hr/><p>Setiap sore anak-anak bermain di taman.</p>',
        },
        'tags': [1, 2, 3],
        '_embedded': {
          'wp:term': [
            [
              {
                'id': 10,
                'name': 'Cerpen Terjemahan',
                'slug': 'cerpen-terjemahan',
                'taxonomy': 'category',
                'parent': 5,
              },
            ],
            [
              {
                'id': 1,
                'name': 'Flores Writers Festival',
                'slug': 'flores-writers-festival',
                'taxonomy': 'post_tag',
              },
              {
                'id': 2,
                'name': 'Oscar Wilde',
                'slug': 'oscar-wilde',
                'taxonomy': 'post_tag',
              },
              {
                'id': 3,
                'name': 'Penerjemah Hebat',
                'slug': 'penerjemah-hebat',
                'taxonomy': 'post_tag',
              },
            ],
          ],
        },
      });

      expect(post.isTranslation, isTrue);
      expect(post.isPoetry, isFalse);
      expect(post.publicUrl, 'https://www.bacapetra.co/cerpen-oscar-wilde/');
      expect(post.bylineText, 'Oscar Wilde, terj. Penerjemah Hebat');
      expect(post.primaryCategorySlug, 'cerpen-terjemahan');
    });

    test('RubrikColors maps puisi to Saffron palette', () {
      final lightPuisi = RubrikColors.forSlug('puisi', Brightness.light);
      expect(lightPuisi.text, const Color(0xFF925808));
    });
  });
}
