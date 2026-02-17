import 'package:flutter/material.dart';

class CekNilaiPage extends StatefulWidget {
  const CekNilaiPage({Key? key}) : super(key: key);

  @override
  _CekNilaiPageState createState() => _CekNilaiPageState();
}

class _CekNilaiPageState extends State<CekNilaiPage> {
  String selectedYear = '2025';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cek Nilai'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header + Dropdown Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'CEK NILAI KAMU DISINI',
                  style: theme.textTheme.titleMedium,
                ),
                Row(
                  children: [
                    Text(
                      'Pilih Periode',
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border:
                            Border.all(color: Colors.grey.shade400, width: 1.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: DropdownButton<String>(
                        value: selectedYear,
                        underline: const SizedBox(),
                        items: List.generate(
                                10, (index) => (2020 + index).toString())
                            .map(
                              (year) => DropdownMenuItem<String>(
                                value: year,
                                child: Text(year),
                              ),
                            )
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => selectedYear = value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

           
          

          
          ],
        ),
      ),
    );
  }
}
