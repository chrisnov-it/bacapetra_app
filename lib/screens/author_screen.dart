import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';

import '../models/author.dart';
import '../models/post.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/html_utils.dart';
import '../widgets/post_card.dart';

class AuthorScreen extends StatefulWidget {
  final int tagId;
  final String? authorName;
  final Author? initialAuthor;

  const AuthorScreen({
    super.key,
    required this.tagId,
    this.authorName,
    this.initialAuthor,
  });

  @override
  State<AuthorScreen> createState() => _AuthorScreenState();
}

class _AuthorScreenState extends State<AuthorScreen> {
  late Future<List<Post>> _futureAuthorPosts;
  late Future<Author?> _futureAuthor;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _futureAuthorPosts = ApiService.fetchPostsByAuthorTag(widget.tagId);
    _futureAuthor = widget.initialAuthor != null
        ? Future.value(widget.initialAuthor)
        : ApiService.fetchAuthorByTagId(widget.tagId);
  }

  Future<void> _refresh() async {
    setState(() {
      _futureAuthorPosts = ApiService.fetchPostsByAuthorTag(widget.tagId);
      _futureAuthor = ApiService.fetchAuthorByTagId(widget.tagId);
    });
    try {
      await _futureAuthorPosts;
    } catch (_) {}
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'BP';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        title: FutureBuilder<Author?>(
          future: _futureAuthor,
          builder: (context, snapshot) {
            if (snapshot.hasData && snapshot.data != null) {
              return Text(snapshot.data!.name);
            } else if (widget.authorName != null) {
              return Text(unescape.convert(widget.authorName!));
            }
            return const Text('Profil Penulis');
          },
        ),
        bottom: const PitaTenunBar(height: 3),
      ),
      body: FutureBuilder<List<Post>>(
        future: _futureAuthorPosts,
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
                    Icon(
                      Icons.error_outline_rounded,
                      size: 52,
                      color: colors.inkMuted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Gagal memuat karya penulis',
                      style: AppTheme.serif(
                        fontSize: 20,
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
          }

          final posts = snapshot.data ?? [];

          return RefreshIndicator(
            color: colors.terra,
            onRefresh: _refresh,
            child: CustomScrollView(
              slivers: [
                // Kartu Profil Penulis (Potret + Nama + Jumlah Karya + Biografi HTML)
                SliverToBoxAdapter(
                  child: FutureBuilder<Author?>(
                    future: _futureAuthor,
                    builder: (context, authorSnapshot) {
                      final author = authorSnapshot.data;
                      final displayName = author?.name ??
                          (widget.authorName != null
                              ? unescape.convert(widget.authorName!)
                              : 'Penulis');
                      final count = author?.count ?? posts.length;

                      return Container(
                        margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: colors.bgCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: colors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Foto Potret Bulat Penulis
                                Container(
                                  padding: const EdgeInsets.all(2.5),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: colors.accent.withValues(alpha: 0.4),
                                      width: 2,
                                    ),
                                  ),
                                  child: ClipOval(
                                    child: author?.photoUrl != null
                                        ? CachedNetworkImage(
                                            imageUrl: author!.photoUrl!,
                                            width: 72,
                                            height: 72,
                                            memCacheWidth: 200,
                                            fit: BoxFit.cover,
                                            placeholder: (_, _) => _buildInitialAvatar(
                                              displayName,
                                              colors,
                                            ),
                                            errorWidget: (_, _, _) =>
                                                _buildInitialAvatar(
                                              displayName,
                                              colors,
                                            ),
                                          )
                                        : _buildInitialAvatar(displayName, colors),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'PENULIS BACAPETRA',
                                        style: AppTheme.mono(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: colors.terra,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        displayName,
                                        style: AppTheme.serif(
                                          fontSize: 23,
                                          fontWeight: FontWeight.w700,
                                          color: colors.ink,
                                          height: 1.22,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colors.accentSoft,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          '$count karya diterbitkan',
                                          style: AppTheme.mono(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: colors.accent,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            // Biografi HTML dari tag.description
                            if (author != null && author.hasBio) ...[
                              const SizedBox(height: 16),
                              const Divider(),
                              const SizedBox(height: 12),
                              Html(
                                data: author.bioHtml,
                                style: {
                                  'body': Style(
                                    margin: Margins.zero,
                                    padding: HtmlPaddings.zero,
                                    fontFamily: AppTheme.sansFontFamily,
                                    fontSize: FontSize(15.5),
                                    lineHeight: LineHeight.number(1.6),
                                    color: colors.inkSecondary,
                                  ),
                                  'p': Style(
                                    margin: Margins.only(bottom: 10),
                                    color: colors.inkSecondary,
                                  ),
                                  'a': Style(
                                    color: colors.terra,
                                    textDecoration: TextDecoration.underline,
                                  ),
                                },
                                shrinkWrap: true,
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Header Daftar Karya
                SliverToBoxAdapter(
                  child: FutureBuilder<Author?>(
                    future: _futureAuthor,
                    builder: (context, authorSnapshot) {
                      final name = authorSnapshot.data?.name ??
                          (widget.authorName != null
                              ? unescape.convert(widget.authorName!)
                              : 'Penulis');
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                        child: Row(
                          children: [
                            Container(
                              width: 4,
                              height: 20,
                              decoration: BoxDecoration(
                                color: colors.accent,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Karya $name',
                                style: AppTheme.serif(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: colors.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Daftar Karya menggunakan PostCard v2.0
                if (posts.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Center(
                        child: Text(
                          'Belum ada karya ditemukan.',
                          style: AppTheme.sans(color: colors.inkMuted),
                        ),
                      ),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => PostCard(post: posts[index]),
                      childCount: posts.length,
                    ),
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInitialAvatar(String name, AppColorTokens colors) {
    return Container(
      width: 72,
      height: 72,
      color: colors.accentSoft,
      alignment: Alignment.center,
      child: Text(
        _initials(name),
        style: AppTheme.serif(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: colors.accent,
        ),
      ),
    );
  }
}
