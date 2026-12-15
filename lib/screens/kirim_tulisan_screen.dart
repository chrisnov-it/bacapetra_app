// lib/screens/kirim_tulisan_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/post.dart';
import '../providers/font_size_provider.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/html_utils.dart';
import 'webview_screen.dart';

class KirimTulisanScreen extends StatefulWidget {
  const KirimTulisanScreen({super.key});

  @override
  State<KirimTulisanScreen> createState() => _KirimTulisanScreenState();
}

class _KirimTulisanScreenState extends State<KirimTulisanScreen> {
  late Future<Post> _futurePage;

  @override
  void initState() {
    super.initState();
    _futurePage = ApiService.fetchPageContent(AppConstants.kirimTulisanPageId);
  }

  Future<void> _refresh() async {
    setState(() {
      _futurePage = ApiService.fetchPageContent(AppConstants.kirimTulisanPageId);
    });
    try {
      await _futurePage;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final serifFamily = AppTheme.serifFontFamily;

    return FutureBuilder<Post>(
      future: _futurePage,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(color: colors.accent),
          );
        } else if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off_rounded, size: 48, color: colors.inkMuted),
                  const SizedBox(height: 12),
                  Text(
                    'Gagal memuat panduan kirim tulisan.',
                    style: AppTheme.serif(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refresh,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        } else if (snapshot.hasData) {
          final pageData = snapshot.data!;
          final cleanedHtml = processWpContentForApp(pageData.content);

          return RefreshIndicator(
            color: colors.terra,
            onRefresh: _refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Banner CTA Terakota/Hijau Petra
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    margin: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(
                      color: colors.appBarBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.lightTerra,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'KIRIM KARYA',
                            style: AppTheme.sans(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Kirim Tulisan ke BacaPetra',
                          style: AppTheme.serif(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Simak panduan pengiriman cerpen, puisi, ulasan, dan terjemahan untuk redaksi BacaPetra.',
                          style: AppTheme.sans(
                            fontSize: 13.5,
                            color: Colors.white.withValues(alpha: 0.84),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Consumer<FontSizeProvider>(
                    builder: (context, fontSizeProvider, child) {
                      return Html(
                        data: cleanedHtml,
                        style: {
                          'h1': Style(display: Display.none),
                          'body': Style(
                            margin: Margins.zero,
                            padding: HtmlPaddings.zero,
                            fontFamily: serifFamily,
                            fontSize: FontSize(20.5 * fontSizeProvider.fontSizeScale),
                            lineHeight: LineHeight.number(1.8),
                            color: colors.ink,
                          ),
                          'p': Style(
                            margin: Margins.only(bottom: 14),
                            color: colors.ink,
                          ),
                          'hr': Style(
                            margin: Margins.symmetric(vertical: 20),
                            border: Border(
                              bottom: BorderSide(color: colors.border, width: 1),
                            ),
                          ),
                          'a': Style(
                            color: colors.terra,
                            textDecoration: TextDecoration.underline,
                          ),
                          'ul, ol': Style(
                            padding: HtmlPaddings.only(left: 22),
                          ),
                          'li': Style(
                            margin: Margins.only(bottom: 8),
                            color: colors.ink,
                          ),
                        },
                        onLinkTap: (url, attributes, element) async {
                          if (url == null) return;
                          final safeUrl = AppConstants.normalizePublicUrl(url);
                          final uri = Uri.tryParse(safeUrl);
                          if (uri == null) return;

                          if (uri.scheme == 'mailto') {
                            await launchUrl(uri);
                            return;
                          }

                          if (await canLaunchUrl(uri) && context.mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => WebviewScreen(
                                  url: safeUrl,
                                  title: 'Kirim Tulisan',
                                ),
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        } else {
          return Center(
            child: Text(
              'Konten tidak ditemukan.',
              style: AppTheme.sans(color: colors.inkMuted),
            ),
          );
        }
      },
    );
  }
}
