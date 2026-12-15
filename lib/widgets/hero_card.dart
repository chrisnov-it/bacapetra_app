import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/post.dart';
import '../screens/detail_artikel_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/html_utils.dart';

/// Kartu Hero Tajuk Utama di bagian atas Beranda.
/// Menggunakan latar Hijau Petra (`appBarBg`) + badge Terakota solid (`#C4542D`) berteks putih
/// agar selaras dengan identitas 60–30–10 dan kontras WCAG AA.
class HeroPostCard extends StatelessWidget {
  final Post post;
  final String badgeLabel;

  const HeroPostCard({
    super.key,
    required this.post,
    this.badgeLabel = 'TAJUK UTAMA',
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final heroTag = 'hero-post-image-${post.id}';
    final dateText = formatIndonesianDate(post.date, short: true);
    final readingTime = calculateReadingTime(
      post.content,
      isPoetry: post.isPoetry,
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: colors.appBarBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.12),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailArtikelScreen(
                post: post,
                heroTag: heroTag,
              ),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (post.imageUrl != null)
              Stack(
                children: [
                  Hero(
                    tag: heroTag,
                    child: CachedNetworkImage(
                      imageUrl: post.imageUrl!,
                      width: double.infinity,
                      height: 210,
                      memCacheWidth: 900,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 210,
                        color: Colors.black26,
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white70,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 210,
                        color: Colors.black26,
                        child: const Icon(
                          Icons.image_not_supported_outlined,
                          size: 40,
                          color: Colors.white54,
                        ),
                      ),
                    ),
                  ),
                  // Gradient halus di bawah gambar agar menyatu dengan kartu Hijau Petra
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 64,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            colors.appBarBg,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 14,
                    left: 14,
                    child: _buildBadge(),
                  ),
                ],
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (post.imageUrl == null) ...[
                    _buildBadge(),
                    const SizedBox(height: 12),
                  ],
                  if (post.displayCategoryName != null) ...[
                    Text(
                      post.displayCategoryName!.toUpperCase(),
                      style: AppTheme.sans(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: colors.terraOnAccent,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 6),
                  ],
                  Text(
                    unescape.convert(post.title),
                    style: AppTheme.serif(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.24,
                    ),
                  ),
                  if (post.bylineText.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      post.bylineText,
                      style: AppTheme.sans(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.92),
                      ),
                    ),
                  ],
                  if (post.isPoetry && post.poetryLines.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.only(left: 12),
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: colors.terraOnAccent,
                            width: 2.5,
                          ),
                        ),
                      ),
                      child: Text(
                        post.poetryLines.take(3).join('\n'),
                        style: AppTheme.serif(
                          fontSize: 17.5,
                          fontStyle: FontStyle.italic,
                          color: Colors.white.withValues(alpha: 0.9),
                          height: 1.58,
                        ),
                      ),
                    ),
                  ] else if (post.cleanExcerpt.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      post.cleanExcerpt,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.sans(
                        fontSize: 15,
                        color: Colors.white.withValues(alpha: 0.88),
                        height: 1.55,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      if (dateText.isNotEmpty) ...[
                        Text(
                          dateText,
                          style: AppTheme.mono(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            '·',
                            style: AppTheme.mono(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.78),
                            ),
                          ),
                        ),
                      ],
                      Text(
                        readingTime,
                        style: AppTheme.mono(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Baca selengkapnya →',
                        style: AppTheme.sans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: colors.terraOnAccent,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.lightTerra, // Pill solid #C4542D berteks putih (WCAG AA)
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        badgeLabel,
        style: AppTheme.sans(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: 0.9,
        ),
      ),
    );
  }
}
