import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/models/news_model.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class NewsDetailPage extends StatefulWidget {
  final NewsModel news;

  const NewsDetailPage({super.key, required this.news});

  @override
  State<NewsDetailPage> createState() => _NewsDetailPageState();
}

class _NewsDetailPageState extends State<NewsDetailPage> {
  final NewsService _newsService = NewsService();
  final TextEditingController _commentController = TextEditingController();
  final currentUser = FirebaseAuth.instance.currentUser;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detail Berita'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Iconsax.share),
            onPressed: _shareNews,
            tooltip: 'Bagikan',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image
                  if (widget.news.imageUrl != null)
                    Image.network(
                      widget.news.imageUrl!,
                      width: double.infinity,
                      height: 250,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: double.infinity,
                          height: 250,
                          color: AppColors.divider,
                          child: const Icon(
                            Icons.image_not_supported,
                            size: 64,
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),

                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Pinned badge
                        if (widget.news.isPinned)
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.amber,
                              borderRadius: AppSpacing.roundedFull,
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.push_pin,
                                  size: 16,
                                  color: AppColors.cardBackground,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Berita Penting',
                                  style: TextStyle(
                                    color: AppColors.cardBackground,
                                    fontSize: AppTypography.bodySmall,
                                    fontWeight: AppTypography.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Title
                        Text(
                          widget.news.title,
                          style: const TextStyle(
                            fontSize: AppTypography.displaySmall,
                            fontWeight: AppTypography.bold,
                            height: 1.3,
                          ),
                        ),
                        SizedBox(height: AppSpacing.lg),

                        // Author and date
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: AppColors.primary,
                              child: Text(
                                widget.news.authorName[0].toUpperCase(),
                                style: const TextStyle(
                                  color: AppColors.cardBackground,
                                  fontWeight: AppTypography.bold,
                                  fontSize: AppTypography.headlineSmall,
                                ),
                              ),
                            ),
                            SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.news.authorName,
                                    style: const TextStyle(
                                      fontSize: AppTypography.titleMedium,
                                      fontWeight: AppTypography.semiBold,
                                    ),
                                  ),
                                  Text(
                                    DateFormat('dd MMMM yyyy, HH:mm')
                                        .format(widget.news.createdAt),
                                    style: TextStyle(
                                      fontSize: AppTypography.bodySmall,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: AppSpacing.xl),

                        // Like and comment stats
                        StreamBuilder<NewsModel?>(
                          stream:
                              _newsService.getNewsByIdStream(widget.news.id),
                          builder: (context, snapshot) {
                            final news = snapshot.data ?? widget.news;
                            final isLiked = currentUser != null &&
                                news.isLikedBy(currentUser!.uid);

                            return Row(
                              children: [
                                // Like button
                                InkWell(
                                  onTap: () => _toggleLike(),
                                  borderRadius: BorderRadius.circular(25),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isLiked
                                          ? Colors.red.withValues(alpha: 0.1)
                                          : AppColors.backgroundGrey,
                                      borderRadius: BorderRadius.circular(25),
                                      border: Border.all(
                                        color: isLiked
                                            ? Colors.red
                                            : AppColors.divider,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          isLiked
                                              ? Iconsax.heart5
                                              : Iconsax.heart,
                                          size: AppSpacing.iconSm,
                                          color: isLiked
                                              ? Colors.red
                                              : AppColors.textPrimary,
                                        ),
                                        SizedBox(width: AppSpacing.sm),
                                        Text(
                                          '${news.likeCount}',
                                          style: TextStyle(
                                            fontSize: AppTypography.titleMedium,
                                            fontWeight: AppTypography.semiBold,
                                            color: isLiked
                                                ? Colors.red
                                                : AppColors.textPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(width: AppSpacing.md),

                                // Comment count
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.backgroundGrey,
                                    borderRadius: BorderRadius.circular(25),
                                    border: Border.all(
                                      color: AppColors.divider,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Iconsax.message,
                                        size: AppSpacing.iconSm,
                                        color: AppColors.textPrimary,
                                      ),
                                      SizedBox(width: AppSpacing.sm),
                                      Text(
                                        '${news.commentCount}',
                                        style: TextStyle(
                                          fontSize: AppTypography.titleMedium,
                                          fontWeight: AppTypography.semiBold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        SizedBox(height: AppSpacing.xxl),

                        // Content
                        Text(
                          widget.news.content,
                          style: const TextStyle(
                            fontSize: AppTypography.titleLarge,
                            height: 1.7,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: AppSpacing.xxxl),

                        // Comments section
                        const Divider(thickness: 1),
                        SizedBox(height: AppSpacing.lg),
                        const Text(
                          'Komentar',
                          style: TextStyle(
                            fontSize: AppTypography.headlineSmall,
                            fontWeight: AppTypography.bold,
                          ),
                        ),
                        SizedBox(height: AppSpacing.lg),

                        // Comments list
                        StreamBuilder<List<CommentModel>>(
                          stream:
                              _newsService.getCommentsStream(widget.news.id),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(AppSpacing.xl),
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }

                            final comments = snapshot.data ?? [];

                            if (comments.isEmpty) {
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.xl),
                                  child: Text(
                                    'Belum ada komentar',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: AppTypography.titleSmall,
                                    ),
                                  ),
                                ),
                              );
                            }

                            return ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: comments.length,
                              itemBuilder: (context, index) {
                                final comment = comments[index];
                                return _buildCommentItem(comment);
                              },
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Comment input
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      currentUser?.displayName?[0].toUpperCase() ?? 'U',
                      style: const TextStyle(
                        color: AppColors.cardBackground,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText: 'Tulis komentar...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide(color: AppColors.divider),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide(color: AppColors.divider),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide:
                              const BorderSide(color: AppColors.primary),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      maxLines: null,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _submitComment(),
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  IconButton(
                    onPressed: _isSubmitting ? null : _submitComment,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Iconsax.send_1),
                    color: AppColors.primary,
                    iconSize: 24,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentItem(CommentModel comment) {
    final isOwnComment = currentUser?.uid == comment.userId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary,
            backgroundImage: comment.userPhotoUrl != null
                ? NetworkImage(comment.userPhotoUrl!)
                : null,
            child: comment.userPhotoUrl == null
                ? Text(
                    comment.userName[0].toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.cardBackground,
                      fontWeight: AppTypography.bold,
                    ),
                  )
                : null,
          ),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.backgroundGrey,
                borderRadius: AppSpacing.roundedMd,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          comment.userName,
                          style: const TextStyle(
                            fontWeight: AppTypography.semiBold,
                            fontSize: AppTypography.titleSmall,
                          ),
                        ),
                      ),
                      if (isOwnComment)
                        InkWell(
                          onTap: () => _deleteComment(comment.id),
                          child: Icon(
                            Iconsax.trash,
                            size: 16,
                            color: Colors.red[400],
                          ),
                        ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    comment.comment,
                    style: const TextStyle(
                      fontSize: AppTypography.titleSmall,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    DateFormat('dd MMM yyyy, HH:mm').format(comment.createdAt),
                    style: TextStyle(
                      fontSize: AppTypography.labelMedium,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleLike() async {
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan login terlebih dahulu')),
      );
      return;
    }

    try {
      await _newsService.toggleLike(widget.news.id, currentUser!.uid);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: $e')),
        );
      }
    }
  }

  Future<void> _submitComment() async {
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan login terlebih dahulu')),
      );
      return;
    }

    final comment = _commentController.text.trim();
    if (comment.isEmpty) return;

    setState(() => _isSubmitting = true);

    try {
      await _newsService.addComment(
        newsId: widget.news.id,
        userId: currentUser!.uid,
        userName: currentUser!.displayName ?? 'User',
        userPhotoUrl: currentUser!.photoURL,
        comment: comment,
      );

      _commentController.clear();
      FocusScope.of(context).unfocus();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Komentar berhasil ditambahkan')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menambahkan komentar: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _deleteComment(String commentId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Komentar'),
        content: const Text('Apakah Anda yakin ingin menghapus komentar ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _newsService.deleteComment(commentId, widget.news.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Komentar berhasil dihapus')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus komentar: $e')),
        );
      }
    }
  }

  void _shareNews() {
    try {
      final text = '''
${widget.news.title}

${widget.news.content}

Dibuat oleh: ${widget.news.authorName}
Tanggal: ${DateFormat('dd MMMM yyyy').format(widget.news.createdAt)}
''';

      Share.share(
        text,
        subject: widget.news.title,
      );
    } catch (e) {
      // Fallback: Copy to clipboard
      Clipboard.setData(ClipboardData(text: '''
${widget.news.title}

${widget.news.content}

Dibuat oleh: ${widget.news.authorName}
Tanggal: ${DateFormat('dd MMMM yyyy').format(widget.news.createdAt)}
''')).then((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Teks berita disalin ke clipboard'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      });
    }
  }
}
