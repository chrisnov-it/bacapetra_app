// lib/screens/beranda_screen.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:logging/logging.dart';

import '../models/post.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/html_utils.dart';
import '../widgets/hero_card.dart';
import '../widgets/post_card.dart';
import 'detail_artikel_screen.dart';

final Logger _logger = Logger('BerandaScreen');

class _BerandaFeedData {
  final Post? heroPost;
  final List<Post> feedPosts;

  const _BerandaFeedData({
    required this.heroPost,
    required this.feedPosts,
  });
}

class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  late Future<_BerandaFeedData> _futureFeed;
  late Future<List<Post>> _futurePopularPosts;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _futureFeed = _fetchFeed();
    _futurePopularPosts = ApiService.fetchPopularPosts(perPage: 6);
  }

  Future<_BerandaFeedData> _fetchFeed() async {
    final results = await Future.wait([
      ApiService.fetchStickyPost(),
      ApiService.fetchDiversePosts(postsPerCategory: 2),
    ]);

    final sticky = results[0] as Post?;
    final diverse = results[1] as List<Post>;

    if (diverse.isEmpty && sticky == null) {
      return const _BerandaFeedData(heroPost: null, feedPosts: []);
    }

    final hero = sticky ?? diverse.first;
    final rest = diverse.where((p) => p.id != hero.id).toList();

    return _BerandaFeedData(heroPost: hero, feedPosts: rest);
  }

  Future<void> _refreshPosts() async {
    setState(() {
      _loadData();
    });
    try {
      await _futureFeed;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FutureBuilder<_BerandaFeedData>(
      future: _futureFeed,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(color: colors.accent),
          );
        } else if (snapshot.hasError) {
          _logger.severe('Snapshot error: ${snapshot.error}');
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.cloud_off_rounded,
                    size: 48,
                    color: colors.inkMuted,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Gagal memuat tulisan',
                    style: AppTheme.serif(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Periksa koneksi internet Anda lalu coba muat ulang.',
                    textAlign: TextAlign.center,
                    style: AppTheme.sans(color: colors.inkMuted),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: _refreshPosts,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        } else if (snapshot.hasData &&
            (snapshot.data!.heroPost != null ||
                snapshot.data!.feedPosts.isNotEmpty)) {
          final feed = snapshot.data!;

          return RefreshIndicator(
            color: colors.terra,
            onRefresh: _refreshPosts,
            child: CustomScrollView(
              slivers: [
                // 1. Hero Tajuk Utama
                if (feed.heroPost != null)
                  SliverToBoxAdapter(
                    child: HeroPostCard(
                      post: feed.heroPost!,
                      badgeLabel: feed.heroPost!.sticky
                          ? 'TAJUK UTAMA'
                          : 'PILIHAN REDAKSI',
                    ),
                  ),

                // 2. Rail Horizontal Ramai Dibincangkan (Populer)
                SliverToBoxAdapter(
                  child: _buildPopularRail(context, colors),
                ),

                // 3. Section Header: Tulisan Terbaru
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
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
                        Text(
                          'Tulisan Terbaru',
                          style: AppTheme.serif(
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                            color: colors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 4. Feed Artikel dengan PostCard v2.0 (Prosa & Puisi)
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final post = feed.feedPosts[index];
                      return PostCard(post: post);
                    },
                    childCount: feed.feedPosts.length,
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ),
          );
        } else {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Belum ada tulisan untuk ditampilkan.',
                  style: AppTheme.sans(color: colors.inkMuted),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _refreshPosts,
                  child: const Text('Muat Ulang'),
                ),
              ],
            ),
          );
        }
      },
    );
  }

  Widget _buildPopularRail(BuildContext context, AppColorTokens colors) {
    return FutureBuilder<List<Post>>(
      future: _futurePopularPosts,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }
        final postsWithComments = snapshot.data!
            .where((post) => post.commentCount > 0)
            .take(5)
            .toList();

        if (postsWithComments.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: colors.terra,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Ramai Dibincangkan',
                    style: AppTheme.serif(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 228,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                itemCount: postsWithComments.length,
                itemBuilder: (context, index) {
                  final post = postsWithComments[index];
                  final heroTag = 'popular-post-image-${post.id}';
                  return Container(
                    width: 196,
                    margin: const EdgeInsets.only(right: 12.0),
                    child: Card(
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
                            Stack(
                              children: [
                                if (post.imageUrl != null)
                                  Hero(
                                    tag: heroTag,
                                    child: CachedNetworkImage(
                                      imageUrl: post.imageUrl!,
                                      width: double.infinity,
                                      height: 104,
                                      memCacheWidth: 400,
                                      fit: BoxFit.cover,
                                      placeholder: (_, _) => Container(
                                        height: 104,
                                        color: colors.bgElevated,
                                      ),
                                      errorWidget: (_, _, _) => Container(
                                        height: 104,
                                        color: colors.bgElevated,
                                        child: Icon(
                                          Icons.image_not_supported_outlined,
                                          size: 24,
                                          color: colors.inkMuted,
                                        ),
                                      ),
                                    ),
                                  )
                                else
                                  Container(
                                    height: 104,
                                    color: colors.accentSoft,
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.menu_book_rounded,
                                      color: colors.accent,
                                    ),
                                  ),
                                Positioned(
                                  top: 8,
                                  left: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.appBarBg.withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      (index + 1).toString().padLeft(2, '0'),
                                      style: AppTheme.mono(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      unescape.convert(post.title),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.serif(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        color: colors.ink,
                                        height: 1.24,
                                      ),
                                    ),
                                    const Spacer(),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.chat_bubble_outline_rounded,
                                          size: 13,
                                          color: colors.terra,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${post.commentCount} komentar',
                                          style: AppTheme.mono(
                                            fontSize: 11.5,
                                            color: colors.terra,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
