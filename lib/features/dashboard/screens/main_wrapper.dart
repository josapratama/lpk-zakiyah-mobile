import 'package:flutter/material.dart';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/language_provider.dart';
import 'student/student_dashboard_page.dart';
import '../../../shared/widgets/search_widget.dart';
import '../../chat/screens/messenger_page.dart';
import '../../profile/screens/account_page.dart';

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _selectedIndex = 0;
  late PageController _pageController;

  final List<Widget> _pages = [
    const StudentDashboardPage(),
    SearchPage(),
    MessengerPage(),
    const AccountPage(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.ease,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        children: _pages,
      ),
      bottomNavigationBar: SalomonBottomBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: const Color.fromARGB(255, 0, 0, 0),
        unselectedItemColor: const Color.fromARGB(255, 88, 88, 88),
        items: [
          SalomonBottomBarItem(
            icon: const Icon(Iconsax.home, size: 20),
            title: Text(lang.t('home')),
            selectedColor: const Color.fromARGB(255, 130, 160, 130),
          ),
          SalomonBottomBarItem(
            icon: const Icon(Iconsax.search_normal, size: 20),
            title: Text(lang.t('search')),
            selectedColor: const Color.fromARGB(255, 130, 160, 130),
          ),
          SalomonBottomBarItem(
            icon: const Icon(Iconsax.message, size: 20),
            title: Text(lang.t('chat')),
            selectedColor: const Color.fromARGB(255, 130, 160, 130),
          ),
          SalomonBottomBarItem(
            icon: const Icon(Iconsax.user, size: 20),
            title: Text(lang.t('account')),
            selectedColor: const Color.fromARGB(255, 130, 160, 130),
          ),
        ],
      ),
    );
  }
}
