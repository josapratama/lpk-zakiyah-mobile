import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../berita/screens/news_feed_page.dart';

class StudentNewsCarousel extends StatefulWidget {
  const StudentNewsCarousel({super.key});

  @override
  State<StudentNewsCarousel> createState() => _StudentNewsCarouselState();
}

class _StudentNewsCarouselState extends State<StudentNewsCarousel> {
  final PageController _pageController = PageController(viewportFraction: 0.9);
  int _currentPage = 0;

  // Dummy data berita dengan foto
  final List<Map<String, String>> _newsItems = [
    {
      'judul': 'siklus Bulan',
      'foto': 'assets/siklusbulan.jpeg',
    },
    {
      'judul': 'Ancaman Hacker terancam',
      'foto': 'assets/ancaman.jpeg',
    },
    {
      'judul': 'Java Script',
      'foto': 'assets/javascript.jpeg',
    },
    {
      'judul': 'Kementrian Tranmigrasi',
      'foto': 'assets/kementrans.jpeg',
    },
    {
      'judul': 'Penjelasan PNS',
      'foto': 'assets/pns.jpeg',
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page?.round() ?? 0;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Berita Terbaru',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const NewsFeedPage()),
                  );
                },
                child: const Text('Lihat Semua'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: PageView.builder(
              controller: _pageController,
              itemCount: _newsItems.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const NewsFeedPage()),
                    );
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            _newsItems[index]['foto']!,
                            fit: BoxFit.cover,
                          ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  Colors.black.withValues(alpha: 0.8),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 16,
                            left: 16,
                            right: 16,
                            child: Text(
                              _newsItems[index]['judul']!,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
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
          const SizedBox(height: 12),
          Center(
            child: AnimatedSmoothIndicator(
              activeIndex: _currentPage,
              count: _newsItems.length,
              effect: const WormEffect(
                dotColor: Color.fromARGB(255, 220, 220, 220),
                activeDotColor: Color.fromARGB(255, 130, 160, 130),
                dotHeight: 8.0,
                dotWidth: 8.0,
                spacing: 5.0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
