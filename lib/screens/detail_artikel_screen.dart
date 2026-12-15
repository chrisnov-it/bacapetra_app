import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:logging/logging.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/author.dart';
import '../models/post.dart';
import '../providers/bookmark_provider.dart';
import '../providers/font_size_provider.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/html_utils.dart';
import '../widgets/comments_section.dart';
import '../widgets/post_card.dart';
import 'author_screen.dart';
import 'webview_screen.dart';

class DetailArtikelScreen extends StatefulWidget {
  final Post post;
  final String? heroTag;

  const DetailArtikelScreen({super.key, required this.post, this.heroTag});

  @override
  State<DetailArtikelScreen> createState() => _DetailArtikelScreenState();
}

class _DetailArtikelScreenState extends State<DetailArtikelScreen> {
  final Logger _logger = Logger('DetailArtikelScreen');
  final ScrollController _scrollController = ScrollController();
  bool _isSavedOffline = false;
  bool _isSavingOffline = false;
  final ValueNotifier<double> _scrollProgress = ValueNotifier(0.0);
  late String _readingTime;
  late String _processedHtml;

  @override
  void initState() {
    super.initState();
    _checkOfflineStatus();
    _readingTime = calculateReadingTime(
      widget.post.content,
      isPoetry: widget.post.isPoetry,
    );
    _processedHtml = processWpContentForApp(
      widget.post.content,
      isPoetry: widget.post.isPoetry,
    );
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.hasClients) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.position.pixels;
      if (maxScroll > 0) {
        _scrollProgress.value = (currentScroll / maxScroll).clamp(0.0, 1.0);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _scrollProgress.dispose();
    super.dispose();
  }

  /// Menangani klik tautan di dalam isi artikel:
  /// - Internal `/tag/<slug>` maupun `/penulis/<slug>` -> buka `AuthorScreen`
  /// - Internal artikel lain di `bacapetra.co` -> buka `DetailArtikelScreen`
  /// - Tautan eksternal -> buka `WebviewScreen` (dengan normalisasi URL publik)
  Future<void> _handleLinkTap(BuildContext context, String? url) async {
    if (url == null || url.trim().isEmpty) return;

    final rawUrl = url.trim();
    final isRelative = rawUrl.startsWith('/');
    final resolvedUrl = isRelative ? '${AppConstants.webBaseUrl}$rawUrl' : rawUrl;
    final uri = Uri.tryParse(resolvedUrl);
    if (uri == null) return;

    final isInternal = isRelative || uri.host.endsWith('bacapetra.co');
    if (isInternal) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const Center(child: CircularProgressIndicator());
        },
      );

      final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
      final isAuthorLink =
          segments.contains('tag') || segments.contains('penulis');

      if (isAuthorLink && segments.isNotEmpty) {
        final slug = segments.last;
        final author = await ApiService.fetchAuthorBySlug(slug);
        if (context.mounted) {
          Navigator.pop(context); // Dismiss loading dialog
          if (author != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AuthorScreen(
                  tagId: author.id,
                  authorName: author.name,
                  initialAuthor: author,
                ),
              ),
            );
            return;
          }
        }
      } else if (segments.isNotEmpty) {
        final slug = segments.last;
        final newPost = await ApiService.fetchPostBySlug(slug);
        if (context.mounted) {
          Navigator.pop(context); // Dismiss loading dialog
          if (newPost != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailArtikelScreen(post: newPost),
              ),
            );
            return;
          }
        }
      } else if (context.mounted) {
        Navigator.pop(context);
      }

      if (context.mounted) {
        _openInWebView(context, AppConstants.normalizePublicUrl(resolvedUrl));
      }
    } else {
      _openInWebView(context, resolvedUrl);
    }
  }

  Future<void> _openContributor(ContributorRef ref) async {
    if (!ref.isTag) return;
    if (ref.id != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AuthorScreen(
            tagId: ref.id!,
            authorName: ref.name,
          ),
        ),
      );
      return;
    }
    if (ref.slug.isNotEmpty) {
      final author = await ApiService.fetchAuthorBySlug(ref.slug);
      if (mounted && author != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AuthorScreen(
              tagId: author.id,
              authorName: author.name,
              initialAuthor: author,
            ),
          ),
        );
      }
    }
  }

  void _openInWebView(BuildContext context, String url) async {
    final safeUrl = AppConstants.normalizePublicUrl(url);
    if (await canLaunchUrl(Uri.parse(safeUrl))) {
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WebviewScreen(url: safeUrl, title: 'BacaPetra'),
          ),
        );
      }
    } else {
      _logger.warning('Could not launch $safeUrl');
    }
  }

  Future<void> _checkOfflineStatus() async {
    try {
      final isSaved = await DatabaseHelper.instance.isPostSavedOffline(
        widget.post.id,
      );
      if (mounted) {
        setState(() {
          _isSavedOffline = isSaved;
        });
      }
    } catch (e) {
      _logger.warning('Failed to check offline status: $e');
    }
  }

  Future<void> _toggleOfflineSave() async {
    if (_isSavingOffline) return;

    setState(() {
      _isSavingOffline = true;
    });

    try {
      if (_isSavedOffline) {
        await DatabaseHelper.instance.removeOfflinePost(widget.post.id);
        if (mounted) {
          setState(() => _isSavedOffline = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Artikel dihapus dari penyimpanan offline'),
            ),
          );
        }
      } else {
        await DatabaseHelper.instance.savePostForOffline(widget.post);
        if (mounted) {
          setState(() => _isSavedOffline = true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Artikel disimpan untuk dibaca offline'),
            ),
          );
        }
      }
    } catch (e) {
      _logger.severe('Failed to toggle offline save: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan artikel: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSavingOffline = false);
      }
    }
  }

  void _showFontSizeSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final colors = context.colors;
        return Consumer<FontSizeProvider>(
          builder: (context, fontSizeProvider, _) {
            final pct = (fontSizeProvider.fontSizeScale * 100).round();
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: colors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ukuran Huruf Bacaan',
                        style: AppTheme.serif(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: colors.ink,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: colors.terraSoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$pct%',
                          style: AppTheme.mono(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: colors.terra,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: fontSizeProvider.decreaseFontSize,
                          icon: const Icon(Icons.text_decrease_rounded),
                          label: const Text('Perkecil'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton(
                        onPressed: fontSizeProvider.resetFontSize,
                        child: const Text('Reset'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: fontSizeProvider.increaseFontSize,
                          icon: const Icon(Icons.text_increase_rounded),
                          label: const Text('Perbesar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showShareDialog() {
    final articleTitle = unescape.convert(widget.post.title);
    final articleUrl = widget.post.publicUrl;
    final shareText =
        'Baca tulisan menarik "$articleTitle" di BacaPetra\n\n$articleUrl';

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final colors = context.colors;
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 18),
                decoration: BoxDecoration(
                  color: colors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                'Bagikan Tulisan',
                style: AppTheme.serif(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: colors.ink,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.share_rounded, color: colors.accent),
                title: const Text('Bagikan'),
                subtitle: const Text('Kirim ke aplikasi lain'),
                onTap: () {
                  Navigator.pop(context);
                  SharePlus.instance.share(ShareParams(text: shareText));
                },
              ),
              ListTile(
                leading: Icon(Icons.copy_rounded, color: colors.accent),
                title: const Text('Salin Tautan'),
                subtitle: Text(
                  articleUrl,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: articleUrl));
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Tautan berhasil disalin ke clipboard'),
                      ),
                    );
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.message_rounded, color: Color(0xFF25D366)),
                title: const Text('WhatsApp'),
                subtitle: const Text('Bagikan via WhatsApp'),
                onTap: () async {
                  Navigator.pop(context);
                  final whatsappUrl =
                      'https://wa.me/?text=${Uri.encodeComponent(shareText)}';
                  if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
                    await launchUrl(
                      Uri.parse(whatsappUrl),
                      mode: LaunchMode.externalApplication,
                    );
                  } else if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('WhatsApp tidak terinstall'),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _openImageViewer(List<GalleryImageItem> items, int initialIndex) {
    final pageController = PageController(initialPage: initialIndex);
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.92),
      builder: (context) {
        return Dialog.fullscreen(
          backgroundColor: Colors.transparent,
          child: Stack(
            children: [
              PageView.builder(
                controller: pageController,
                itemCount: items.length,
                itemBuilder: (context, idx) {
                  return InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4.0,
                    child: Center(
                      child: CachedNetworkImage(
                        imageUrl: items[idx].fullUrl,
                        fit: BoxFit.contain,
                        placeholder: (_, _) => const CircularProgressIndicator(
                          color: Colors.white,
                        ),
                        errorWidget: (_, _, _) => const Icon(
                          Icons.broken_image_outlined,
                          color: Colors.white70,
                          size: 48,
                        ),
                      ),
                    ),
                  );
                },
              ),
              Positioned(
                top: MediaQuery.of(context).padding.top + 8,
                right: 12,
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dateText = formatIndonesianDate(widget.post.date, short: false);
    final serifFamily = AppTheme.serifFontFamily;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.post.displayCategoryName ?? 'BacaPetra',
          style: AppTheme.sans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        actions: [
          Consumer<BookmarkProvider>(
            builder: (context, bookmarkProvider, child) {
              final isBookmarked = bookmarkProvider.isBookmarked(widget.post.id);
              return IconButton(
                icon: Icon(
                  isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: isBookmarked ? colors.terraOnAccent : Colors.white,
                ),
                tooltip: isBookmarked ? 'Hapus Bookmark' : 'Simpan Bookmark',
                onPressed: () => bookmarkProvider.toggleBookmark(widget.post.id),
              );
            },
          ),
          IconButton(
            icon: _isSavingOffline
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Icon(
                    _isSavedOffline
                        ? Icons.offline_pin_rounded
                        : Icons.download_outlined,
                    color: _isSavedOffline ? colors.terraOnAccent : Colors.white,
                  ),
            onPressed: _toggleOfflineSave,
            tooltip: _isSavedOffline
                ? 'Hapus dari offline'
                : 'Simpan untuk offline',
          ),
          IconButton(
            icon: const Icon(Icons.format_size_rounded),
            onPressed: _showFontSizeSheet,
            tooltip: 'Ukuran Huruf',
          ),
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: _showShareDialog,
            tooltip: 'Bagikan artikel',
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 20, 18, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Rubrik Pill
                      if (widget.post.displayCategoryName != null) ...[
                        RubrikPill(
                          label: widget.post.displayCategoryName!,
                          slug: widget.post.primaryCategorySlug,
                        ),
                        const SizedBox(height: 12),
                      ],

                      // Judul Editorial (Newsreader)
                      Text(
                        unescape.convert(widget.post.title),
                        style: AppTheme.serif(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          color: colors.ink,
                          height: 1.24,
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Byline Penulis & Penerjemah (bisa diketuk menuju profil penulis)
                      if (widget.post.contributor != null)
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            Text(
                              'Oleh ',
                              style: AppTheme.sans(
                                fontSize: 14.5,
                                color: colors.inkMuted,
                              ),
                            ),
                            InkWell(
                              onTap: () => _openContributor(widget.post.contributor!),
                              borderRadius: BorderRadius.circular(4),
                              child: Text(
                                widget.post.contributor!.name,
                                style: AppTheme.sans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: colors.terra,
                                ),
                              ),
                            ),
                            if (widget.post.translator != null) ...[
                              Text(
                                ', terj. ',
                                style: AppTheme.sans(
                                  fontSize: 14.5,
                                  color: colors.inkMuted,
                                ),
                              ),
                              InkWell(
                                onTap: () => _openContributor(widget.post.translator!),
                                borderRadius: BorderRadius.circular(4),
                                child: Text(
                                  widget.post.translator!.name,
                                  style: AppTheme.sans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: colors.accent,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),

                      const SizedBox(height: 8),

                      // Metadata tanggal & waktu baca (JetBrains Mono)
                      Row(
                        children: [
                          if (dateText.isNotEmpty) ...[
                            Text(
                              dateText,
                              style: AppTheme.mono(
                                fontSize: 12.5,
                                color: colors.inkMuted,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              child: Text(
                                '·',
                                style: AppTheme.mono(
                                  fontSize: 12.5,
                                  color: colors.inkMuted,
                                ),
                              ),
                            ),
                          ],
                          Icon(
                            Icons.schedule_rounded,
                            size: 15,
                            color: colors.inkMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _readingTime,
                            style: AppTheme.mono(
                              fontSize: 12.5,
                              color: colors.inkMuted,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      // Gambar Utama
                      if (widget.post.imageUrl != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 18.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14.0),
                            child: Hero(
                              tag: widget.heroTag ?? 'post-image-${widget.post.id}',
                              child: CachedNetworkImage(
                                imageUrl: widget.post.imageUrl!,
                                width: double.infinity,
                                memCacheWidth: 1000,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  height: 210,
                                  color: colors.bgElevated,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: colors.accent,
                                    ),
                                  ),
                                ),
                                errorWidget: (context, url, error) => Container(
                                  height: 180,
                                  color: colors.bgElevated,
                                  child: Icon(
                                    Icons.broken_image_outlined,
                                    size: 42,
                                    color: colors.inkMuted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                      // Isi Konten Sastra (Newsreader + Puisi + Galeri Grid)
                      Consumer<FontSizeProvider>(
                        builder: (context, fontSizeProvider, child) {
                          final scale = fontSizeProvider.fontSizeScale;
                          return Html(
                            data: _processedHtml,
                            style: {
                              'body': Style(
                                margin: Margins.zero,
                                padding: HtmlPaddings.zero,
                                fontFamily: serifFamily,
                                fontSize: FontSize(21.0 * scale),
                                lineHeight: LineHeight.number(
                                  widget.post.isPoetry ? 1.78 : 1.85,
                                ),
                                color: colors.ink,
                              ),
                              'p': Style(
                                margin: Margins.only(
                                  bottom: widget.post.isPoetry ? 20.0 : 16.0,
                                ),
                                color: colors.ink,
                              ),
                              'blockquote': Style(
                                margin: Margins.symmetric(vertical: 16.0),
                                padding: HtmlPaddings.only(left: 16, top: 6, bottom: 6),
                                border: Border(
                                  left: BorderSide(color: colors.accent, width: 3),
                                ),
                                backgroundColor: colors.bgElevated,
                                fontStyle: FontStyle.italic,
                                color: colors.inkSecondary,
                              ),
                              'hr': Style(
                                margin: Margins.symmetric(vertical: 22.0),
                                border: Border(
                                  bottom: BorderSide(color: colors.border, width: 1),
                                ),
                              ),
                              'a': Style(
                                color: colors.terra,
                                textDecoration: TextDecoration.underline,
                                textDecorationColor: colors.terra.withValues(alpha: 0.5),
                                fontWeight: FontWeight.w500,
                              ),
                              'figcaption': Style(
                                fontFamily: AppTheme.sansFontFamily,
                                fontSize: FontSize(13.5 * scale),
                                color: colors.inkMuted,
                                margin: Margins.only(top: 6, bottom: 14),
                              ),
                            },
                            extensions: [
                              TagExtension(
                                tagsToExtend: {'wp-gallery'},
                                builder: (extensionContext) {
                                  final items = extractGalleryItems(
                                    extensionContext.innerHtml,
                                  );
                                  if (items.isEmpty) {
                                    return const SizedBox.shrink();
                                  }
                                  final crossAxisCount =
                                      items.length == 2 ? 2 : 3;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    child: GridView.builder(
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemCount: items.length,
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: crossAxisCount,
                                        crossAxisSpacing: 8,
                                        mainAxisSpacing: 8,
                                        childAspectRatio: 1.0,
                                      ),
                                      itemBuilder: (context, idx) {
                                        return GestureDetector(
                                          onTap: () => _openImageViewer(items, idx),
                                          child: ClipRRect(
                                            borderRadius: BorderRadius.circular(10),
                                            child: CachedNetworkImage(
                                              imageUrl: items[idx].thumbUrl,
                                              memCacheWidth: 400,
                                              fit: BoxFit.cover,
                                              placeholder: (_, _) => Container(
                                                color: colors.bgElevated,
                                              ),
                                              errorWidget: (_, _, _) => Container(
                                                color: colors.bgElevated,
                                                child: Icon(
                                                  Icons.broken_image_outlined,
                                                  color: colors.inkMuted,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),
                            ],
                            onLinkTap: (url, attributes, element) {
                              _handleLinkTap(context, url);
                            },
                            shrinkWrap: true,
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 18),
                  child: Divider(),
                ),

                // Comments Section
                CommentsSection(post: widget.post),

                // Share Section at the end of article
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(
                    color: colors.bgCard,
                    borderRadius: BorderRadius.circular(14.0),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colors.accentSoft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.share_rounded,
                          size: 24,
                          color: colors.accent,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Menikmati tulisan ini?',
                        style: AppTheme.serif(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: colors.ink,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Bagikan kepada kawan baca Anda agar gagasan dan karya ini terus menyebar.',
                        style: AppTheme.sans(
                          fontSize: 13.5,
                          color: colors.inkMuted,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _showShareDialog,
                              icon: const Icon(Icons.share_rounded, size: 18),
                              label: const Text('Bagikan'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await Clipboard.setData(
                                  ClipboardData(text: widget.post.publicUrl),
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Tautan berhasil disalin ke clipboard',
                                      ),
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(Icons.copy_rounded, size: 18),
                              label: const Text('Salin Tautan'),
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

          // Reading Progress Bar (Terakota)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ValueListenableBuilder<double>(
              valueListenable: _scrollProgress,
              builder: (context, progress, child) {
                return LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(colors.terra),
                  minHeight: 3,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
