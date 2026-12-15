import 'package:flutter/material.dart';

/// Palet Tenun per Rubrik untuk badge kategori, strip aksen, dan kartu rubrik.
@immutable
class RubrikColorPalette {
  final Color text;
  final Color pillBg;
  final Color border;
  final IconData icon;

  const RubrikColorPalette({
    required this.text,
    required this.pillBg,
    required this.border,
    required this.icon,
  });
}

class RubrikColors {
  static const Set<String> poetryCategorySlugs = {
    'puisi',
    'puisi-terjemahan',
  };

  static const Set<String> translationCategorySlugs = {
    'terjemahan',
    'cerpen-terjemahan',
    'puisi-terjemahan',
    'esai-terjemahan',
    'fragmen-terjemahan',
  };

  /// Tag WP yang bersifat acara/program (bukan nama penulis perorangan).
  static const Set<String> nonAuthorTagSlugs = {
    'flores-writers-festival',
    'klub-buku-petra',
    'bacapetra',
    'pustaka-bergerak',
  };

  static bool isPoetrySlug(String? slug) {
    if (slug == null) return false;
    return poetryCategorySlugs.contains(slug.toLowerCase());
  }

  static bool isTranslationSlug(String? slug) {
    if (slug == null) return false;
    return translationCategorySlugs.contains(slug.toLowerCase());
  }

  static RubrikColorPalette forSlug(String? slug, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final key = (slug ?? '').toLowerCase().trim();

    // Kunyit / Saffron Tenun — Puisi
    if (key == 'puisi' || key == 'puisi-terjemahan' || key.contains('puisi')) {
      return isDark
          ? const RubrikColorPalette(
              text: Color(0xFFF4B860),
              pillBg: Color(0xFF2A2112),
              border: Color(0xFFE3AA4B),
              icon: Icons.auto_awesome_outlined,
            )
          : const RubrikColorPalette(
              text: Color(0xFF925808),
              pillBg: Color(0xFFFEF8EB),
              border: Color(0xFFC27D18),
              icon: Icons.auto_awesome_outlined,
            );
    }

    // Terakota / Bata Manggarai — Cerpen
    if (key == 'cerpen') {
      return isDark
          ? const RubrikColorPalette(
              text: Color(0xFFEA885D),
              pillBg: Color(0xFF2A1915),
              border: Color(0xFFEA885D),
              icon: Icons.menu_book_outlined,
            )
          : const RubrikColorPalette(
              text: Color(0xFFB5452A),
              pillBg: Color(0xFFFDF4EE),
              border: Color(0xFFC4542D),
              icon: Icons.menu_book_outlined,
            );
    }

    // Indigo / Nila Laut Flores — Terjemahan
    if (key == 'terjemahan' ||
        key == 'cerpen-terjemahan' ||
        key == 'esai-terjemahan' ||
        key == 'fragmen-terjemahan' ||
        key.contains('terjemahan')) {
      return isDark
          ? const RubrikColorPalette(
              text: Color(0xFF8BB3F4),
              pillBg: Color(0xFF151F2E),
              border: Color(0xFF78A2E6),
              icon: Icons.translate_outlined,
            )
          : const RubrikColorPalette(
              text: Color(0xFF2C4E86),
              pillBg: Color(0xFFEEF3FB),
              border: Color(0xFF345995),
              icon: Icons.translate_outlined,
            );
    }

    // Plum / Anggur Senja — Ulasan
    if (key == 'ulasan' ||
        key == 'ulasan-buku' ||
        key == 'ulasan-film' ||
        key == 'ulasan-naskah-drama' ||
        key == 'ulasan-pertunjukan' ||
        key.contains('ulasan')) {
      return isDark
          ? const RubrikColorPalette(
              text: Color(0xFFD993BE),
              pillBg: Color(0xFF281822),
              border: Color(0xFFD182B1),
              icon: Icons.rate_review_outlined,
            )
          : const RubrikColorPalette(
              text: Color(0xFF78355F),
              pillBg: Color(0xFFF8EEF4),
              border: Color(0xFF7A3E65),
              icon: Icons.rate_review_outlined,
            );
    }

    // Zaitun / Daun Cengkeh — Sekitar Kita & Jangka
    if (key == 'sekitar-kita' ||
        key == 'acara' ||
        key == 'jangka' ||
        key == 'dari-rumah' ||
        key == 'profil-bacapetra' ||
        key.contains('sekitar') ||
        key.contains('jangka')) {
      return isDark
          ? const RubrikColorPalette(
              text: Color(0xFFA3C776),
              pillBg: Color(0xFF1C2414),
              border: Color(0xFF94BD62),
              icon: Icons.explore_outlined,
            )
          : const RubrikColorPalette(
              text: Color(0xFF486327),
              pillBg: Color(0xFFF1F5EA),
              border: Color(0xFF5A7234),
              icon: Icons.explore_outlined,
            );
    }

    // Hijau Petra — Bincang Buku & default
    return isDark
        ? const RubrikColorPalette(
            text: Color(0xFF62B0A3),
            pillBg: Color(0xFF182926),
            border: Color(0xFF62B0A3),
            icon: Icons.local_library_outlined,
          )
        : const RubrikColorPalette(
            text: Color(0xFF3C746B),
            pillBg: Color(0xFFEAF2F0),
            border: Color(0xFF3C746B),
            icon: Icons.local_library_outlined,
          );
  }

  /// Helper untuk memetakan nama kategori (jika slug belum tersedia, mis. dari SQLite offline).
  static RubrikColorPalette forNameOrSlug(
    String? slug,
    String? name,
    Brightness brightness,
  ) {
    if (slug != null && slug.trim().isNotEmpty) {
      return forSlug(slug, brightness);
    }
    final normalized = (name ?? '')
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
    return forSlug(normalized, brightness);
  }
}
