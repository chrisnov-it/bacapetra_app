// lib/screens/daftar_artikel_rubrik_screen.dart

import 'package:flutter/material.dart';

import '../models/post.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../theme/rubrik_colors.dart';
import '../utils/html_utils.dart';
import '../widgets/post_card.dart';

class DaftarArtikelRubrikScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;
  final String? categorySlug;

  const DaftarArtikelRubrikScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
    this.categorySlug,
  });

  @override
  State<DaftarArtikelRubrikScreen> createState() =>
      _DaftarArtikelRubrikScreenState();
}

class _DaftarArtikelRubrikScreenState extends State<DaftarArtikelRubrikScreen> {
  final List<Post> _posts = [];
  int _currentPage = 1;
  bool _isLoading = false;
  bool _hasMore = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _fetchPosts();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading) {
      _fetchPosts();
    }
  }

  Future<void> _fetchPosts() async {
    if (!_hasMore || _isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final newPosts = await ApiService.fetchPostsByCategory(
        widget.categoryId,
        page: _currentPage,
      );
      if (!mounted) return;
      setState(() {
        if (newPosts.isEmpty) {
          _hasMore = false;
        } else {
          _posts.addAll(newPosts);
          _currentPage++;
        }
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasMore = false;
      });

      final errorString = e.toString();
      if (!errorString.contains('Status: 400') &&
          !errorString.contains('empty')) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat tulisan: $e')),
        );
      }
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _posts.clear();
      _currentPage = 1;
      _hasMore = true;
      _isLoading = false;
    });
    await _fetchPosts();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = RubrikColors.forNameOrSlug(
      widget.categorySlug,
      widget.categoryName,
      Theme.of(context).brightness,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(unescape.convert(widget.categoryName)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(
            height: 3,
            width: double.infinity,
            color: palette.border,
          ),
        ),
      ),
      body: RefreshIndicator(
        color: colors.terra,
        onRefresh: _refresh,
        child: _buildPostList(colors),
      ),
    );
  }

  Widget _buildPostList(AppColorTokens colors) {
    if (_posts.isEmpty && _isLoading) {
      return Center(child: CircularProgressIndicator(color: colors.accent));
    } else if (_posts.isEmpty && !_hasMore) {
      return Center(
        child: Text(
          'Tidak ada tulisan di rubrik ini.',
          style: AppTheme.sans(color: colors.inkMuted),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(vertical: 10),
      itemCount: _posts.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _posts.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: colors.accent,
              ),
            ),
          );
        }

        return PostCard(post: _posts[index]);
      },
    );
  }
}
