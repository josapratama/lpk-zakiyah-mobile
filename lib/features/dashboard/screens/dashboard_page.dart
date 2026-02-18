// main.dart
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

// Core
import '../../../core/services/auth_service.dart';
import '../../../core/services/attendance_service.dart';
import '../../../core/providers/language_provider.dart';

// Features
import '../../berita/screens/news_feed_page.dart';
import '../../berita/screens/create_news_page.dart';
import '../../profile/screens/akun_page.dart';
import '../../settings/screens/setting_page.dart';
import '../../settings/screens/notification_sound_page.dart';
import '../../settings/screens/about_app_page.dart';
import '../../settings/screens/language_selector_page.dart';
import '../../profile/screens/kelola_akun_page.dart';
import '../../settings/screens/user_guide_page.dart';
import '../../settings/screens/akreditasi_page.dart';
import '../../auth/screens/login_page.dart';
import '../../absensi/screens/presensi_qr_code_page.dart';
import '../../chat/screens/konsultasi_instruktur_page.dart';
import '../../chat/screens/messenger_page.dart';
import '../../akademik/screens/cek_nilai_page.dart';
import '../../akademik/screens/data_akademik_page.dart';
import '../../akademik/screens/tugas_akhir_page.dart';
import '../../akademik/screens/kemajuan_belajar_page.dart';
import '../../akademik/screens/jadwal_page.dart';

// Shared
import '../../../shared/widgets/search_widget.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LKP Zakiyah',
      home: MainWrapper(), // Use MainWrapper as the home page
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainWrapper extends StatefulWidget {
  @override
  _MainWrapperState createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> {
  int _selectedIndex = 0; // Start at the first page (Beranda)
  late PageController _pageController;

  final List<Widget> _pages = [
    DashboardPage(),
    SearchPage(),
    MessengerPage(),
    AkunPage(),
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
      duration: Duration(milliseconds: 300),
      curve: Curves.ease,
    );
  }

  @override
  Widget build(BuildContext context) {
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
            title: const Text("Beranda"),
            selectedColor: const Color.fromARGB(255, 130, 160, 130),
          ),
          SalomonBottomBarItem(
            icon: const Icon(Iconsax.search_normal, size: 20),
            title: const Text("Cari"),
            selectedColor: const Color.fromARGB(255, 130, 160, 130),
          ),
          SalomonBottomBarItem(
            icon: const Icon(Iconsax.message, size: 20),
            title: const Text("Chat"),
            selectedColor: const Color.fromARGB(255, 130, 160, 130),
          ),
          SalomonBottomBarItem(
            icon: const Icon(Iconsax.user, size: 20),
            title: const Text("Akun"),
            selectedColor: const Color.fromARGB(255, 130, 160, 130),
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatefulWidget {
  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final AuthService _authService = AuthService();
  final AttendanceService _attendanceService = AttendanceService();
  DateTime _selectedDate = DateTime.now();
  PageController _beritaPageController = PageController(viewportFraction: 0.9);
  int _currentBeritaPage = 0;
  bool _hasCheckedInToday = false;
  bool _isLoadingAttendance = true;

  // Dummy data berita dengan foto
  final List<Map<String, String>> _beritaTerbaru = [
    {
      'judul': 'siklus Bulan',
      'foto':
          'assets/siklusbulan.jpeg', // Pastikan file ini ada di folder assets Anda
    },
    {
      'judul': 'Ancaman Hacker terancam',
      'foto':
          'assets/ancaman.jpeg', // Pastikan file ini ada di folder assets Anda
    },
    {
      'judul': 'Java Script',
      'foto':
          'assets/javascript.jpeg', // Pastikan file ini ada di folder assets Anda
    },
    {
      'judul': 'Kementrian Tranmigrasi',
      'foto':
          'assets/kementrans.jpeg', // Pastikan file ini ada di folder assets Anda
    },
    {
      'judul': 'Penjelasan PNS',
      'foto': 'assets/pns.jpeg', // Pastikan file ini ada di folder assets Anda
    },
  ];

  @override
  void initState() {
    super.initState();
    _checkAttendanceStatus();

    // Auto slide berita setiap 5 detik
    Timer.periodic(Duration(seconds: 5), (Timer timer) {
      if (_beritaPageController.hasClients) {
        if (_currentBeritaPage < _beritaTerbaru.length - 1) {
          _currentBeritaPage++;
        } else {
          _currentBeritaPage = 0;
        }
        _beritaPageController.animateToPage(
          _currentBeritaPage,
          duration: Duration(milliseconds: 400),
          curve: Curves.easeIn,
        );
      }
    });

    _beritaPageController.addListener(() {
      setState(() {
        _currentBeritaPage = _beritaPageController.page?.round() ?? 0;
      });
    });
  }

  Future<void> _checkAttendanceStatus() async {
    final user = _authService.currentUser;
    if (user != null) {
      final hasCheckedIn = await _attendanceService.hasCheckedInToday(user.uid);
      setState(() {
        _hasCheckedInToday = hasCheckedIn;
        _isLoadingAttendance = false;
      });
    } else {
      setState(() => _isLoadingAttendance = false);
    }
  }

  @override
  void dispose() {
    _beritaPageController.dispose();
    super.dispose();
  }

  void _onMenuItemSelected(String value) {
    switch (value) {
      case 'create_news':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CreateNewsPage()),
        );
        break;
      case 'notifications':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => NotificationSoundPage()),
        );
        break;
      case 'language':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LanguageSelectorPage()),
        );
        break;
      case 'settings':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const SettingPage()),
        );
        break;
    }
  }

  void _logout() async {
    try {
      // Sign out from Firebase and clear login state
      await _authService.signOut();

      // Navigate to login page and clear navigation stack
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (Route<dynamic> route) => false,
        );
      }
    } catch (e) {
      // Show error if logout fails
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal logout: $e')),
        );
      }
    }
  }

  void _selectDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );

    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember'
    ];
    return months[month - 1];
  }

  // Attendance Reminder Widget
  Widget _buildAttendanceReminder() {
    if (_isLoadingAttendance) {
      return SizedBox();
    }

    if (_hasCheckedInToday) {
      return SizedBox(); // Don't show if already checked in
    }

    return Container(
      margin: EdgeInsets.all(20),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.orange.shade400, Colors.deepOrange.shade400],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Iconsax.warning_2,
              color: Colors.white,
              size: 32,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reminder Absensi!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Anda belum absen hari ini. Jangan lupa scan QR Code!',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PresensiQRCodePage(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.deepOrange,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Absen',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // Statistics Section
  Widget _buildStatisticsSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Statistik Anda',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Iconsax.clipboard_tick,
                  title: 'Absensi',
                  value: '95%',
                  color: Colors.green,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Iconsax.medal_star,
                  title: 'Nilai Rata-rata',
                  value: '85',
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Iconsax.task_square,
                  title: 'Tugas Selesai',
                  value: '12/15',
                  color: Colors.purple,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Iconsax.chart,
                  title: 'Progress',
                  value: '80%',
                  color: Colors.orange,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 12,
            ),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // Quick Actions
  Widget _buildQuickActions() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Akses Cepat',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: [
              _buildQuickActionItem(
                icon: Iconsax.scan_barcode,
                label: 'Presensi',
                color: Colors.green,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PresensiQRCodePage(),
                  ),
                ),
              ),
              _buildQuickActionItem(
                icon: Iconsax.calendar,
                label: 'Jadwal',
                color: Colors.blue,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => JadwalPage()),
                ),
              ),
              _buildQuickActionItem(
                icon: Iconsax.task_square,
                label: 'Nilai',
                color: Colors.purple,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CekNilaiPage()),
                ),
              ),
              _buildQuickActionItem(
                icon: Iconsax.book,
                label: 'Akademik',
                color: Colors.orange,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => DataAkademikPage()),
                ),
              ),
              _buildQuickActionItem(
                icon: Iconsax.message,
                label: 'Konsultasi',
                color: Colors.teal,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => KonsultasiInstrukturPage(),
                  ),
                ),
              ),
              _buildQuickActionItem(
                icon: Iconsax.document_text,
                label: 'Tugas',
                color: Colors.red,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TugasAkhirPage()),
                ),
              ),
              _buildQuickActionItem(
                icon: Iconsax.chart,
                label: 'Progress',
                color: Colors.indigo,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => KemajuanBelajarPage(),
                  ),
                ),
              ),
              _buildQuickActionItem(
                icon: Iconsax.medal_star,
                label: 'Akreditasi',
                color: Colors.amber,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AkreditasiPage()),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Recent News
  Widget _buildRecentNews() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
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
                    MaterialPageRoute(builder: (context) => NewsFeedPage()),
                  );
                },
                child: Text('Lihat Semua'),
              ),
            ],
          ),
          SizedBox(height: 12),
          Container(
            height: 200,
            child: PageView.builder(
              controller: _beritaPageController,
              itemCount: _beritaTerbaru.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => NewsFeedPage()),
                    );
                  },
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            _beritaTerbaru[index]['foto']!,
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
                              _beritaTerbaru[index]['judul']!,
                              style: TextStyle(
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
          SizedBox(height: 12),
          Center(
            child: AnimatedSmoothIndicator(
              activeIndex: _currentBeritaPage,
              count: _beritaTerbaru.length,
              effect: WormEffect(
                dotColor: Colors.grey.shade300,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white70),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'LKP ZAKIYAH',
              style: TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 4),
            Text(
              'Program Profesional Computer And English Course',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),
        backgroundColor: const Color.fromARGB(255, 155, 197, 149),
        actions: [
          IconButton(
            iconSize: 20,
            icon: const Icon(
              Iconsax.notification,
              color: Color.fromARGB(255, 230, 228, 228),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => NotificationSoundPage()),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert,
              color: Color.fromARGB(255, 230, 228, 228),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onSelected: _onMenuItemSelected,
            itemBuilder: (BuildContext context) {
              final lang =
                  Provider.of<LanguageProvider>(context, listen: false);
              return [
                PopupMenuItem<String>(
                  value: 'create_news',
                  child: Row(
                    children: const [
                      Icon(Iconsax.add_square,
                          color: Color.fromARGB(255, 130, 160, 130), size: 20),
                      SizedBox(width: 12),
                      Text('Buat Berita'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'notifications',
                  child: Row(
                    children: const [
                      Icon(Iconsax.notification,
                          color: Colors.orange, size: 20),
                      SizedBox(width: 12),
                      Text('Notifikasi'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'language',
                  child: Row(
                    children: [
                      const Icon(Iconsax.language_square,
                          color: Colors.blue, size: 20),
                      const SizedBox(width: 12),
                      Text(lang.t('language')),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'settings',
                  child: Row(
                    children: [
                      const Icon(Iconsax.setting_2,
                          color: Colors.grey, size: 20),
                      const SizedBox(width: 12),
                      Text(lang.t('settings')),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.fromARGB(255, 130, 160, 130),
                Color.fromARGB(255, 130, 160, 130),
              ],
            ),
          ),
        ),
      ),
      drawer: _buildModernDrawer(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with Calendar
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.fromARGB(255, 130, 160, 130),
                    Color.fromARGB(255, 100, 140, 100),
                  ],
                ),
              ),
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  // Welcome Message
                  Row(
                    children: [
                      Icon(Iconsax.emoji_happy, color: Colors.white, size: 24),
                      SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Selamat Datang!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              _authService.currentUser?.displayName ??
                                  _authService.currentUser?.email ??
                                  'User',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 15),
                  // Date Selector
                  GestureDetector(
                    onTap: _selectDate,
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Iconsax.calendar, color: Colors.white, size: 20),
                          SizedBox(width: 10),
                          Text(
                            '${_selectedDate.day} ${_getMonthName(_selectedDate.month)} ${_selectedDate.year}',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Spacer(),
                          Icon(Icons.arrow_drop_down, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Attendance Reminder Card
            _buildAttendanceReminder(),

            // Statistics Cards
            _buildStatisticsSection(),

            // Quick Actions
            _buildQuickActions(),

            // Recent News
            _buildRecentNews(),

            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // Modern Drawer with User Profile
  Widget _buildModernDrawer() {
    final lang = Provider.of<LanguageProvider>(context);
    final user = _authService.currentUser;

    return Drawer(
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            // User Profile Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color.fromARGB(255, 130, 160, 130),
                    Color.fromARGB(255, 100, 140, 100),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Avatar
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white,
                    backgroundImage: user?.photoURL != null
                        ? NetworkImage(user!.photoURL!)
                        : null,
                    child: user?.photoURL == null
                        ? Text(
                            user?.displayName?.substring(0, 1).toUpperCase() ??
                                user?.email?.substring(0, 1).toUpperCase() ??
                                'U',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 130, 160, 130),
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 15),
                  // User Name
                  Text(
                    user?.displayName ?? user?.email ?? 'User',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  // User Email
                  if (user?.email != null)
                    Text(
                      user!.email!,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                ],
              ),
            ),

            // Menu Items
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 10),
                children: [
                  _buildDrawerItem(
                    icon: Iconsax.home,
                    title: 'Beranda',
                    onTap: () => Navigator.pop(context),
                  ),
                  _buildDrawerItem(
                    icon: Iconsax.user,
                    title: 'Profil Saya',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => AkunPage()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    icon: Iconsax.edit,
                    title: 'Kelola Akun',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => KelolaAkunPage()),
                      );
                    },
                  ),
                  const Divider(height: 1, thickness: 1),
                  _buildDrawerItem(
                    icon: Iconsax.document,
                    title: 'Berita',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const NewsFeedPage()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    icon: Iconsax.add_square,
                    title: 'Buat Berita',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const CreateNewsPage()),
                      );
                    },
                  ),
                  const Divider(height: 1, thickness: 1),
                  _buildDrawerItem(
                    icon: Iconsax.calendar,
                    title: 'Jadwal',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => JadwalPage()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    icon: Iconsax.task_square,
                    title: 'Cek Nilai',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const CekNilaiPage()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    icon: Iconsax.book,
                    title: 'Data Akademik',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const DataAkademikPage()),
                      );
                    },
                  ),
                  const Divider(height: 1, thickness: 1),
                  _buildDrawerItem(
                    icon: Iconsax.book_1,
                    title: 'Panduan Pengguna',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => UserGuidePage()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    icon: Iconsax.info_circle,
                    title: 'Tentang Aplikasi',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => AboutAppPage()),
                      );
                    },
                  ),
                  _buildDrawerItem(
                    icon: Iconsax.medal_star,
                    title: 'Akreditasi',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const AkreditasiPage()),
                      );
                    },
                  ),
                  const Divider(height: 1, thickness: 1),
                  _buildDrawerItem(
                    icon: Iconsax.crown,
                    title: 'Admin Panel',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/admin-settings');
                    },
                  ),
                  _buildDrawerItem(
                    icon: Iconsax.setting_2,
                    title: lang.t('settings'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const SettingPage()),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Logout Button
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey[300]!, width: 1),
                ),
              ),
              child: ListTile(
                leading: const Icon(
                  Iconsax.logout,
                  color: Colors.red,
                  size: 24,
                ),
                title: Text(
                  lang.t('logout'),
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showLogoutDialog();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: const Color.fromARGB(255, 130, 160, 130),
        size: 24,
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
    );
  }

  void _showLogoutDialog() {
    final lang = Provider.of<LanguageProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            const Icon(Iconsax.logout, color: Colors.red),
            const SizedBox(width: 12),
            Text(lang.t('logout')),
          ],
        ),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              lang.t('cancel'),
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(lang.t('logout')),
          ),
        ],
      ),
    );
  }
}
