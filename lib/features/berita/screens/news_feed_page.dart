import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/services/news_service.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/models/news_model.dart';
import '../../../core/providers/language_provider.dart';
import 'news_detail_page.dart';
import 'package:intl/intl.dart';

class NewsFeedPage extends StatelessWidget {
  const NewsFeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final newsService = NewsService();
    final authService = AuthService();
    final lang = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(lang.t('news')),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<NewsModel>>(
        stream: newsService.getNewsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 60, color: Colors.red),
                  SizedBox(height: 16),
                  Text(lang.t('error')),
                  SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      // Refresh
                    },
                    child: Text(lang.t('retry')),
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
                  Icon(Icons.article_outlined, size: 60, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(lang.t('no_data')),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              // Refresh handled by stream
              await Future.delayed(Duration(milliseconds: 500));
            },
            child: ListView.builder(
              padding: EdgeInsets.all(8),
              itemCount: newsList.length,
              itemBuilder: (context, index) {
                final news = newsList[index];
                final currentUserId = authService.currentUser?.uid ?? '';

                return NewsCard(
                  news: news,
                  currentUserId: currentUserId,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NewsDetailPage(news: news),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class NewsCard extends StatelessWidget {
  final NewsModel news;
  final String currentUserId;
  final VoidCallback onTap;

  const NewsCard({
    super.key,
    required this.news,
    required this.currentUserId,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final newsService = NewsService();
    final lang = Provider.of<LanguageProvider>(context);
    final isLiked = news.isLikedBy(currentUserId);

    return Card(
      margin: EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header (Author & Date)
            Padding(
              padding: EdgeInsets.all(12),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Color.fromARGB(255, 130, 160, 130),
                    child: Text(
                      news.authorName[0].toUpperCase(),
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          news.authorName,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          _formatDate(news.createdAt),
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Image (if exists)
            if (news.imageUrl != null)
              Image.network(
                news.imageUrl!,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 200,
                    color: Colors.grey[300],
                    child: Icon(Icons.broken_image, size: 50),
                  );
                },
              ),

            // Content
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    news.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 8),
                  Text(
                    news.content,
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 14,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            Divider(height: 1),

            // Actions (Like & Comment)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  // Like Button
                  IconButton(
                    icon: Icon(
                      isLiked ? Icons.favorite : Icons.favorite_border,
                      color: isLiked ? Colors.red : Colors.grey[600],
                    ),
                    onPressed: () async {
                      try {
                        await newsService.toggleLike(news.id, currentUserId);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(lang.t('error'))),
                        );
                      }
                    },
                  ),
                  Text(
                    '${news.likeCount}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  SizedBox(width: 16),

                  // Comment Button
                  IconButton(
                    icon: Icon(Icons.comment_outlined, color: Colors.grey[600]),
                    onPressed: onTap,
                  ),
                  Text(
                    '${news.commentCount}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),

                  Spacer(),

                  // Share Button
                  IconButton(
                    icon: Icon(Icons.share_outlined, color: Colors.grey[600]),
                    onPressed: () {
                      // TODO: Implement share
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(lang.t('share_feature_coming_soon'))),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 7) {
      return DateFormat('dd MMM yyyy').format(date);
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
