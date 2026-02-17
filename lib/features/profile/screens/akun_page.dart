// Import yang diperlukan
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:iconsax/iconsax.dart';
import 'package:permission_handler/permission_handler.dart';

void main() => runApp(MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Profile Modern',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color.fromARGB(255, 130, 160, 130),
        brightness: Brightness.light,
      ),
      home: AkunPage(),
    );
  }
}

class AkunPage extends StatefulWidget {
  @override
  _AkunPageState createState() => _AkunPageState();
}

class _AkunPageState extends State<AkunPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  void _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nameController.text = prefs.getString('name') ?? '';
      _emailController.text = prefs.getString('email') ?? '';
      _phoneController.text = prefs.getString('phone') ?? '';
      final imagePath = prefs.getString('profileImagePath');
      if (imagePath != null) _profileImage = File(imagePath);
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    // Minta izin penyimpanan (galeri) atau kamera
    final permissionStatus = source == ImageSource.camera
        ? await Permission.camera.request()
        : await Permission.photos.request(); // atau Permission.storage

    if (permissionStatus.isGranted) {
      final pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() => _profileImage = File(pickedFile.path));
        final prefs = await SharedPreferences.getInstance();
        prefs.setString('profileImagePath', pickedFile.path);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Izin akses gambar ditolak')),
      );
    }
  }

  void _saveChanges() async {
    if (_formKey.currentState?.validate() ?? false) {
      final prefs = await SharedPreferences.getInstance();
      prefs.setString('name', _nameController.text);
      prefs.setString('email', _emailController.text);
      prefs.setString('phone', _phoneController.text);
      if (_profileImage != null) {
        prefs.setString('profileImagePath', _profileImage!.path);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Perubahan Disimpan')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ProfilePage(
            name: _nameController.text,
            email: _emailController.text,
            phone: _phoneController.text,
            profileImage: _profileImage,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const double iconSize = 24;

    return Scaffold(
      appBar: AppBar(title: const Text('Akun')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: () => showModalBottomSheet(
                context: context,
                builder: (context) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: Icon(Iconsax.gallery, size: iconSize),
                      title: const Text('Pilih dari Galeri'),
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.gallery);
                      },
                    ),
                    ListTile(
                      leading: Icon(Iconsax.camera, size: iconSize),
                      title: const Text('Ambil Foto'),
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.camera);
                      },
                    ),
                  ],
                ),
              ),
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.grey[300],
                    backgroundImage: _profileImage != null
                        ? FileImage(_profileImage!)
                        : null,
                    child: _profileImage == null
                        ? Icon(Iconsax.user, size: 55, color: const Color.fromARGB(255, 130, 160, 130))
                        : null,
                  ),
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Iconsax.camera4,
                      size: 18,
                      color: const Color.fromARGB(255, 130, 160, 130),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  buildInputField(
                    controller: _nameController,
                    label: 'Nama Lengkap',
                    icon: Iconsax.user,
                    validatorText: 'Isi nama lengkap',
                  ),
                  const SizedBox(height: 16),
                  buildInputField(
                    controller: _emailController,
                    label: 'Email',
                    icon: Iconsax.sms,
                    validatorText: 'Email tidak valid',
                    email: true,
                  ),
                  const SizedBox(height: 16),
                  buildInputField(
                    controller: _phoneController,
                    label: 'Nomor Telepon',
                    icon: Iconsax.call,
                    validatorText: 'Isi nomor telepon',
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _saveChanges,
                      icon: Icon(Iconsax.save_2, size: iconSize),
                      label: const Text('Simpan Perubahan'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color.fromARGB(255, 130, 160, 130),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String validatorText,
    bool email = false,
  }) {
    const double iconSize = 20;
    return TextFormField(
      controller: controller,
      keyboardType: email ? TextInputType.emailAddress : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: iconSize),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      validator: (value) {
        if (value == null || value.isEmpty || (email && !value.contains('@'))) {
          return validatorText;
        }
        return null;
      },
    );
  }
}

class ProfilePage extends StatelessWidget {
  final String name;
  final String email;
  final String phone;
  final File? profileImage;

  const ProfilePage({
    required this.name,
    required this.email,
    required this.phone,
    this.profileImage,
  });

  @override
  Widget build(BuildContext context) {
    const double iconSize = 24;
    final borderStyle = BoxDecoration(
      border: Border.all(
          color: const Color.fromARGB(255, 130, 160, 130), width: 1.5),
      borderRadius: BorderRadius.circular(10),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Saya'),
        actions: [
          IconButton(
            icon: Icon(Iconsax.logout, size: iconSize),
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => AkunPage()),
              );
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            CircleAvatar(
              radius: 55,
              backgroundColor: Colors.grey[300],
              backgroundImage:
                  profileImage != null ? FileImage(profileImage!) : null,
              child: profileImage == null
                  ? Icon(Iconsax.user, size: 55, color: Colors.teal)
                  : null,
            ),
            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: borderStyle,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  profileRow('Nama', name),
                  profileRow('Email', email),
                  profileRow('Telepon', phone),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget profileRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Text('$title: ',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }
}
