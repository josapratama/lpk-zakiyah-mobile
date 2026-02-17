import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:iconsax/iconsax.dart';
import 'berita_detail_page.dart';
import '../../../shared/widgets/komentar_widget.dart';

class BeritaPage extends StatefulWidget {
  @override
  _BeritaPageState createState() => _BeritaPageState();
}

class _BeritaPageState extends State<BeritaPage> {
  final Map<String, String> _beritaList = {
    'Apa itu Siklus Bulan?':
        'Siklus Bulan adalah urutan tahunan perputaran Bulan...',
    'Himbauan untuk Indonesia Waspada akan Serangan Cyber Berbasis AI':
        'Teknologi berbasis AI...',
    'Apa itu Java Script ?': 'Sintaks JavaScript adalah serangkaian aturan...',
    '3 Program Transformasi Unggulan Siap Dirilis Kementrans, Apa saja ?':
        'Kementerian Transmigrasi...',
    'Penjelasan Lengkap PNS Golongan 3a: dari Gaji sampai Tunjangan':
        'Tertarik berkarir sebagai PNS...',
  };

  final Map<String, String> _imageUrls = {
    'Apa itu Siklus Bulan?': 'assets/siklusbulan.jpeg',
    'Himbauan untuk Indonesia Waspada akan Serangan Cyber Berbasis AI':
        'assets/ancaman.jpeg',
    'Apa itu Java Script ?': 'assets/javascript.jpeg',
    '3 Program Transformasi Unggulan Siap Dirilis Kementrans, Apa saja ?':
        'assets/kementrans.jpeg',
    'Penjelasan Lengkap PNS Golongan 3a: dari Gaji sampai Tunjangan':
        'assets/pns.jpeg',
  };

  final Map<String, DateTime> _beritaDates = {
    'Apa itu Siklus Bulan?': DateTime(2025, 5, 26),
    'Himbauan untuk Indonesia Waspada akan Serangan Cyber Berbasis AI':
        DateTime(2025, 5, 25),
    'Apa itu Java Script ?': DateTime(2025, 5, 24),
    '3 Program Transformasi Unggulan Siap Dirilis Kementrans, Apa saja ?':
        DateTime(2025, 5, 23),
    'Penjelasan Lengkap PNS Golongan 3a: dari Gaji sampai Tunjangan':
        DateTime(2025, 5, 22),
  };

  final Map<String, int> _likeCount = {};
  final Map<String, int> _commentCount = {};
  final Map<String, List<String>> _beritaKomentar = {};

  final Map<String, Map<String, String>> _userProfiles = {
    'Apa itu Siklus Bulan?': {
      'name': 'Zahra Putri',
      'avatar': 'assets/avatar.jpeg',
    },
    'Himbauan untuk Indonesia Waspada akan Serangan Cyber Berbasis AI': {
      'name': 'Rizky Fadillah',
      'avatar': 'assets/avatar.jpeg',
    },
    'Apa itu Java Script ?': {
      'name': 'Andi Saputra',
      'avatar': 'assets/avatar.jpeg',
    },
    '3 Program Transformasi Unggulan Siap Dirilis Kementrans, Apa saja ?': {
      'name': 'Siti Nurhaliza',
      'avatar': 'assets/avatar.jpeg',
    },
    'Penjelasan Lengkap PNS Golongan 3a: dari Gaji sampai Tunjangan': {
      'name': 'Budi Santoso',
      'avatar': 'assets/avatar.jpeg',
    },
  };

  @override
  void initState() {
    super.initState();
    for (var title in _beritaList.keys) {
      _likeCount[title] = 0;
      _commentCount[title] = 0;
      _beritaKomentar[title] = [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text('Berita'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        elevation: 0,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Berita Terbaru',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                IconButton(
                  icon: Icon(
                      Iconsax.arrow_swap_horizontal), // 🔁 Ganti ikon swipe
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Geser ke bawah untuk lihat lebih banyak berita'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _beritaList.length,
              itemBuilder: (context, index) {
                String title = _beritaList.keys.elementAt(index);
                String content = _beritaList[title]!;
                String imageUrl = _imageUrls[title] ?? '';
                DateTime tanggal = _beritaDates[title] ?? DateTime.now();
                String userName = _userProfiles[title]?['name'] ?? 'Anonim';
                String userAvatar = _userProfiles[title]?['avatar'] ??
                    'assets/default_avatar.png';

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BeritaDetailPage(
                          beritaTitle: title,
                          beritaContent: content,
                          beritaUrl: 'https://example.com/berita/$index',
                        ),
                      ),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(16)),
                          child: Image.asset(
                            imageUrl,
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                height: 180,
                                color: Colors.grey[300],
                                child: Icon(Iconsax.image,
                                    size: 80, color: Colors.grey), // 🔁
                              );
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundImage: AssetImage(userAvatar),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    userName,
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey[700]),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8),
                              Text(
                                title,
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[900]),
                              ),
                              SizedBox(height: 8),
                              Text(
                                content,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 14, color: Colors.grey[600]),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Tanggal: ${DateFormat('dd MMMM yyyy').format(tanggal)}',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[500]),
                              ),
                              SizedBox(height: 8),
                              Row(
                                children: [
                                  IconButton(
                                    icon: Icon(Iconsax.like),
                                    onPressed: () {
                                      setState(() {
                                        _likeCount[title] =
                                            (_likeCount[title] ?? 0) + 1;
                                      });
                                    },
                                  ),
                                  Text('${_likeCount[title]}'),
                                  SizedBox(width: 16),
                                  IconButton(
                                    icon: Icon(Iconsax.message_text), // 🔁
                                    onPressed: () async {
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => KomentarPage(
                                            beritaTitle: title,
                                            komentarList:
                                                _beritaKomentar[title]!,
                                          ),
                                        ),
                                      );

                                      if (result != null &&
                                          result is List<String>) {
                                        setState(() {
                                          _beritaKomentar[title] = result;
                                          _commentCount[title] = result.length;
                                        });
                                      }
                                    },
                                  ),
                                  Text('${_commentCount[title]}'),
                                ],
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
