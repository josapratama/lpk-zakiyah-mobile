import 'dart:async'; // Tambahkan ini

import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../dashboard/screens/dashboard_page.dart';
import 'register_page.dart';

void main() => runApp(MaterialApp(home: LoginPage()));

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isAgreed = false;

  final FocusNode _usernameFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  bool _isUsernameFocused = false;
  bool _isPasswordFocused = false;

  late PageController _pageController;
  Timer? _autoSlideTimer;
  int currentPage = 0;

  List<String> headlines = [
    "Mempermudah pengelolaan cuti.",
    "Mengurangi kecurangan.",
    "Efisien",
    "Dapat diakses dimana saja dan kapan saja",
    "Meningkatkan produktivitas"
  ];

  void _login() {
    if (_usernameController.text == "" &&
        _passwordController.text == "" &&
        _isAgreed) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => MyApp(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(2.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.easeInOut;

            var tween =
                Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            var offsetAnimation = animation.drive(tween);

            return SlideTransition(position: offsetAnimation, child: child);
          },
          transitionDuration: Duration(milliseconds: 700),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text("Login Gagal atau Anda belum menyetujui syarat")));
    }
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startAutoSlide(); // Mulai auto-slide

    _usernameFocusNode.addListener(() {
      setState(() {
        _isUsernameFocused = _usernameFocusNode.hasFocus;
      });
    });
    _passwordFocusNode.addListener(() {
      setState(() {
        _isPasswordFocused = _passwordFocusNode.hasFocus;
      });
    });
  }

  void _startAutoSlide() {
    _autoSlideTimer = Timer.periodic(Duration(seconds: 4), (timer) {
      if (_pageController.hasClients) {
        currentPage++;
        if (currentPage >= headlines.length) currentPage = 0;
        _pageController.animateToPage(
          currentPage,
          duration: Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _usernameFocusNode.dispose();
    _passwordFocusNode.dispose();
    _pageController.dispose();
    _autoSlideTimer?.cancel(); // Hentikan timer
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double containerWidth = MediaQuery.of(context).size.width * 0.8;

    return Scaffold(
      body: Column(
        children: [
          Container(
            width: double.infinity,
            height: MediaQuery.of(context).size.height * 0.4,
            decoration: BoxDecoration(
              color: Color.fromARGB(255, 255, 255, 255),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  height: 100,
                  width: double.infinity,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: headlines.length,
                          itemBuilder: (context, index) {
                            return AnimatedSwitcher(
                              duration: Duration(milliseconds: 500),
                              child: Align(
                                key: ValueKey<int>(index),
                                child: Text(
                                  headlines[index],
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: const Color.fromARGB(
                                        255, 160, 158, 130),
                                  ),
                                ),
                              ),
                            );
                          },
                          scrollDirection: Axis.horizontal,
                          onPageChanged: (index) {
                            currentPage = index; // Update current page
                          },
                        ),
                      ),
                      SizedBox(height: 6),
                      SmoothPageIndicator(
                        controller: _pageController,
                        count: headlines.length,
                        effect: ExpandingDotsEffect(
                          activeDotColor:
                              const Color.fromARGB(255, 130, 160, 130),
                          dotColor: Colors.grey.shade300,
                          dotHeight: 10,
                          dotWidth: 8,
                          expansionFactor: 2,
                          spacing: 6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 130, 160, 130),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 30),
                    AnimatedContainer(
                      duration: Duration(milliseconds: 200),
                      width: containerWidth,
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      decoration: BoxDecoration(
                        color: _isUsernameFocused
                            ? Colors.white.withOpacity(0.25)
                            : Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(40),
                        boxShadow: [
                          if (_isUsernameFocused)
                            BoxShadow(
                              color: const Color.fromARGB(255, 130, 160, 130),
                              spreadRadius: 2,
                              blurRadius: 5,
                            ),
                        ],
                      ),
                    ),
                    SizedBox(height: 15),
                    AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      width: containerWidth,
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      decoration: BoxDecoration(
                        color: _isPasswordFocused
                            ? Colors.white.withOpacity(0.25)
                            : Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(40),
                        boxShadow: [
                          if (_isPasswordFocused)
                            BoxShadow(
                              color: const Color.fromARGB(255, 130, 160, 130),
                              spreadRadius: 5,
                              blurRadius: 5,
                            ),
                        ],
                      ),
                    ),
                    SizedBox(height: 25),

                    // **Tombol “Lanjutkan dengan Google” baru**
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(40),
                      child: InkWell(
                        onTap: () {
                          // TODO: Panggil login Google
                        },
                        splashColor: Colors.green.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(25),
                        child: Container(
                          width: containerWidth,
                          padding: EdgeInsets.symmetric(vertical: 12.0),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                'assets/google.jpeg',
                                height: 25,
                              ),
                              SizedBox(width: 8),
                              Text(
                                "Lanjutkan dengan Google",
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      const Color.fromARGB(255, 102, 102, 102),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 25),
                    Material(
                      color: const Color.fromARGB(255, 212, 212, 212),
                      borderRadius: BorderRadius.circular(40),
                      child: InkWell(
                        onTap: _login,
                        splashColor: Colors.green.withOpacity(0.0),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: containerWidth,
                          padding: EdgeInsets.symmetric(vertical: 10.0),
                          alignment: Alignment.center,
                          child: Text(
                            "Masuk",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(255, 102, 102, 102),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 15),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => RegisterPage()),
                        );
                      },
                      child: Text(
                        'Belum punya akun? Daftar',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.normal,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(
                            bottom: 10, left: 8, right: 8),
                        child: Row(
                          children: [
                            AnimatedOpacity(
                              opacity: _isAgreed ? 1.0 : 0.6,
                              duration: Duration(milliseconds: 300),
                              child: Checkbox(
                                value: _isAgreed,
                                onChanged: (bool? value) {
                                  setState(() {
                                    _isAgreed = value ?? false;
                                  });
                                },
                              ),
                            ),
                            Expanded(
                              child: Text(
                                "Saya setuju atas syarat yang telah diberikan oleh aplikasi",
                                style: TextStyle(
                                    fontSize: 13, color: Colors.white),
                                softWrap: true,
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
          ),
        ],
      ),
    );
  }
}
