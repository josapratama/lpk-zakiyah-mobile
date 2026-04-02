import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:provider/provider.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/models/news_model.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../news/screens/news_feed_page.dart';
import '../../../news/screens/news_detail_page.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class StudentNewsCarousel extends StatefulWidget {
  const StudentNewsCarousel({super.key});

  @override
  State<StudentNewsCarousel> createState() => _StudentNewsCarouselState();
}

class _StudentNewsCarouselState extends State<StudentNewsCarousel> {
  final PageController _pageController = PageController();
  final NewsService _newsService = NewsService();
  int _currentPage = 0;
  List<NewsModel>? _cachedNews;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      final page = _pageController.page?.round() ?? 0;
      if (page != _currentPage) {
        setState(() {
          _currentPage = page;
        });
      }
    });
    _loadNews();
  }

  Future<void> _loadNews() async {
    final news = await _newsService.getNewsStream().first;
    if (mounted) {
      setState(() {
        _cachedNews = news.take(10).toList();
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                lang.t('news_latest'),
                style: const TextStyle(
                  fontSize: AppTypography.headlineSmall,
                  fontWeight: AppTypography.bold,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NewsFeedPage(),
                    ),
                  );
                },
                child: Text(lang.t('view_all')),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          _cachedNews == null
              ? const SizedBox(
                  height: 200,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  ),
                )
              : _cachedNews!.isEmpty
                  ? SizedBox(
                      height: 200,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.article_outlined,
                                size: AppSpacing.iconXxl, color: AppColors.border),
                            SizedBox(height: AppSpacing.sm),
                            Text(
                              lang.t('no_news'),
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        SizedBox(
                          height: 200,
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: _cachedNews!.length,
                            itemBuilder: (context, index) {
                              final news = _cachedNews![index];
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          NewsDetailPage(news: news),
                                    ),
                                  );
                                },
                                child: Container(
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 5),
                                  decoration: BoxDecoration(
                                    borderRadius: AppSpacing.roundedSm,
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            Colors.grey.withValues(alpha: 0.3),
                                        spreadRadius: 2,
                                        blurRadius: 5,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: AppSpacing.roundedSm,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        news.imageUrl != null
                                            ? Image.network(
                                                news.imageUrl!,
                                                fit: BoxFit.cover,
                                                errorBuilder: (context, error,
                                                    stackTrace) {
                                                  return Container(
                                                    color: AppColors.divider,
                                                    child: const Icon(
                                                      Icons.image_not_supported,
                                                      size: 64,
                                                      color: Colors.grey,
                                                    ),
                                                  );
                                                },
                                              )
                                            : Container(
                                                color: AppColors.divider,
                                                child: const Icon(
                                                  Icons.article,
                                                  size: 64,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                        Align(
                                          alignment: Alignment.bottomLeft,
                                          child: Container(
                                            padding: const EdgeInsets.all(AppSpacing.sm),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.bottomCenter,
                                                end: Alignment.topCenter,
                                                colors: [
                                                  Colors.black
                                                      .withValues(alpha: 0.7),
                                                  Colors.transparent,
                                                ],
                                              ),
                                            ),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  news.title,
                                                  style: const TextStyle(
                                                    color: AppColors.cardBackground,
                                                    fontWeight: AppTypography.bold,
                                                  ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                                SizedBox(height: AppSpacing.xs),
                                                Text(
                                                  news.authorName,
                                                  style: const TextStyle(
                                                    color: Colors.white70,
                                                    fontSize: AppTypography.labelMedium,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        if (news.isPinned)
                                          Positioned(
                                            top: 12,
                                            right: 12,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.amber,
                                                borderRadius:
                                                    AppSpacing.roundedMd,
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Icon(
                                                    Icons.push_pin,
                                                    size: AppSpacing.iconXs,
                                                    color: AppColors.cardBackground,
                                                  ),
                                                  SizedBox(width: AppSpacing.xs),
                                                  Text(
                                                    lang.t('pinned'),
                                                    style: const TextStyle(
                                                      color: AppColors.cardBackground,
                                                      fontSize: AppTypography.labelMedium,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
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
                        const SizedBox(height: 10),
                        Center(
                          child: AnimatedSmoothIndicator(
                            activeIndex: _currentPage,
                            count: _cachedNews!.length,
                            effect: const WormEffect(
                              dotColor: Colors.grey,
                              activeDotColor:
                                  AppColors.primary,
                              dotHeight: 8.0,
                              dotWidth: 8.0,
                              spacing: 5.0,
                            ),
                          ),
                        ),
                      ],
                    ),
        ],
      ),
    );
  }
}
