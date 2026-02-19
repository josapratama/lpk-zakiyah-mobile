import 'package:flutter/material.dart';

class SearchPage extends StatefulWidget {
  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode =
      FocusNode(); // Fokus untuk menangani kolom pencarian
  List<String> _allItems = [
    'Absensi Siswa',
    'Absensi Karyawan',
    'Berita',
    'History',
    '',
    '',
    '',
    '',
  ];
  List<String> _searchResults = [];

  // Fungsi untuk menangani pencarian
  void _search(String query) {
    setState(() {
      _searchResults = _allItems
          .where((item) => item.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  // Fungsi untuk menghapus item dari hasil pencarian
  void _deleteItem(int index) {
    setState(() {
      _searchResults.removeAt(index);
    });
  }

  @override
  void initState() {
    super.initState();
    _searchResults = _allItems; // Menampilkan semua item pada awalnya
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        // Kosongkan hasil pencarian jika kolom pencarian tidak difokuskan
        setState(() {
          _searchResults = [];
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pencarian'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // TextField untuk input pencarian dengan background putih
            TextField(
              controller: _searchController,
              focusNode: _focusNode,
              decoration: InputDecoration(
                labelText: 'Cari sesuatu...',
                hintText: 'Masukkan kata kunci...',
                prefixIcon: Icon(Icons.search,
                    color: const Color.fromARGB(255, 86, 88, 92)),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _search('');
                          });
                        },
                      ),
                filled: true, // Enable fill color
                fillColor: Colors.white, // Background putih
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                      color: const Color.fromARGB(255, 86, 88, 92), width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                      color: const Color.fromARGB(255, 86, 88, 92), width: 2),
                ),
              ),
              onChanged: _search,
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 20),

            // Menampilkan hasil pencarian hanya jika kolom pencarian difokuskan dan ada input
            Expanded(
              child: _focusNode.hasFocus && _searchController.text.isNotEmpty
                  ? ListView.builder(
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        return Card(
                          margin: EdgeInsets.symmetric(vertical: 5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListTile(
                            title: Text(
                              _searchResults[index],
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            leading: Icon(Icons.search,
                                color: const Color.fromARGB(255, 86, 88, 92)),
                            trailing: IconButton(
                              icon: Icon(Icons.delete, color: Colors.grey),
                              onPressed: () => _deleteItem(index),
                            ),
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(
                                        'Anda memilih ${_searchResults[index]}')),
                              );
                            },
                          ),
                        );
                      },
                    )
                  : Center(
                      child: Text(
                        'Mulai mengetik untuk mencari...',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
