import 'package:flutter/material.dart';

class InstructorConsultationPage extends StatefulWidget {
  @override
  _InstructorConsultationPageState createState() =>
      _InstructorConsultationPageState();
}

class _InstructorConsultationPageState
    extends State<InstructorConsultationPage> {
  String _selectedYear = 'Pilih'; // Default selected year

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Konsultasi Instruktur'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        actions: [
          IconButton(
            icon: Icon(Icons.search),
            onPressed: () {
              showSearch(
                  context: context, delegate: KonsultasiSearchDelegate());
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 255, 255, 255),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Text(
                    'PERIODE: ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () async {
                      final selectedYear = await Navigator.push<String>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => TahunSelectionPage(),
                        ),
                      );
                      if (selectedYear != null) {
                        setState(() {
                          _selectedYear = selectedYear;
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      iconColor: Colors.blue,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      _selectedYear,
                      style: TextStyle(
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: Text('Periode yang dipilih: $_selectedYear'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TahunSelectionPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final years = [
      '2018',
      '2019',
      '2020',
      '2021',
      '2022',
      '2023',
      '2024',
      '2025',
      '2026'
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Pilih Periode'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: ListView.builder(
        itemCount: years.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(years[index]),
            onTap: () {
              Navigator.pop(context, years[index]);
            },
          );
        },
      ),
    );
  }
}

class KonsultasiSearchDelegate extends SearchDelegate {
  final List<String> instrukturData = [
    'Instruktur A',
    'Instruktur B',
    'Instruktur C',
    'Instruktur D',
  ];

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = instrukturData
        .where((item) => item.toLowerCase().contains(query.toLowerCase()))
        .toList();
    return ListView(
      children: results.map((result) {
        return ListTile(
          title: Text(result),
          onTap: () {
            close(context, result);
          },
        );
      }).toList(),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = query.isEmpty
        ? instrukturData
        : instrukturData
            .where((item) => item.toLowerCase().contains(query.toLowerCase()))
            .toList();
    return ListView(
      children: suggestions.map((suggestion) {
        return ListTile(
          title: Text(suggestion),
          onTap: () {
            query = suggestion;
            showResults(context);
          },
        );
      }).toList(),
    );
  }
}

// Chat Page - Placeholder for the chat page
class ChatPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chat'),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Text('This is the chat page.'),
      ),
    );
  }
}
