import 'package:flutter/material.dart';

class SearchPage extends StatefulWidget {
  @override
  _SearchPageState createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  TextEditingController _searchController = TextEditingController();

  // Search logic
  void _search() {
    print("Searching for: ${_searchController.text}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Cari'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Ketikkan yang ingin dicari...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _search,
              child: Text('Cari'),
              style: ElevatedButton.styleFrom(
                iconColor: Color.fromARGB(255, 130, 160, 130),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
