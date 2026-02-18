import 'package:flutter/material.dart';

class UserAccount {
  final String name;
  final String email;

  UserAccount({required this.name, required this.email});
}

class ManageAccountPage extends StatefulWidget {
  @override
  _ManageAccountPageState createState() => _ManageAccountPageState();
}

class _ManageAccountPageState extends State<ManageAccountPage> {
  // Daftar akun yang tersedia
  final List<UserAccount> _accounts = [
    UserAccount(name: 'Akun 1', email: 'akun1@example.com'),
    UserAccount(name: 'Akun 2', email: 'akun2@example.com'),
    UserAccount(name: 'Akun 3', email: 'akun3@example.com'),
  ];

  // Akun yang sedang aktif
  UserAccount? _activeAccount;

  @override
  void initState() {
    super.initState();
    // Set akun pertama sebagai akun aktif saat pertama kali dibuka
    if (_accounts.isNotEmpty) {
      _activeAccount = _accounts[0];
    }
  }

  // Fungsi untuk mengganti akun
  void _changeAccount(UserAccount newAccount) {
    setState(() {
      _activeAccount = newAccount;
    });
  }

  // Fungsi untuk menghapus akun
  void _deleteAccount(UserAccount account) {
    setState(() {
      _accounts.remove(account); // Hapus akun dari daftar
      if (_activeAccount == account) {
        // Jika akun yang dihapus adalah akun aktif, set akun aktif menjadi null atau akun lainnya
        _activeAccount = _accounts.isNotEmpty ? _accounts[0] : null;
      }
    });
    Navigator.pop(context); // Tutup bottom sheet setelah penghapusan
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 255, 255, 255),
      appBar: AppBar(
        title: Text('Kelola Akun'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        actions: [
          IconButton(
            icon: Icon(Icons.add_circle_rounded),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) {
                  return Padding(
                    padding: const EdgeInsets.all(1.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        ListTile(
                          leading:
                              Icon(Icons.account_circle, color: Colors.grey),
                          title: Text('Ganti Akun'),
                          onTap: () {
                            Navigator.pop(context); // Tutup bottom sheet
                            _showAccountSelectionDialog(); // Tampilkan dialog pilih akun
                          },
                        ),
                        ListTile(
                          leading: Icon(Icons.person_add_alt_sharp,
                              color: Colors.grey),
                          title: Text('Tambah Akun'),
                          onTap: () {
                            // Handle tambah akun
                            print('Tambah Akun pressed');
                            Navigator.pop(context);
                          },
                        ),
                        ListTile(
                          leading: Icon(Icons.auto_delete_outlined,
                              color: Colors.grey),
                          title: Text('Hapus Akun'),
                          onTap: () {
                            // Handle hapus akun
                            Navigator.pop(context);
                            _showDeleteAccountDialog(); // Tampilkan dialog konfirmasi hapus akun
                          },
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned(
            left: 16,
            top: 16,
            child: Row(
              children: [
                Text(
                  _activeAccount != null
                      ? _activeAccount!.name
                      : 'Tidak ada akun aktif',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
                SizedBox(width: 8),
                Icon(
                  Icons.computer_sharp,
                  size: 18,
                  color: Colors.black,
                ),
              ],
            ),
          ),
          Center(
            child: Text(
              '',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // Fungsi untuk menampilkan dialog pilih akun
  void _showAccountSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Pilih Akun'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: _accounts.map((account) {
              return ListTile(
                title: Text(account.name),
                subtitle: Text(account.email),
                onTap: () {
                  _changeAccount(account); // Ganti akun
                  Navigator.pop(context); // Tutup dialog
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  // Fungsi untuk menampilkan dialog konfirmasi hapus akun
  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Konfirmasi Hapus Akun'),
          content: Text('Apakah Anda yakin ingin menghapus akun ini?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Tutup dialog tanpa menghapus
              },
              child: Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                if (_activeAccount != null) {
                  _deleteAccount(
                      _activeAccount!); // Hapus akun yang sedang aktif
                }
              },
              child: Text('Hapus'),
            ),
          ],
        );
      },
    );
  }
}
