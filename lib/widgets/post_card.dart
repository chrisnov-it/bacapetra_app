import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/post.dart';
import '../screens/detail_artikel_screen.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/rubrik_colors.dart';
import '../utils/constants.dart';
import '../utils/html_utils.dart';

/// Badge pill rubrik menggunakan Palet Tenun (WCAG AA compliant di Light & Dark Mode).
class RubrikPill extends StatelessWidget {
  final String label;
  final String? slug;
  final bool compact;

  const RubrikPill({
    super.key,
    required this.label,
    this.slug,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final palette = RubrikColors.forNameOrSlug(slug, label, brightness);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: palette.pillBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: palette.border.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: palette.border,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label.toUpperCase(),
            style: AppTheme.sans(
              fontSize: compact ? 11 : 11.5,
              fontWeight: FontWeight.w700,
              color: palette.text,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu artikel editorial v2.0 dengan dukungan otomatis:
/// - Pill kategori berwarna Palet Tenun
/// - Kredit Penulis & Penerjemah (`Penulis, terj. Penerjemah`)
/// - Varian khusus Kartu Puisi (3–4 larik pertama berbaris utuh dengan garis samping Saffron)
/// - Cuplikan bersih tanpa bocoran `Oleh: ... | bio`
class PostCard extends StatelessWidget {
  final Post post;
  final bool showCategories;
  final String? heroTag;
  final int? rankNumber;
  final bool showCommentBadge;

  const PostCard({
    super.key,
    required this.post,
    this.showCategories = true,
    this.heroTag,
    this.rankNumber,
    this.showCommentBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final brightness = Theme.of(context).brightness;
    final rubrikPalette = RubrikColors.forNameOrSlug(
      post.primaryCategorySlug,
      post.displayCategoryName,
      brightness,
    );
    final effectiveHeroTag = heroTag ?? 'post-image-${post.id}';
    final dateText = formatIndonesianDate(post.date, short: true);
    final readingTime = calculateReadingTime(
      post.content,
      isPoetry: post.isPoetry,
    );

    return Card(
      margin: const EdgeInsets.symmetric(
        vertical: 8.0,
        horizontal: 16.0,
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailArtikelScreen(
                post: post,
                heroTag: effectiveHeroTag,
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
                    tag: effectiveHeroTag,
                    child: CachedNetworkImage(
                      imageUrl: post.imageUrl!,
                      width: double.infinity,
                      height: AppConstants.postImageHeight,
                      memCacheWidth: 800,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: AppConstants.postImageHeight,
                        color: colors.bgElevated,
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.accent,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: AppConstants.postImageHeight,
                        color: colors.bgElevated,
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 36,
                          color: colors.inkMuted,
                        ),
                      ),
                    ),
                  ),
                  if (rankNumber != null)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: colors.appBarBg.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          rankNumber.toString().padLeft(2, '0'),
                          style: AppTheme.mono(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header row: Rank (jika tanpa gambar) + Rubrik Pill + Comment badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (rankNumber != null && post.imageUrl == null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colors.terraSoft,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            rankNumber.toString().padLeft(2, '0'),
                            style: AppTheme.mono(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: colors.terra,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (showCategories && post.displayCategoryName != null)
                        Flexible(
                          child: RubrikPill(
                            label: post.displayCategoryName!,
                            slug: post.primaryCategorySlug,
                          ),
                        ),
                      if (showCommentBadge && post.commentCount > 0) ...[
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: colors.terraSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline_rounded,
                                size: 12,
                                color: colors.terra,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${post.commentCount}',
                                style: AppTheme.mono(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: colors.terra,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Judul Editorial (Newsreader Serif)
                  Text(
                    unescape.convert(post.title),
                    style: AppTheme.serif(
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                      height: 1.26,
                    ),
                  ),

                  // Byline Penulis / Penerjemah
                  if (post.bylineText.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      post.bylineText,
                      style: AppTheme.sans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: colors.accent,
                      ),
                    ),
                  ],

                  const SizedBox(height: 10),

                  // Varian Puisi (3–4 larik berbaris utuh) vs Cuplikan Prosa
                  if (post.isPoetry && post.poetryLines.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                      decoration: BoxDecoration(
                        color: rubrikPalette.pillBg.withValues(alpha: 0.55),
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(8),
                          bottomRight: Radius.circular(8),
                        ),
                        border: Border(
                          left: BorderSide(
                            color: rubrikPalette.border,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Text(
                        post.poetryLines.join('\n'),
                        style: AppTheme.serif(
                          fontSize: 18,
                          fontStyle: FontStyle.italic,
                          color: colors.inkSecondary,
                          height: 1.62,
                        ),
                      ),
                    )
                  else if (post.cleanExcerpt.isNotEmpty)
                    Text(
                      post.cleanExcerpt,
                      maxLines: AppConstants.excerptMaxLines,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.sans(
                        fontSize: 15,
                        color: colors.inkSecondary,
                        height: 1.55,
                      ),
                    ),

                  const SizedBox(height: 12),

                  // Metadata Footer (JetBrains Mono)
                  Row(
                    children: [
                      if (dateText.isNotEmpty) ...[
                        Text(
                          dateText,
                          style: AppTheme.mono(
                            fontSize: 12,
                            color: colors.inkMuted,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            '·',
                            style: AppTheme.mono(
                              fontSize: 12,
                              color: colors.inkMuted,
                            ),
                          ),
                        ),
                      ],
                      Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: colors.inkMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        readingTime,
                        style: AppTheme.mono(
                          fontSize: 12,
                          color: colors.inkMuted,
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
}
