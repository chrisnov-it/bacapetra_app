import 'package:flutter/material.dart';

/// Palet Inti BacaPetra (60-30-10) — Selaras Website Bacapetra 2027.
///
/// - 60% Kanvas Kertas Hangat (`bg`, `bgCard`, `bgElevated`)
/// - 30% Hijau Petra (`accent`, `appBarBg`)
/// - 10% Terakota (`terra`, `terraSoft`) untuk highlight interaktif
class AppColors {
  // Light Mode
  static const Color lightBg = Color(0xFFFBFAF7);
  static const Color lightBgCard = Color(0xFFFFFFFF);
  static const Color lightBgElevated = Color(0xFFF3F5F4);
  static const Color lightInk = Color(0xFF181C1B);
  static const Color lightInkSecondary = Color(0xFF323635);
  static const Color lightInkMuted = Color(0xFF58605E);
  static const Color lightBorder = Color(0xFFE2E6E4);
  static const Color lightAccent = Color(0xFF3C746B); // Hijau Petra
  static const Color lightAccentDark = Color(0xFF2D5A53);
  static const Color lightAccentSoft = Color(0xFFEAF2F0);
  static const Color lightTerra = Color(0xFFC4542D); // Terakota
  static const Color lightTerraSoft = Color(0xFFFDF4EE);
  static const Color lightTerraHighlight = Color(0xFFF39E78); // On Hijau Petra

  // Dark Mode
  static const Color darkBg = Color(0xFF111514);
  static const Color darkBgCard = Color(0xFF151A19);
  static const Color darkBgElevated = Color(0xFF191F1E);
  static const Color darkInk = Color(0xFFF1F4F3);
  static const Color darkInkSecondary = Color(0xFFD1D8D6);
  static const Color darkInkMuted = Color(0xFF98A4A1);
  static const Color darkBorder = Color(0xFF27312F);
  static const Color darkAppBarBg = Color(0xFF1E3D38); // Hijau Petra gelap
  static const Color darkAccent = Color(0xFF62B0A3); // Hijau Petra terang untuk teks/ikon
  static const Color darkAccentSoft = Color(0xFF182926);
  static const Color darkTerra = Color(0xFFEA885D); // Terakota terang
  static const Color darkTerraSoft = Color(0xFF2A1D17);
  static const Color darkTerraHighlight = Color(0xFFF39E78);

  /// Warna Pita Tenun (garis aksen tipis di bawah AppBar)
  static const List<Color> pitaTenunColors = [
    Color(0xFFC4542D), // Terakota (Cerpen)
    Color(0xFFC27D18), // Saffron (Puisi)
    Color(0xFF3C746B), // Hijau Petra (Bincang Buku)
    Color(0xFF2C4E86), // Indigo (Terjemahan)
    Color(0xFF78355F), // Plum (Ulasan)
    Color(0xFF486327), // Zaitun (Sekitar Kita & Jangka)
  ];

  static AppColorTokens of(BuildContext context) {
    final ext = Theme.of(context).extension<AppColorTokens>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark
        ? AppColorTokens.dark
        : AppColorTokens.light;
  }
}

@immutable
class AppColorTokens extends ThemeExtension<AppColorTokens> {
  final Color bg;
  final Color bgCard;
  final Color bgElevated;
  final Color ink;
  final Color inkSecondary;
  final Color inkMuted;
  final Color border;
  final Color accent;
  final Color accentSoft;
  final Color appBarBg;
  final Color terra;
  final Color terraSoft;
  final Color terraOnAccent;

  const AppColorTokens({
    required this.bg,
    required this.bgCard,
    required this.bgElevated,
    required this.ink,
    required this.inkSecondary,
    required this.inkMuted,
    required this.border,
    required this.accent,
    required this.accentSoft,
    required this.appBarBg,
    required this.terra,
    required this.terraSoft,
    required this.terraOnAccent,
  });

  static const AppColorTokens light = AppColorTokens(
    bg: AppColors.lightBg,
    bgCard: AppColors.lightBgCard,
    bgElevated: AppColors.lightBgElevated,
    ink: AppColors.lightInk,
    inkSecondary: AppColors.lightInkSecondary,
    inkMuted: AppColors.lightInkMuted,
    border: AppColors.lightBorder,
    accent: AppColors.lightAccent,
    accentSoft: AppColors.lightAccentSoft,
    appBarBg: AppColors.lightAccent,
    terra: AppColors.lightTerra,
    terraSoft: AppColors.lightTerraSoft,
    terraOnAccent: AppColors.lightTerraHighlight,
  );

  static const AppColorTokens dark = AppColorTokens(
    bg: AppColors.darkBg,
    bgCard: AppColors.darkBgCard,
    bgElevated: AppColors.darkBgElevated,
    ink: AppColors.darkInk,
    inkSecondary: AppColors.darkInkSecondary,
    inkMuted: AppColors.darkInkMuted,
    border: AppColors.darkBorder,
    accent: AppColors.darkAccent,
    accentSoft: AppColors.darkAccentSoft,
    appBarBg: AppColors.darkAppBarBg,
    terra: AppColors.darkTerra,
    terraSoft: AppColors.darkTerraSoft,
    terraOnAccent: AppColors.darkTerraHighlight,
  );

  @override
  AppColorTokens copyWith({
    Color? bg,
    Color? bgCard,
    Color? bgElevated,
    Color? ink,
    Color? inkSecondary,
    Color? inkMuted,
    Color? border,
    Color? accent,
    Color? accentSoft,
    Color? appBarBg,
    Color? terra,
    Color? terraSoft,
    Color? terraOnAccent,
  }) {
    return AppColorTokens(
      bg: bg ?? this.bg,
      bgCard: bgCard ?? this.bgCard,
      bgElevated: bgElevated ?? this.bgElevated,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      border: border ?? this.border,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      appBarBg: appBarBg ?? this.appBarBg,
      terra: terra ?? this.terra,
      terraSoft: terraSoft ?? this.terraSoft,
      terraOnAccent: terraOnAccent ?? this.terraOnAccent,
    );
  }

  @override
  AppColorTokens lerp(ThemeExtension<AppColorTokens>? other, double t) {
    if (other is! AppColorTokens) return this;
    return AppColorTokens(
      bg: Color.lerp(bg, other.bg, t)!,
      bgCard: Color.lerp(bgCard, other.bgCard, t)!,
      bgElevated: Color.lerp(bgElevated, other.bgElevated, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      appBarBg: Color.lerp(appBarBg, other.appBarBg, t)!,
      terra: Color.lerp(terra, other.terra, t)!,
      terraSoft: Color.lerp(terraSoft, other.terraSoft, t)!,
      terraOnAccent: Color.lerp(terraOnAccent, other.terraOnAccent, t)!,
    );
  }
}

extension AppColorContext on BuildContext {
  AppColorTokens get colors => AppColors.of(this);
}
