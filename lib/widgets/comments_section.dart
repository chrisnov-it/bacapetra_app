import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/comment.dart';
import '../models/post.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';
import '../utils/html_utils.dart';
import '../widgets/error_widget.dart';
import '../widgets/loading_widget.dart';

class CommentsSection extends StatefulWidget {
  final Post post;

  const CommentsSection({super.key, required this.post});

  @override
  State<CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends State<CommentsSection> {
  static const String _prefAuthorName = 'comment_author_name';
  static const String _prefAuthorEmail = 'comment_author_email';

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey _formSectionKey = GlobalKey();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();

  late Future<List<Comment>> _commentsFuture;
  bool _isSubmitting = false;
  Comment? _replyingTo;
  String? _feedbackMessage;
  bool _feedbackSuccess = false;

  @override
  void initState() {
    super.initState();
    _loadComments();
    _loadSavedIdentity();
  }

  void _loadComments() {
    _commentsFuture = ApiService.fetchComments(widget.post.id);
  }

  Future<void> _loadSavedIdentity() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedName = prefs.getString(_prefAuthorName) ?? '';
      final savedEmail = prefs.getString(_prefAuthorEmail) ?? '';
      if (mounted) {
        if (_nameController.text.isEmpty && savedName.isNotEmpty) {
          _nameController.text = savedName;
        }
        if (_emailController.text.isEmpty && savedEmail.isNotEmpty) {
          _emailController.text = savedEmail;
        }
      }
    } catch (_) {}
  }

  Future<void> _saveIdentity(String name, String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefAuthorName, name);
      await prefs.setString(_prefAuthorEmail, email);
    } catch (_) {}
  }

  void _startReply(Comment comment) {
    setState(() {
      _replyingTo = comment;
      _feedbackMessage = null;
    });

    final formCtx = _formSectionKey.currentContext;
    if (formCtx != null) {
      Scrollable.ensureVisible(
        formCtx,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        alignment: 0.15,
      );
    }
    _commentFocusNode.requestFocus();
  }

  void _cancelReply() {
    setState(() {
      _replyingTo = null;
    });
  }

  Future<void> _submitComment() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final content = _commentController.text.trim();
    final parentId = _replyingTo?.id ?? 0;

    setState(() {
      _isSubmitting = true;
      _feedbackMessage = null;
    });

    await _saveIdentity(name, email);

    final result = await ApiService.postComment(
      postId: widget.post.id,
      authorName: name,
      authorEmail: email,
      content: content,
      parent: parentId,
    );

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
      _feedbackSuccess = result.ok;
      _feedbackMessage = result.message;
      if (result.ok) {
        _commentController.clear();
        _replyingTo = null;
        _loadComments();
      }
    });
  }

  int _countAllComments(List<Comment> list) {
    var total = 0;
    for (final c in list) {
      total += 1 + _countAllComments(c.replies);
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final commentsClosed = widget.post.commentStatus.toLowerCase() == 'closed';

    return FutureBuilder<List<Comment>>(
      future: _commentsFuture,
      builder: (context, snapshot) {
        final comments = snapshot.data ?? const <Comment>[];
        final totalCount = _countAllComments(comments);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Komentar
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 12),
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
                    'Ruang Komentar',
                    style: AppTheme.serif(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                    ),
                  ),
                  if (totalCount > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.terraSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$totalCount',
                        style: AppTheme.mono(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: colors.terra,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Form Komentar Native In-App
            if (AppConstants.enableCommentPosting && !commentsClosed)
              _buildCommentForm(context, colors)
            else if (commentsClosed)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.bgElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline_rounded, size: 18, color: colors.inkMuted),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Komentar untuk tulisan ini telah ditutup.',
                        style: AppTheme.sans(
                          fontSize: 13.5,
                          color: colors.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // Daftar Komentar
            if (snapshot.connectionState == ConnectionState.waiting)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: LoadingWidget(),
              )
            else if (snapshot.hasError)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ErrorDisplayWidget(
                  message: 'Gagal memuat komentar',
                  onRetry: () {
                    setState(() {
                      _loadComments();
                    });
                  },
                ),
              )
            else if (comments.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
                child: Text(
                  'Belum ada tanggapan. Jadilah pembaca pertama yang berbagi kesan.',
                  style: AppTheme.sans(
                    fontSize: 13.5,
                    color: colors.inkMuted,
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 12),
                itemCount: comments.length,
                itemBuilder: (context, index) {
                  return CommentTile(
                    comment: comments[index],
                    onReply: AppConstants.enableCommentPosting && !commentsClosed
                        ? _startReply
                        : null,
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildCommentForm(BuildContext context, AppColorTokens colors) {
    return Container(
      key: _formSectionKey,
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: colors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_replyingTo != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: colors.terraSoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: colors.terra.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.reply_rounded, size: 16, color: colors.terra),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Membalas ${unescape.convert(_replyingTo!.authorName)}',
                        style: AppTheme.sans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colors.terra,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: _cancelReply,
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(4.0),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: colors.terra,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            Text(
              _replyingTo == null ? 'Tulis Tanggapan' : 'Tulis Balasan',
              style: AppTheme.sans(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: colors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Surel Anda tidak akan dipublikasikan. Komentar akan tampil setelah dimoderasi redaksi.',
              style: AppTheme.sans(
                fontSize: 13,
                color: colors.inkMuted,
              ),
            ),
            const SizedBox(height: 14),

            // Nama & Surel
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nama *',
                hintText: 'Nama lengkap Anda',
                isDense: true,
              ),
              validator: (val) {
                if (val == null || val.trim().length < 2) {
                  return 'Nama minimal 2 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Surel *',
                hintText: 'nama@contoh.com',
                isDense: true,
              ),
              validator: (val) {
                final v = (val ?? '').trim();
                if (v.isEmpty ||
                    !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
                  return 'Masukkan alamat surel yang valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _commentController,
              focusNode: _commentFocusNode,
              maxLines: 4,
              minLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: _replyingTo == null ? 'Komentar *' : 'Balasan Anda *',
                hintText: 'Bagikan tanggapan atau apresiasi Anda...',
                alignLabelWithHint: true,
              ),
              validator: (val) {
                if (val == null || val.trim().length < 2) {
                  return 'Isi komentar tidak boleh kosong';
                }
                return null;
              },
            ),

            if (_feedbackMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _feedbackSuccess ? colors.accentSoft : colors.terraSoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: (_feedbackSuccess ? colors.accent : colors.terra)
                        .withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      _feedbackSuccess
                          ? Icons.check_circle_outline_rounded
                          : Icons.error_outline_rounded,
                      size: 18,
                      color: _feedbackSuccess ? colors.accent : colors.terra,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _feedbackMessage!,
                        style: AppTheme.sans(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: _feedbackSuccess ? colors.accent : colors.terra,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submitComment,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded, size: 17),
                label: Text(
                  _isSubmitting
                      ? 'Mengirim...'
                      : (_replyingTo == null ? 'Kirim Komentar' : 'Kirim Balasan'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }
}

class CommentTile extends StatelessWidget {
  final Comment comment;
  final void Function(Comment comment)? onReply;
  final int depth;

  const CommentTile({
    super.key,
    required this.comment,
    this.onReply,
    this.depth = 0,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final authorName = unescape.convert(comment.authorName);
    final initial = authorName.isNotEmpty ? authorName[0].toUpperCase() : '?';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 5.0),
          padding: const EdgeInsets.all(14.0),
          decoration: BoxDecoration(
            color: depth == 0 ? colors.bgCard : colors.bgElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Penulis & Tanggal
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: colors.accentSoft,
                    child: Text(
                      initial,
                      style: AppTheme.serif(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: colors.accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          authorName,
                          style: AppTheme.sans(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: colors.ink,
                          ),
                        ),
                        Text(
                          _formatDate(comment.date),
                          style: AppTheme.mono(
                            fontSize: 12,
                            color: colors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onReply != null)
                    TextButton.icon(
                      onPressed: () => onReply!(comment),
                      style: TextButton.styleFrom(
                        foregroundColor: colors.terra,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        minimumSize: const Size(48, 36),
                      ),
                      icon: const Icon(Icons.reply_rounded, size: 16),
                      label: Text(
                        'Balas',
                        style: AppTheme.sans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: colors.terra,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              // Isi Komentar (aman untuk Light & Dark Mode)
              Html(
                data: processWpContentForApp(comment.content),
                style: {
                  'body': Style(
                    fontFamily: AppTheme.sansFontFamily,
                    fontSize: FontSize(15.5),
                    lineHeight: LineHeight.number(1.55),
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                    color: colors.inkSecondary,
                  ),
                  'p': Style(
                    margin: Margins.only(bottom: 8.0),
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
          ),
        ),

        // Balasan Berjenjang (Nested Replies)
        if (comment.replies.isNotEmpty)
          Container(
            margin: EdgeInsets.only(left: depth < 2 ? 22.0 : 12.0),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: colors.accent.withValues(alpha: 0.35),
                  width: 2,
                ),
              ),
            ),
            child: Column(
              children: comment.replies
                  .map(
                    (reply) => CommentTile(
                      comment: reply,
                      onReply: onReply,
                      depth: depth + 1,
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        return 'Hari ini';
      } else if (difference.inDays == 1) {
        return 'Kemarin';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} hari lalu';
      } else {
        return formatIndonesianDate(dateString, short: true);
      }
    } catch (_) {
      return dateString;
    }
  }
}
