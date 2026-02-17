// main.dart
import 'package:flutter/material.dart';
import 'dart:async'; // Import to use Timer for periodic updates
import 'package:salomon_bottom_bar/salomon_bottom_bar.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:iconsax/iconsax.dart';

// Features
import '../../berita/screens/berita_page.dart';
import '../../profile/screens/akun_page.dart';
import '../../settings/screens/setting_page.dart';
import '../../settings/screens/notification_sound_page.dart';
import '../../settings/screens/about_app_page.dart';
import '../../profile/screens/kelola_akun_page.dart';
import '../../settings/screens/user_guide_page.dart';
import '../../settings/screens/akreditasi_page.dart';
import '../../auth/screens/login_page.dart';
import '../../absensi/screens/presensi_qr_code_page.dart';
import '../../absensi/screens/absensi_siswa_page.dart';
import '../../absensi/screens/absensi_karyawan_page.dart';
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
  DateTime _selectedDate = DateTime.now();
  PageController _beritaPageController =
      PageController(viewportFraction: 0.9); // Kontroler untuk PageView berita
  int _currentBeritaPage = 0; // Untuk mengatur halaman berita yang aktif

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
    // Auto slide berita setiap 3 detik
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

  @override
  void dispose() {
    _beritaPageController.dispose();
    super.dispose();
  }

  void _onMenuItemSelected(String value) {
    switch (value) {
      case 'Setting':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => SettingPage()),
        );
        break;
      case 'User Guide':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => UserGuidePage()),
        );
        break;
      case 'Kelola Akun':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => KelolaAkunPage()),
        );
        break;
      case 'Tentang Aplikasi':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => AboutAppPage()),
        );
        break;
      case 'Logout':
        _logout();
        break;
    }
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
      (Route<dynamic> route) => false,
    );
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
            iconSize: 20, // ukuran ikon kecil
            icon: Icon(
              Iconsax.notification,
              color: const Color.fromARGB(255, 230, 228, 228),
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
            icon: Icon(
              Icons.more_vert,
              color: const Color.fromARGB(255, 230, 228, 228),
            ),
            onSelected: _onMenuItemSelected,
            itemBuilder: (BuildContext context) {
              return [
                PopupMenuItem<String>(
                  value: 'Setting',
                  child: Row(
                    children: [
                      Icon(Iconsax.setting_2, color: Colors.black, size: 19),
                      const SizedBox(width: 15),
                      const Text('Setting'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'User Guide',
                  child: Row(
                    children: [
                      Icon(Iconsax.book_1, color: Colors.black, size: 19),
                      const SizedBox(width: 5),
                      const Text('User Guide'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'Tentang Aplikasi',
                  child: Row(
                    children: [
                      Icon(Iconsax.info_circle, color: Colors.black, size: 19),
                      const SizedBox(width: 5),
                      const Text('Tentang Aplikasi'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'Kelola Akun',
                  child: Row(
                    children: [
                      Icon(Iconsax.activity, color: Colors.black, size: 19),
                      const SizedBox(width: 5),
                      const Text('Kelola Akun'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'Logout',
                  child: Row(
                    children: [
                      Icon(Iconsax.logout, color: Colors.black, size: 19),
                      const SizedBox(width: 5),
                      const Text('Logout'),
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
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 130, 160, 130),
              ),
              margin: EdgeInsets.zero,
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min, // Mencegah overflow
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 60, // Pastikan tinggi tidak terlalu besar
                    child: Image.asset(
                      'assets/r.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'LKP ZAKIYAH',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Alamat :Jl Inspektur Selamet',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: Color.fromARGB(255, 130, 160, 130),
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: _selectDate,
                    child: Row(
                      children: [
                        Icon(Iconsax.calendar_edit, color: Colors.white70),
                        SizedBox(width: 10),
                        Text(
                          'Kalender',
                          style: TextStyle(color: Colors.white70),
                        ),
                        SizedBox(width: 10),
                        Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color:
                                    const Color.fromARGB(136, 255, 255, 255)),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            '${_selectedDate.toLocal()}'.split(' ')[0],
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: const Color.fromARGB(255, 130, 160, 130),
              height: MediaQuery.of(context).size.height * 0.1,
            ),
            Container(
              color: Colors.white,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics:
                          NeverScrollableScrollPhysics(), // Agar tidak bisa di-scroll terpisah
                      crossAxisSpacing: 20,
                      mainAxisSpacing: 20,
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        _buildGridItem(
                            Icons.qr_code, 'Presensi QR', PresensiQRCodePage()),
                        _buildGridItem(Icons.people_alt_outlined, 'Konsultasi',
                            KonsultasiInstrukturPage()),
                        _buildGridItem(Icons.schedule_send_outlined, 'Jadwal',
                            JadwalPage()),
                        _buildGridItem(Icons.my_library_books_outlined,
                            'Cek Nilai', CekNilaiPage()),
                        _buildGridItem(Icons.local_library_outlined,
                            'Data Akademik', DataAkademikPage()),
                        _buildGridItem(Icons.assignment_turned_in_outlined,
                            'Tugas Akhir', TugasAkhirPage()),
                        _buildGridItem(Icons.airline_seat_legroom_reduced_sharp,
                            'Akreditasi', AkreditasiPage()),
                        _buildGridItem(Icons.show_chart_rounded,
                            'Kemajuan Belajar', KemajuanBelajarPage()),
                        _buildGridItem(Icons.group_add, 'Absensi Siswa',
                            AbsensiSiswaPage()),
                        _buildGridItem(Icons.group_rounded, 'Absensi Karyawan',
                            AbsensiKaryawanPage()),

                        // Item Berita akan diganti dengan tampilan langsung
                      ],
                    ),
                    SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Berita Terbaru',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 10),
                          Container(
                            height: 200, // Sesuaikan tinggi yang diinginkan
                            child: PageView.builder(
                              controller: _beritaPageController,
                              itemCount: _beritaTerbaru.length,
                              itemBuilder: (context, index) {
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              BeritaPage()), // Navigasi ke halaman Berita lengkap
                                    );
                                  },
                                  child: Container(
                                    margin: EdgeInsets.symmetric(horizontal: 5),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.withOpacity(0.3),
                                          spreadRadius: 2,
                                          blurRadius: 5,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          Image.asset(
                                            _beritaTerbaru[index]['foto']!,
                                            fit: BoxFit.cover,
                                          ),
                                          Align(
                                            alignment: Alignment.bottomLeft,
                                            child: Container(
                                              padding: EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  begin: Alignment.bottomCenter,
                                                  end: Alignment.topCenter,
                                                  colors: [
                                                    Colors.black
                                                        .withOpacity(0.7),
                                                    Colors.transparent,
                                                  ],
                                                ),
                                              ),
                                              child: Text(
                                                _beritaTerbaru[index]['judul']!,
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                ),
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
                          SizedBox(height: 10),
                          Center(
                            child: AnimatedSmoothIndicator(
                              activeIndex: _currentBeritaPage,
                              count: _beritaTerbaru.length,
                              effect: WormEffect(
                                dotColor: Colors.grey,
                                activeDotColor:
                                    const Color.fromARGB(255, 130, 160, 130),
                                dotHeight: 8.0,
                                dotWidth: 8.0,
                                spacing: 5.0,
                              ),
                            ),
                          ),
                          SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        BeritaPage()), // Navigasi ke halaman Berita lengkap
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color.fromARGB(255, 130, 160, 130),
                              foregroundColor: Colors.white70,
                            ),
                            child: Text('Lihat Semua Berita'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridItem(IconData icon, String label, Widget page) {
    return GestureDetector(
      onTap: () async {
        await Future.delayed(Duration(milliseconds: 300));
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => page),
        );
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: _getIconBorderColor(icon),
                width: 2,
              ),
            ),
            child: Icon(
              icon,
              size: 20,
              color: _getIconColor(icon),
            ),
          ),
          SizedBox(height: 10),
          Text(label, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Color _getIconColor(IconData icon) {
    switch (icon) {
      case Icons.qr_code:
        return const Color.fromARGB(255, 32, 95, 6);
      case Icons.person:
        return Colors.blueGrey;
      case Icons.grade:
        return const Color.fromARGB(255, 62, 255, 45);
      case Icons.book:
        return const Color.fromARGB(255, 255, 208, 0);
      case Icons.my_library_books_outlined:
        return Colors.deepOrange;
      case Icons.assignment:
        return Colors.deepOrangeAccent;
      case Icons.school:
        return Colors.lightGreen;
      case Icons.show_chart:
        return const Color.fromARGB(255, 141, 134, 123);
      case Icons.visibility_off_sharp:
        return Colors.orange;
      case Icons.work:
        return Colors.orange;
      case Icons.airline_seat_legroom_reduced_sharp:
        return const Color.fromARGB(255, 238, 255, 0);
      case Icons.schedule_send_outlined:
        return Colors.yellowAccent;
      default:
        return Colors.teal;
    }
  }

  Color _getIconBorderColor(IconData icon) {
    switch (icon) {
      case Icons.qr_code:
        return Colors.blueGrey;
      case Icons.person:
        return Colors.deepOrange;
      case Icons.grade:
        return const Color.fromARGB(255, 62, 255, 45);
      case Icons.book:
        return const Color.fromARGB(255, 255, 208, 0);
      case Icons.my_library_books_outlined:
        return Colors.deepOrange;
      case Icons.assignment:
        return Colors.deepOrangeAccent;
      case Icons.school:
        return Colors.lightGreen;
      case Icons.show_chart:
        return const Color.fromARGB(255, 97, 92, 84);
      case Icons.work:
        return Colors.orange;
      case Icons.visibility_off_sharp:
        return Colors.orange;
      case Icons.airline_seat_legroom_reduced_sharp:
        return const Color.fromARGB(255, 238, 255, 0);
      case Icons.schedule_send_outlined:
        return Colors.yellowAccent;
      default:
        return Colors.teal;
    }
  }
}
