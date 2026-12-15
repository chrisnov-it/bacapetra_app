/// App-wide constants & single source of truth for API endpoints.
class AppConstants {
  // Switch mudah saat web cutover ke Headless WP (redaksi.bacapetra.co)
  static const bool useRedaksiEndpoint = false;

  // API Configuration
  static const String wpApiBase = useRedaksiEndpoint
      ? 'https://redaksi.bacapetra.co/wp-json/wp/v2'
      : 'https://www.bacapetra.co/wp-json/wp/v2';

  /// Alias untuk kompatibilitas kode lama
  static const String baseUrl = wpApiBase;

  /// URL publik yang WAJIB digunakan untuk Share, WebView, dan Deep Link
  static const String webBaseUrl = 'https://www.bacapetra.co';

  /// Normalisasi semua URL publik agar selalu mengarah ke https://www.bacapetra.co
  /// (tidak pernah mengekspos redaksi.bacapetra.co ke pengguna).
  static String normalizePublicUrl(String? rawUrl, {String? slug}) {
    if (rawUrl != null && rawUrl.trim().isNotEmpty) {
      final parsed = Uri.tryParse(rawUrl.trim());
      if (parsed != null &&
          (parsed.host == 'redaksi.bacapetra.co' ||
              parsed.host == 'bacapetra.co' ||
              parsed.host == 'www.bacapetra.co')) {
        return parsed
            .replace(scheme: 'https', host: 'www.bacapetra.co')
            .toString();
      }
      return rawUrl.trim();
    }
    if (slug != null && slug.trim().isNotEmpty) {
      return '$webBaseUrl/${slug.trim()}';
    }
    return webBaseUrl;
  }

  static const int defaultPageSize = 10;
  static const int kirimTulisanPageId = 59;

  // UI Constants
  static const double cardBorderRadius = 14.0;
  static const double cardElevation = 0.0;
  static const double defaultPadding = 16.0;
  static const double cardMargin = 10.0;

  // Image dimensions
  static const double postImageHeight = 200.0;

  // Text limits
  static const int excerptMaxLines = 3;

  // Scroll thresholds
  static const double scrollThreshold = 200.0;

  // Theme keys
  static const String themeModeKey = 'theme_mode';

  // Feature Flags
  static const bool enablePushNotifications = false;
  static const bool enableOfflineReading = true;
  static const bool enableSocialFeatures = true;
  static const bool enableReadingTracker = true;
  static const bool enableAdvancedSearch = true;
  static const bool enablePopularPosts = true;
  static const bool enableCommentPosting = true; // Fase 4: Komentar Native In-App
  static const bool enablePullToRefresh = true;
}
