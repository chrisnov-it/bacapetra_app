// lib/screens/popular_screen.dart

import 'package:flutter/material.dart';
import 'package:logging/logging.dart';

import '../models/post.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../widgets/post_card.dart';

final Logger _logger = Logger('PopularScreen');

class PopularScreen extends StatefulWidget {
  const PopularScreen({super.key});

  @override
  State<PopularScreen> createState() => _PopularScreenState();
}

class _PopularScreenState extends State<PopularScreen> {
  late Future<List<Post>> _futurePosts;

  @override
  void initState() {
    super.initState();
    _futurePosts = ApiService.fetchPopularPosts(perPage: 20);
  }

  Future<void> _refreshPosts() async {
    setState(() {
      _futurePosts = ApiService.fetchPopularPosts(perPage: 20);
    });
    try {
      await _futurePosts;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FutureBuilder<List<Post>>(
      future: _futurePosts,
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
                  Icon(Icons.cloud_off_rounded, size: 48, color: colors.inkMuted),
                  const SizedBox(height: 12),
                  Text(
                    'Gagal memuat tulisan populer',
                    style: AppTheme.serif(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshPosts,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          final posts = snapshot.data!;
          return RefreshIndicator(
            color: colors.terra,
            onRefresh: _refreshPosts,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 4,
                              height: 22,
                              decoration: BoxDecoration(
                                color: colors.terra,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Komentar Terbanyak',
                              style: AppTheme.serif(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: colors.ink,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Karya terbaru yang paling banyak memantik percakapan pembaca.',
                          style: AppTheme.sans(
                            fontSize: 13.5,
                            color: colors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final post = posts[index];
                      return PostCard(
                        post: post,
                        heroTag: 'popular-list-image-${post.id}',
                        rankNumber: index + 1,
                        showCommentBadge: true,
                      );
                    },
                    childCount: posts.length,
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
                  'Belum ada tulisan populer untuk ditampilkan.',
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
}
