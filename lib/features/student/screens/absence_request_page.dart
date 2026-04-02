import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../../../core/services/services_exports.dart';
import '../../../core/services/attendance/absence_request_service.dart';
import '../../../core/models/class_model.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class AbsenceRequestPage extends StatefulWidget {
  const AbsenceRequestPage({super.key});

  @override
  State<AbsenceRequestPage> createState() => _AbsenceRequestPageState();
}

class _AbsenceRequestPageState extends State<AbsenceRequestPage> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  final _classService = ClassService();
  final _absenceService = AbsenceRequestService();
  final _descriptionController = TextEditingController();

  bool _isLoading = true;
  bool _isSubmitting = false;
  List<ClassModel> _enrolledClasses = [];
  String? _selectedClassId;
  DateTime _selectedDate = DateTime.now();
  String _selectedReason = 'sick';
  File? _proofImage;

  @override
  void initState() {
    super.initState();
    _loadEnrolledClasses();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadEnrolledClasses() async {
    try {
      final user = _authService.currentUser;
      if (user == null) return;

      final classes = await _classService.getStudentClasses(user.uid);
      setState(() {
        _enrolledClasses = classes;
        _isLoading = false;
        if (classes.isNotEmpty) {
          _selectedClassId = classes.first.id;
        }
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat kelas: $e')),
        );
      }
    }
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _proofImage = File(pickedFile.path);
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

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedClassId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kelas terlebih dahulu')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final user = _authService.currentUser;
      if (user == null) throw Exception('User not logged in');

      final selectedClass = _enrolledClasses.firstWhere(
        (c) => c.id == _selectedClassId,
      );

      await _absenceService.submitAbsenceRequest(
        studentId: user.uid,
        studentName: user.displayName ?? user.email ?? 'Student',
        classId: selectedClass.id,
        className: selectedClass.name,
        absenceDate: _selectedDate,
        reason: _selectedReason,
        description: _descriptionController.text.trim(),
        proofImage: _proofImage,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permohonan izin berhasil dikirim'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengirim: $e')),
        );
      }
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text(
          'Permohonan Izin',
          style: TextStyle(
            fontWeight: AppTypography.bold,
            color: AppColors.cardBackground,
          ),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.cardBackground),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Info Card
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: AppSpacing.roundedMd,
                        border: Border.all(color: Colors.blue[100]!),
                      ),
                      child: Row(
                        children: [
                          Icon(Iconsax.info_circle, color: Colors.blue[700]),
                          SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              'Ajukan izin jika tidak bisa hadir. Sertakan foto bukti untuk mempercepat persetujuan.',
                              style: TextStyle(
                                fontSize: AppTypography.bodySmall,
                                color: Colors.blue[900],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: AppSpacing.xxl),

                    // Class Selection
                    _buildClassSelection(),
                    SizedBox(height: AppSpacing.lg),

                    // Date Selection
                    _buildDateSelection(),
                    SizedBox(height: AppSpacing.lg),

                    // Reason Selection
                    _buildReasonSelection(),
                    SizedBox(height: AppSpacing.lg),

                    // Description
                    _buildDescription(),
                    SizedBox(height: AppSpacing.lg),

                    // Photo Proof
                    _buildPhotoProof(),
                    SizedBox(height: AppSpacing.xxl),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submitRequest,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppSpacing.roundedMd,
                          ),
                          elevation: 0,
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.cardBackground,
                                ),
                              )
                            : const Text(
                                'Kirim Permohonan',
                                style: TextStyle(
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

  Widget _buildClassSelection() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedMd,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.accentTealSurface,
                  borderRadius: AppSpacing.roundedSm,
                ),
                child: const Icon(Iconsax.book, color: AppColors.accentTeal, size: 20),
              ),
              SizedBox(width: AppSpacing.md),
              const Text(
                'Pilih Kelas',
                style: TextStyle(
                  fontSize: AppTypography.titleLarge,
                  fontWeight: AppTypography.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            value: _selectedClassId,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: AppSpacing.roundedSm,
              ),
              filled: true,
              fillColor: AppColors.backgroundGrey,
            ),
            items: _enrolledClasses.map((classItem) {
              return DropdownMenuItem(
                value: classItem.id,
                child: Text(classItem.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => _selectedClassId = value);
            },
            validator: (value) {
              if (value == null) return 'Pilih kelas';
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelection() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedMd,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: AppSpacing.roundedSm,
                ),
                child:
                    const Icon(Iconsax.calendar, color: Colors.blue, size: 20),
              ),
              SizedBox(width: AppSpacing.md),
              const Text(
                'Tanggal Tidak Hadir',
                style: TextStyle(
                  fontSize: AppTypography.titleLarge,
                  fontWeight: AppTypography.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          InkWell(
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime.now().subtract(const Duration(days: 7)),
                lastDate: DateTime.now().add(const Duration(days: 30)),
              );
              if (date != null) {
                setState(() => _selectedDate = date);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.divider!),
                borderRadius: AppSpacing.roundedSm,
                color: AppColors.backgroundGrey,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    DateFormat('EEEE, dd MMMM yyyy').format(_selectedDate),
                    style: const TextStyle(fontSize: AppTypography.titleLarge),
                  ),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonSelection() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedMd,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: AppSpacing.roundedSm,
                ),
                child: const Icon(Iconsax.note_text,
                    color: Colors.orange, size: 20),
              ),
              SizedBox(width: AppSpacing.md),
              const Text(
                'Alasan',
                style: TextStyle(
                  fontSize: AppTypography.titleLarge,
                  fontWeight: AppTypography.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 8,
            children: [
              _buildReasonChip('Sakit', 'sick'),
              _buildReasonChip('Izin', 'permission'),
              _buildReasonChip('Lainnya', 'other'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReasonChip(String label, String value) {
    final isSelected = _selectedReason == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _selectedReason = value);
      },
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textPrimary,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  Widget _buildDescription() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedMd,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: AppSpacing.roundedSm,
                ),
                child: const Icon(Iconsax.message_text,
                    color: Colors.green, size: 20),
              ),
              SizedBox(width: AppSpacing.md),
              const Text(
                'Keterangan',
                style: TextStyle(
                  fontSize: AppTypography.titleLarge,
                  fontWeight: AppTypography.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _descriptionController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Jelaskan alasan tidak hadir...',
              border: OutlineInputBorder(
                borderRadius: AppSpacing.roundedSm,
              ),
              filled: true,
              fillColor: AppColors.backgroundGrey,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Keterangan wajib diisi';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoProof() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedMd,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: AppSpacing.roundedSm,
                ),
                child: const Icon(Iconsax.camera, color: Colors.red, size: 20),
              ),
              SizedBox(width: AppSpacing.md),
              const Text(
                'Foto Bukti',
                style: TextStyle(
                  fontSize: AppTypography.titleLarge,
                  fontWeight: AppTypography.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          if (_proofImage != null) ...[
            ClipRRect(
              borderRadius: AppSpacing.roundedSm,
              child: Image.file(
                _proofImage!,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(height: AppSpacing.md),
          ],
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Iconsax.camera),
              label: Text(_proofImage == null ? 'Ambil Foto' : 'Ganti Foto'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.all(AppSpacing.lg),
                shape: RoundedRectangleBorder(
                  borderRadius: AppSpacing.roundedSm,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
