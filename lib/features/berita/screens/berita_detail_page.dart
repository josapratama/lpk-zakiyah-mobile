import 'package:flutter/material.dart';
import '../../../shared/widgets/komentar_widget.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Berita App',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: HomePage(), // Halaman awal
    );
  }
}

class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Beranda'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BeritaDetailPage(
                  beritaTitle: "Mengenal Siklus-Siklus Bulan",
                  beritaContent:
                      "Siklus bulan merupakan fenomena astronomi yang terjadi karena perubahan posisi relatif antara Bumi, Bulan, dan Matahari. "
                      "Artikel ini akan menjelaskan berbagai fase dalam siklus bulan yang dapat diamati dari Bumi.",
                  beritaUrl:
                      "https://oif.umsu.ac.id/2022/04/mengenal-siklus-siklus-bulan/",
                  beritaImageUrl:
                      "https://oif.umsu.ac.id/wp-content/uploads/2022/04/phase-moon.jpg",
                ),
              ),
            );
          },
          child: Text("Baca Berita: Siklus Bulan"),
        ),
      ),
    );
  }
}

class BeritaDetailPage extends StatefulWidget {
  final String beritaTitle;
  final String beritaContent;
  final String beritaUrl;
  final String? beritaImageUrl;

  BeritaDetailPage({
    required this.beritaTitle,
    required this.beritaContent,
    required this.beritaUrl,
    this.beritaImageUrl,
  });

  @override
  _BeritaDetailPageState createState() => _BeritaDetailPageState();
}

class _BeritaDetailPageState extends State<BeritaDetailPage> {
  List<String> komentarList = [];

  void _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

  void _bukaKomentarPage() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => KomentarPage(
          beritaTitle: widget.beritaTitle,
          komentarList: komentarList,
        ),
      ),
    );

    if (result != null && result is List<String>) {
      setState(() {
        komentarList = result;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Komentar diperbarui')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text('Detail Berita'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                'assets/siklusbulan.jpeg',
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(height: 16),
            if (widget.beritaImageUrl != null &&
                widget.beritaImageUrl!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  widget.beritaImageUrl!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 200,
                      color: Colors.grey[300],
                      child: Icon(Icons.broken_image,
                          size: 80, color: Colors.grey),
                    );
                  },
                ),
              ),
            SizedBox(height: 20),
            Text(
              widget.beritaTitle,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: const Color.fromARGB(255, 86, 88, 92),
              ),
            ),
            SizedBox(height: 20),
            Text(
              widget.beritaContent,
              style: TextStyle(
                fontSize: 15,
                color: const Color.fromARGB(255, 86, 88, 92),
              ),
            ),
            SizedBox(height: 20),
            GestureDetector(
              onTap: () => _launchURL(widget.beritaUrl),
              child: Row(
                children: [
                  Icon(Icons.link, color: Colors.blue),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.beritaUrl,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 80),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.symmetric(horizontal: 20),
        height: 60,
        color: Colors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              onPressed: () {
                // Tambah logika Like jika perlu
              },
              icon: Icon(Icons.thumb_up_alt_outlined, color: Colors.green),
              label: Text('Like', style: TextStyle(color: Colors.green)),
            ),
            TextButton.icon(
              onPressed: _bukaKomentarPage,
              icon: Icon(Icons.comment_outlined, color: Colors.green),
              label: Text('Komentar', style: TextStyle(color: Colors.green)),
            ),
          ],
        ),
      ),
    );
  }
}
