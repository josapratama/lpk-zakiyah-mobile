import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/models/news_model.dart';
import '../../../core/models/user_model.dart';
import '../../admin/screens/news_management/create_news_page.dart';
import 'news_detail_page.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class NewsFeedPage extends StatefulWidget {
  const NewsFeedPage({super.key});

  @override
  State<NewsFeedPage> createState() => _NewsFeedPageState();
}

class _NewsFeedPageState extends State<NewsFeedPage> {
  final NewsService _newsService = NewsService();
  final AuthService _authService = AuthService();
  final currentUser = FirebaseAuth.instance.currentUser;
  UserModel? _userData;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    if (currentUser == null) return;
    final data = await _authService.getUserData(currentUser!.uid);
    if (mounted) setState(() => _userData = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text('Berita'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      floatingActionButton:
          (_userData?.isAdmin == true || _userData?.isInstructor == true)
              ? FloatingActionButton.extended(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CreateNewsPage()),
                  ),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  icon: const Icon(Iconsax.add),
                  label: const Text('Buat Berita'),
                )
              : null,
      body: StreamBuilder<List<NewsModel>>(
        stream: _newsService.getNewsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  SizedBox(height: AppSpacing.lg),
                  Text(
                    'Gagal memuat berita',
                    style: TextStyle(
                      fontSize: AppTypography.titleLarge,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          final newsList = snapshot.data ?? [];

          if (newsList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.article_outlined,
                      size: 64, color: AppColors.border),
                  SizedBox(height: AppSpacing.lg),
                  Text(
                    'Belum ada berita',
                    style: TextStyle(
                      fontSize: AppTypography.titleLarge,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: newsList.length,
            itemBuilder: (context, index) {
              final news = newsList[index];
              return _buildNewsCard(news);
            },
          );
        },
      ),
    );
  }

  Widget _buildNewsCard(NewsModel news) {
    final isLiked = currentUser != null && news.isLikedBy(currentUser!.uid);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: AppSpacing.roundedLg,
      ),
      elevation: 2,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewsDetailPage(news: news),
            ),
          );
        },
        borderRadius: AppSpacing.roundedLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            if (news.imageUrl != null)
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                child: Stack(
                  children: [
                    Image.network(
                      news.imageUrl!,
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: double.infinity,
                          height: 200,
                          color: AppColors.divider,
                          child: const Icon(
                            Icons.image_not_supported,
                            size: 64,
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),
                    if (news.isPinned)
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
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
                                size: AppSpacing.iconXs,
                                color: AppColors.cardBackground,
                              ),
                              SizedBox(width: AppSpacing.xs),
                              Text(
                                'Penting',
                                style: TextStyle(
                                  color: AppColors.cardBackground,
                                  fontSize: AppTypography.labelMedium,
                                  fontWeight: AppTypography.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

            // Content
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    news.title,
                    style: const TextStyle(
                      fontSize: AppTypography.headlineSmall,
                      fontWeight: AppTypography.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: AppSpacing.sm),

                  // Content preview
                  Text(
                    news.content,
                    style: TextStyle(
                      fontSize: AppTypography.titleSmall,
                      color: AppColors.textPrimary,
                      height: 1.5,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: AppSpacing.md),

                  // Author and date
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          news.authorName[0].toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.cardBackground,
                            fontWeight: AppTypography.bold,
                          ),
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              news.authorName,
                              style: const TextStyle(
                                fontSize: AppTypography.bodySmall,
                                fontWeight: AppTypography.semiBold,
                              ),
                            ),
                            Text(
                              DateFormat('dd MMM yyyy').format(news.createdAt),
                              style: TextStyle(
                                fontSize: AppTypography.labelMedium,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.md),

                  // Actions
                  Row(
                    children: [
                      // Like button
                      InkWell(
                        onTap: () => _toggleLike(news.id),
                        borderRadius: AppSpacing.roundedFull,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isLiked ? Iconsax.heart5 : Iconsax.heart,
                                size: AppSpacing.iconSm,
                                color: isLiked
                                    ? Colors.red
                                    : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${news.likeCount}',
                                style: TextStyle(
                                  fontSize: AppTypography.titleSmall,
                                  color: AppColors.textPrimary,
                                  fontWeight: AppTypography.semiBold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm),

                      // Comment button
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => NewsDetailPage(news: news),
                            ),
                          );
                        },
                        borderRadius: AppSpacing.roundedFull,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Iconsax.message,
                                size: AppSpacing.iconSm,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${news.commentCount}',
                                style: TextStyle(
                                  fontSize: AppTypography.titleSmall,
                                  color: AppColors.textPrimary,
                                  fontWeight: AppTypography.semiBold,
                                ),
                              ),
                            ],
                          ),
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

  Future<void> _toggleLike(String newsId) async {
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan login terlebih dahulu')),
      );
      return;
    }

    try {
      await _newsService.toggleLike(newsId, currentUser!.uid);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal: $e')),
        );
      }
    }
  }
}
