import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class DataAkademikPage extends StatelessWidget {
  const DataAkademikPage.AcademicDataPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Akademik'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search field with Iconsax icon and consistent padding
            TextField(
              decoration: InputDecoration(
                labelText: 'Cari...',
                prefixIcon: const Icon(Iconsax.search_normal, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              onChanged: (text) {
                // TODO: Implement search logic if needed
              },
            ),

            const SizedBox(height: 12),

            Text(
              'Contoh: [Nama Sekolah] [Asal Sekolah] [Nama Siswa] [Nama Instruktur]',
              style: theme.textTheme.bodyMedium,
            ),

            const Spacer(),

            // Footer text aligned bottom center
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Sumber Data : Lkp Zakiyah Muara Enim',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontStyle: FontStyle.italic,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
