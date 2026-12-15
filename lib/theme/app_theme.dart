import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static String? get serifFontFamily => GoogleFonts.newsreader().fontFamily;
  static String? get sansFontFamily => GoogleFonts.plusJakartaSans().fontFamily;

  /// Tipografi Serif Editorial (Newsreader — seragam dengan preview.bacapetra.co)
  static TextStyle serif({
    double fontSize = 21,
    FontWeight fontWeight = FontWeight.normal,
    FontStyle fontStyle = FontStyle.normal,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.newsreader(
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Tipografi Sans Bersih (Plus Jakarta Sans) untuk UI & navigasi
  static TextStyle sans({
    double fontSize = 15,
    FontWeight fontWeight = FontWeight.normal,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  /// Tipografi Monospace (JetBrains Mono) untuk metadata kecil (tanggal, durasi baca, angka urutan)
  static TextStyle mono({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double? letterSpacing,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  static TextTheme _buildTextTheme(AppColorTokens tokens) {
    final baseSans = GoogleFonts.plusJakartaSansTextTheme();
    return baseSans.copyWith(
      displaySmall: GoogleFonts.newsreader(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: tokens.ink,
        height: 1.2,
      ),
      headlineMedium: GoogleFonts.newsreader(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: tokens.ink,
        height: 1.24,
      ),
      headlineSmall: GoogleFonts.newsreader(
        fontSize: 25,
        fontWeight: FontWeight.w700,
        color: tokens.ink,
        height: 1.26,
      ),
      titleLarge: GoogleFonts.newsreader(
        fontSize: 23,
        fontWeight: FontWeight.w700,
        color: tokens.ink,
        height: 1.28,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: tokens.ink,
        height: 1.35,
      ),
      titleSmall: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: tokens.ink,
      ),
      bodyLarge: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: tokens.ink,
        height: 1.55,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: tokens.inkSecondary,
        height: 1.55,
      ),
      bodySmall: GoogleFonts.plusJakartaSans(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        color: tokens.inkMuted,
        height: 1.45,
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: tokens.ink,
      ),
      labelMedium: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: tokens.inkMuted,
      ),
      labelSmall: GoogleFonts.jetBrainsMono(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: tokens.inkMuted,
      ),
    );
  }

  static ThemeData get light => _buildTheme(
        brightness: Brightness.light,
        tokens: AppColorTokens.light,
      );

  static ThemeData get dark => _buildTheme(
        brightness: Brightness.dark,
        tokens: AppColorTokens.dark,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required AppColorTokens tokens,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: tokens.accent,
      onPrimary: isDark ? const Color(0xFF0A1F1B) : Colors.white,
      primaryContainer: tokens.accentSoft,
      onPrimaryContainer: tokens.accent,
      secondary: tokens.terra,
      onSecondary: isDark ? const Color(0xFF1F0C05) : Colors.white,
      secondaryContainer: tokens.terraSoft,
      onSecondaryContainer: tokens.terra,
      surface: tokens.bgCard,
      onSurface: tokens.ink,
      surfaceContainerHighest: tokens.bgElevated,
      onSurfaceVariant: tokens.inkMuted,
      outline: tokens.border,
      outlineVariant: tokens.border,
      error: isDark ? const Color(0xFFF28B82) : const Color(0xFFB3261E),
      onError: isDark ? const Color(0xFF3E0A07) : Colors.white,
    );

    final textTheme = _buildTextTheme(tokens);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: tokens.bg,
      textTheme: textTheme,
      extensions: [tokens],
      appBarTheme: AppBarTheme(
        backgroundColor: tokens.appBarBg,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: GoogleFonts.newsreader(
          fontSize: 22.5,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: 0.1,
        ),
      ),
      cardTheme: CardThemeData(
        color: tokens.bgCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: tokens.border, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      dividerTheme: DividerThemeData(
        color: tokens.border,
        thickness: 1,
        space: 1,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: tokens.bgCard,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: tokens.bgCard,
        surfaceTintColor: Colors.transparent,
        indicatorColor: tokens.terraSoft,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return GoogleFonts.plusJakartaSans(
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? tokens.terra : tokens.inkMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? tokens.terra : tokens.inkMuted,
            size: 24,
          );
        }),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: tokens.bgCard,
        selectedItemColor: tokens.terra,
        unselectedItemColor: tokens.inkMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: tokens.accent,
          foregroundColor: isDark ? const Color(0xFF0A1F1B) : Colors.white,
          elevation: 0,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: tokens.ink,
          side: BorderSide(color: tokens.border),
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.bgElevated,
        side: BorderSide(color: tokens.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: tokens.ink,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: tokens.bgElevated,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tokens.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tokens.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: tokens.terra, width: 1.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? const Color(0xFF24302D) : const Color(0xFF181C1B),
        contentTextStyle: GoogleFonts.plusJakartaSans(
          color: Colors.white,
          fontSize: 13.5,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}

/// Garis tipis bermotif warna Tenun di bawah AppBar.
class PitaTenunBar extends StatelessWidget implements PreferredSizeWidget {
  final double height;

  const PitaTenunBar({super.key, this.height = 3.0});

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Row(
        children: AppColors.pitaTenunColors
            .map((color) => Expanded(child: ColoredBox(color: color)))
            .toList(),
      ),
    );
  }
}
