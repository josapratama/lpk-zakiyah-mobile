import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../../core/services/services_exports.dart';
import '../../../core/models/user_model.dart';
import '../../../core/providers/language_provider.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  final UserService _userService = UserService();
  final currentUser = FirebaseAuth.instance.currentUser;
  final ImagePicker _picker = ImagePicker();

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isCheckingUsername = false;
  UserModel? _userData;
  File? _selectedImage;
  String? _imageUrl;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    if (currentUser == null) return;

    try {
      final userData = await _userService.getUserById(currentUser!.uid);
      if (userData != null) {
        setState(() {
          _userData = userData;
          _nameController.text = userData.displayName;
          _usernameController.text = userData.username ?? '';
          _emailController.text = userData.email;
          _phoneController.text = userData.phoneNumber ?? '';
          _addressController.text = userData.address ?? '';
          _imageUrl = userData.photoURL;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        final lang = Provider.of<LanguageProvider>(context, listen: false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${lang.t('error')}: $e')),
        );
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memilih gambar: $e')),
        );
      }
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengambil foto: $e')),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    final lang = Provider.of<LanguageProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              lang.t('choose_photo_source'),
              style: const TextStyle(
                fontSize: AppTypography.headlineSmall,
                fontWeight: AppTypography.bold,
              ),
            ),
            SizedBox(height: AppSpacing.xl),
            ListTile(
              leading: const Icon(Iconsax.camera, color: AppColors.primary),
              title: Text(lang.t('camera')),
              onTap: () {
                Navigator.pop(context);
                _takePhoto();
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.gallery, color: AppColors.primary),
              title: Text(lang.t('gallery')),
              onTap: () {
                Navigator.pop(context);
                _pickImage();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (currentUser == null) return;

    setState(() => _isSaving = true);

    try {
      // Upload photo if selected
      String? photoURL = _imageUrl;
      if (_selectedImage != null) {
        photoURL = await _userService.uploadProfilePhoto(
          currentUser!.uid,
          _selectedImage!.path,
        );
      }

      // Update username if changed
      final newUsername = _usernameController.text.trim();
      if (newUsername.isNotEmpty && newUsername != _userData?.username) {
        await _userService.updateUsername(currentUser!.uid, newUsername);
      }

      // Update profile
      await _userService.updateUserProfile(
        currentUser!.uid,
        displayName: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
        address: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
        photoURL: photoURL,
      );

      // Update Firebase Auth display name and photo
      await currentUser!.updateDisplayName(_nameController.text.trim());
      if (photoURL != null) {
        await currentUser!.updatePhotoURL(photoURL);
      }

      if (mounted) {
        final lang = Provider.of<LanguageProvider>(context, listen: false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(lang.t('profile_updated')),
            backgroundColor: AppColors.primary,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        final lang = Provider.of<LanguageProvider>(context, listen: false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${lang.t('failed_to_update_profile')}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(lang.t('edit_profile')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // Profile Picture
                    Center(
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 60,
                            backgroundColor: AppColors.primary,
                            backgroundImage: _selectedImage != null
                                ? FileImage(_selectedImage!)
                                : (_imageUrl != null
                                    ? NetworkImage(_imageUrl!)
                                    : null) as ImageProvider?,
                            child: _selectedImage == null && _imageUrl == null
                                ? Text(
                                    _nameController.text.isNotEmpty
                                        ? _nameController.text[0].toUpperCase()
                                        : 'U',
                                    style: const TextStyle(
                                      fontSize: 48,
                                      fontWeight: AppTypography.bold,
                                      color: AppColors.cardBackground,
                                    ),
                                  )
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _showImageSourceDialog,
                              child: Container(
                                padding: const EdgeInsets.all(AppSpacing.sm),
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Iconsax.camera,
                                  size: AppSpacing.iconSm,
                                  color: AppColors.cardBackground,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      lang.t('tap_to_change_photo'),
                      style: TextStyle(
                        fontSize: AppTypography.labelMedium,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: AppSpacing.xxxl),

                    // Name Field
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: lang.t('full_name'),
                        prefixIcon: const Icon(Iconsax.user),
                        border: OutlineInputBorder(
                          borderRadius: AppSpacing.roundedMd,
                        ),
                        filled: true,
                        fillColor: AppColors.background,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return lang.t('validation_name_required');
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: AppSpacing.lg),

                    // Username Field
                    TextFormField(
                      controller: _usernameController,
                      decoration: InputDecoration(
                        labelText: lang.t('username_optional'),
                        prefixIcon: const Icon(Iconsax.user_tag),
                        suffixIcon: _isCheckingUsername
                            ? const Padding(
                                padding: EdgeInsets.all(AppSpacing.md),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: AppSpacing.roundedMd,
                        ),
                        filled: true,
                        fillColor: AppColors.background,
                        helperText: _userData != null
                            ? '${lang.t('username_changes_left')}: ${2 - _userData!.usernameChangeCount}x'
                            : null,
                      ),
                      validator: (value) {
                        // Synchronous validation
                        if (value == null || value.trim().isEmpty) {
                          return null;
                        }

                        final username = value.trim();

                        if (username.length < 3) {
                          return lang.t('validation_username_min');
                        }

                        if (username.length > 20) {
                          return lang.t('validation_username_max');
                        }

                        if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(username)) {
                          return lang.t('validation_username_format');
                        }

                        if (username != _userData?.username &&
                            _userData != null &&
                            !_userData!.canChangeUsername) {
                          return lang.t('validation_username_limit');
                        }

                        return null;
                      },
                    ),
                    SizedBox(height: AppSpacing.lg),

                    // Email Field (Read-only)
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: lang.t('email'),
                        prefixIcon: const Icon(Iconsax.sms),
                        border: OutlineInputBorder(
                          borderRadius: AppSpacing.roundedMd,
                        ),
                        filled: true,
                        fillColor: Colors.grey[200],
                      ),
                      enabled: false,
                    ),
                    SizedBox(height: AppSpacing.lg),

                    // Phone Field
                    TextFormField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: lang.t('phone_number'),
                        prefixIcon: const Icon(Iconsax.call),
                        border: OutlineInputBorder(
                          borderRadius: AppSpacing.roundedMd,
                        ),
                        filled: true,
                        fillColor: AppColors.background,
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    SizedBox(height: AppSpacing.lg),

                    // Address Field
                    TextFormField(
                      controller: _addressController,
                      decoration: InputDecoration(
                        labelText: lang.t('address'),
                        prefixIcon: const Icon(Iconsax.location),
                        border: OutlineInputBorder(
                          borderRadius: AppSpacing.roundedMd,
                        ),
                        filled: true,
                        fillColor: AppColors.background,
                      ),
                      maxLines: 3,
                    ),
                    SizedBox(height: AppSpacing.xxl),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppSpacing.roundedMd,
                          ),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.cardBackground,
                                ),
                              )
                            : Text(
                                lang.t('save_changes'),
                                style: const TextStyle(
                                  fontSize: AppTypography.titleLarge,
                                  fontWeight: AppTypography.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
