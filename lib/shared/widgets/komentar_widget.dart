import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class KomentarPage extends StatefulWidget {
  final String beritaTitle;
  final List<String> komentarList;

  const KomentarPage({
    Key? key,
    required this.beritaTitle,
    required this.komentarList,
  }) : super(key: key);

  @override
  _KomentarPageState createState() => _KomentarPageState();
}

class _KomentarPageState extends State<KomentarPage> {
  final TextEditingController _komentarController = TextEditingController();
  late List<String> komentar;

  @override
  void initState() {
    super.initState();
    komentar = List<String>.from(widget.komentarList);
  }

  void _tambahKomentar() {
    if (_komentarController.text.trim().isEmpty) return;

    setState(() {
      komentar.add(_komentarController.text.trim());
      _komentarController.clear();
    });
  }

  @override
  void dispose() {
    Navigator.pop(context, komentar);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        leading: IconButton(
          icon: Icon(Iconsax.arrow_left, color: const Color.fromARGB(255, 0, 0, 0), size: 24),
          onPressed: () {
            Navigator.pop(
                context, komentar); // kembali ke halaman sebelumnya dengan data
          },
        ),
        title: Text("Komentar - ${widget.beritaTitle}"),
      ),
      body: Column(
        children: [
          Expanded(
            child: AnimatedSwitcher(
              duration: Duration(milliseconds: 500),
              switchInCurve: Curves.easeIn,
              switchOutCurve: Curves.easeOut,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: Offset(0.0, 0.2),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: komentar.isEmpty
                  ? Center(
                      key: ValueKey('empty'),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Iconsax.message_question,
                              size: 100, color: Colors.grey.withOpacity(0.2)),
                          SizedBox(height: 16),
                          Text(
                            'Belum ada komentar.',
                            style: TextStyle(
                                fontSize: 16, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      key: ValueKey('list'),
                      itemCount: komentar.length,
                      padding: EdgeInsets.only(top: 12, bottom: 12),
                      itemBuilder: (context, index) {
                        return Container(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.shade300,
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                backgroundColor:
                                    const Color.fromARGB(255, 130, 160, 130),
                                radius: 22,
                                child: Icon(Iconsax.user,
                                    color: Colors.white, size: 22),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  komentar[index],
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
          Divider(height: 1),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            color: Colors.grey[100],
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _komentarController,
                    decoration: InputDecoration(
                      hintText: 'Tulis komentar...',
                      prefixIcon: Icon(Iconsax.edit_2, size: 20),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _tambahKomentar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 130, 160, 130),
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  icon: Icon(Iconsax.send_2, size: 18),
                  label: Text('Kirim'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
