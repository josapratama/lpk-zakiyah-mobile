import 'package:flutter/material.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/models/news_model.dart';
import '../../../../core/services/services_exports.dart';

class CreateNewsPage extends StatefulWidget {
  final NewsModel? news; // For editing

  const CreateNewsPage({super.key, this.news});

  @override
  State<CreateNewsPage> createState() => _CreateNewsPageState();
}

class _CreateNewsPageState extends State<CreateNewsPage> {
  final _formKey = GlobalKey<FormState>();
  final NewsService _newsService = NewsService();
  final AuthService _authService = AuthService();

  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late TextEditingController _imageUrlController;
  late bool _isPinned;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.news?.title ?? '');
    _contentController =
        TextEditingController(text: widget.news?.content ?? '');
    _imageUrlController =
        TextEditingController(text: widget.news?.imageUrl ?? '');
    _isPinned = widget.news?.isPinned ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.news != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Berita' : 'Buat Berita Baru'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Judul Berita',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Judul tidak boleh kosong';
                }
                return null;
              },
            ),
            SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _contentController,
              decoration: const InputDecoration(
                labelText: 'Konten Berita',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              maxLines: 10,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Konten tidak boleh kosong';
                }
                return null;
              },
            ),
            SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _imageUrlController,
              decoration: const InputDecoration(
                labelText: 'URL Gambar (opsional)',
                border: OutlineInputBorder(),
                hintText: 'https://example.com/image.jpg',
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            SwitchListTile(
              title: const Text('Pin sebagai berita penting'),
              subtitle: const Text('Berita akan muncul di atas dashboard'),
              value: _isPinned,
              onChanged: (value) {
                setState(() {
                  _isPinned = value;
                });
              },
            ),
            SizedBox(height: AppSpacing.xxl),
            ElevatedButton(
              onPressed: _isLoading ? null : _saveNews,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : Text(isEdit ? 'Update Berita' : 'Buat Berita'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveNews() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final user = _authService.currentUser;
      if (user == null) throw Exception('User not logged in');

      final userData = await _authService.getUserData(user.uid);
      if (userData == null) throw Exception('User data not found');

      if (widget.news != null) {
        // Update existing news
        await _newsService.updateNews(
          newsId: widget.news!.id,
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          imageUrl: _imageUrlController.text.trim().isEmpty
              ? null
              : _imageUrlController.text.trim(),
          isPinned: _isPinned,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Berita berhasil diupdate')),
          );
          Navigator.pop(context);
        }
      } else {
        // Create new news
        await _newsService.createNews(
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          imageUrl: _imageUrlController.text.trim().isEmpty
              ? null
              : _imageUrlController.text.trim(),
          authorId: user.uid,
          authorName: userData.displayName,
          isPinned: _isPinned,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Berita berhasil dibuat')),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
