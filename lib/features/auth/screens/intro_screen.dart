import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'login_page.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class IntroScreen extends StatefulWidget {
  @override
  _IntroScreenState createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<Map<String, String>> _introData = [
    {
      "title": "Selamat Datang di LKP Zakiyah",
      "subtitle": "Platform modern untuk kemudahan administrasi",
      "image": "assets/intro1.png",
    },
    {
      "title": "Efisien & Praktis",
      "subtitle": "Pantau data, presensi, dan lainnya hanya dari ponsel",
      "image": "assets/intro2.png",
    },
    {
      "title": "Akses Di Mana Saja",
      "subtitle": "Gunakan aplikasi kapanpun dan dimanapun",
      "image": "assets/intro3.png",
    },
  ];

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  void _nextPage() {
    if (_currentIndex < _introData.length - 1) {
      _pageController.nextPage(
        duration: Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevPage() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFEFEFEF),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _introData.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      final data = _introData[index];
                      return SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            children: [
                              SizedBox(height: 30),
                              data["image"]!.endsWith(".json")
                                  ? Lottie.asset(
                                      data["image"]!,
                                      height: 250,
                                    )
                                  : Image.asset(
                                      data["image"]!,
                                      height: 250,
                                    ),
                              SizedBox(height: 30),
                              Text(
                                data["title"]!,
                                style: TextStyle(
                                    fontSize: AppTypography.displaySmall, fontWeight: AppTypography.bold),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: AppSpacing.xl),
                              Text(
                                data["subtitle"]!,
                                style: TextStyle(fontSize: AppTypography.titleLarge),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: AppSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_introData.length, (index) {
                    return AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      margin: EdgeInsets.symmetric(horizontal: 4),
                      width: _currentIndex == index ? 20 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            _currentIndex == index ? Colors.green : Colors.grey,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    );
                  }),
                ),
                SizedBox(height: AppSpacing.xl),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30.0),
                  child: ElevatedButton(
                    onPressed: _goToLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppSpacing.roundedFull,
                      ),
                    ),
                    child: Text(
                      _currentIndex == _introData.length - 1
                          ? "Mulai"
                          : "Lewati",
                      style: TextStyle(
                        fontSize: AppTypography.titleLarge,
                        color: AppColors.cardBackground,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: AppSpacing.xl),
              ],
            ),
            // Panah kiri
            if (_currentIndex > 0)
              Positioned(
                left: 10,
                bottom: 100, // posisikan sejajar dengan indikator
                child: IconButton(
                  icon: Icon(Icons.arrow_back_ios, color: Colors.green),
                  onPressed: _prevPage,
                ),
              ),
            // Panah kanan
            if (_currentIndex < _introData.length - 1)
              Positioned(
                right: 10,
                bottom: 100, // posisikan sejajar dengan indikator
                child: IconButton(
                  icon: Icon(Icons.arrow_forward_ios, color: Colors.green),
                  onPressed: _nextPage,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
