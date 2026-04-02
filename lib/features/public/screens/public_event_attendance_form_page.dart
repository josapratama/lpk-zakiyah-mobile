import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/models/schedule_model.dart';
import '../../../core/services/services_exports.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class PublicEventAttendanceFormPage extends StatefulWidget {
  final String scheduleId;

  const PublicEventAttendanceFormPage({super.key, required this.scheduleId});

  @override
  State<PublicEventAttendanceFormPage> createState() =>
      _PublicEventAttendanceFormPageState();
}

class _PublicEventAttendanceFormPageState
    extends State<PublicEventAttendanceFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _scheduleService = ScheduleService();
  final _attendanceService = EventAttendanceService();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _schoolOriginController = TextEditingController();
  final _birthPlaceController = TextEditingController();

  DateTime? _birthDate;
  ScheduleModel? _schedule;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _schoolOriginController.dispose();
    _birthPlaceController.dispose();
    super.dispose();
  }

  Future<void> _loadSchedule() async {
    try {
      final schedule =
          await _scheduleService.getScheduleById(widget.scheduleId);

      if (schedule == null) {
        setState(() {
          _errorMessage = 'Event tidak ditemukan';
          _isLoading = false;
        });
        return;
      }

      // Check if QR is valid
      final isValid = _attendanceService.isQRCodeValid(schedule);
      if (!isValid) {
        setState(() {
          _errorMessage =
              'QR Code belum aktif atau sudah tidak berlaku.\nQR aktif 30 menit sebelum event dimulai sampai event selesai.';
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _schedule = schedule;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Event Attendance'),
          backgroundColor: AppColors.accentTeal,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null || _schedule == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Event Attendance'),
          backgroundColor: AppColors.accentTeal,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
                SizedBox(height: AppSpacing.xxl),
                Text(
                  _errorMessage ?? 'Event tidak tersedia',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: AppTypography.titleLarge),
                ),
                SizedBox(height: AppSpacing.xxl),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kembali'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Kehadiran Event'),
        backgroundColor: AppColors.accentTeal,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            // Event Info Card
            Card(
              color: AppColors.primarySurface,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _schedule!.title,
                      style: const TextStyle(
                        fontSize: AppTypography.headlineMedium,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(_schedule!.description),
                    const Divider(height: 24),
                    _buildEventInfo(
                      Icons.person,
                      'Instructor',
                      _schedule!.instructor,
                    ),
                    _buildEventInfo(
                      Icons.calendar_today,
                      'Tanggal',
                      DateFormat('EEEE, dd MMMM yyyy').format(_schedule!.date),
                    ),
                    _buildEventInfo(
                      Icons.access_time,
                      'Waktu',
                      '${_schedule!.startTime} - ${_schedule!.endTime}',
                    ),
                    _buildEventInfo(
                      Icons.location_on,
                      'Lokasi',
                      _schedule!.location,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: AppSpacing.xxl),

            // Warning Card
            Card(
              color: Colors.orange[50],
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber, color: Colors.orange[700]),
                    SizedBox(width: AppSpacing.md),
                    const Expanded(
                      child: Text(
                        'Pastikan data yang Anda isi benar dan lengkap. Data ini akan digunakan untuk pembuatan sertifikat.',
                        style: TextStyle(fontSize: AppTypography.bodySmall),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: AppSpacing.xxl),

            // Form Title
            const Text(
              'Data Peserta',
              style: TextStyle(
                fontSize: AppTypography.headlineSmall,
                fontWeight: AppTypography.bold,
              ),
            ),
            SizedBox(height: AppSpacing.lg),

            // Full Name
            TextFormField(
              controller: _fullNameController,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap *',
                hintText: 'Masukkan nama lengkap sesuai KTP/Identitas',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama lengkap wajib diisi';
                }
                if (value.trim().length < 3) {
                  return 'Nama minimal 3 karakter';
                }
                return null;
              },
            ),
            SizedBox(height: AppSpacing.lg),

            // Email
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email *',
                hintText: 'contoh@email.com',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email wajib diisi';
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                    .hasMatch(value)) {
                  return 'Format email tidak valid';
                }
                return null;
              },
            ),
            SizedBox(height: AppSpacing.lg),

            // Phone Number
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'No. Telepon/WhatsApp *',
                hintText: '08xxxxxxxxxx',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'No. telepon wajib diisi';
                }
                if (value.trim().length < 10) {
                  return 'No. telepon minimal 10 digit';
                }
                return null;
              },
            ),
            SizedBox(height: AppSpacing.lg),

            // Address
            TextFormField(
              controller: _addressController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Alamat Lengkap *',
                hintText: 'Jalan, RT/RW, Kelurahan, Kecamatan, Kota',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.home),
                alignLabelWithHint: true,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Alamat wajib diisi';
                }
                if (value.trim().length < 10) {
                  return 'Alamat terlalu singkat';
                }
                return null;
              },
            ),
            SizedBox(height: AppSpacing.lg),

            // School Origin
            TextFormField(
              controller: _schoolOriginController,
              decoration: const InputDecoration(
                labelText: 'Asal Sekolah/Instansi *',
                hintText: 'Nama sekolah atau instansi',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.school),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Asal sekolah/instansi wajib diisi';
                }
                return null;
              },
            ),
            SizedBox(height: AppSpacing.lg),

            // Birth Place
            TextFormField(
              controller: _birthPlaceController,
              decoration: const InputDecoration(
                labelText: 'Tempat Lahir *',
                hintText: 'Kota tempat lahir',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.place),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Tempat lahir wajib diisi';
                }
                return null;
              },
            ),
            SizedBox(height: AppSpacing.lg),

            // Birth Date
            InkWell(
              onTap: _selectBirthDate,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Tanggal Lahir *',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.cake),
                  errorText: _birthDate == null && _isSubmitting
                      ? 'Tanggal lahir wajib diisi'
                      : null,
                ),
                child: Text(
                  _birthDate == null
                      ? 'Pilih tanggal lahir'
                      : DateFormat('dd MMMM yyyy').format(_birthDate!),
                  style: TextStyle(
                    color: _birthDate == null ? Colors.grey : Colors.black,
                  ),
                ),
              ),
            ),
            SizedBox(height: AppSpacing.xxxl),

            // Submit Button
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitAttendance,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentTeal,
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: AppColors.cardBackground)
                    : const Text(
                        'Submit Kehadiran',
                        style: TextStyle(fontSize: AppTypography.titleLarge),
                      ),
              ),
            ),
            SizedBox(height: AppSpacing.lg),

            // Privacy Note
            Text(
              'Dengan mengisi formulir ini, Anda menyetujui bahwa data yang Anda berikan akan digunakan untuk keperluan administrasi event dan pembuatan sertifikat.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppTypography.labelMedium,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventInfo(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: AppSpacing.iconSm, color: AppColors.textPrimary),
          SizedBox(width: AppSpacing.sm),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: AppTypography.bold),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Future<void> _selectBirthDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      helpText: 'Pilih Tanggal Lahir',
    );

    if (date != null) {
      setState(() {
        _birthDate = date;
      });
    }
  }

  Future<void> _submitAttendance() async {
    setState(() {
      _isSubmitting = true;
    });

    if (!_formKey.currentState!.validate() || _birthDate == null) {
      setState(() {
        _isSubmitting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mohon lengkapi semua field yang wajib diisi'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Check if already attended
      final hasAttended = await _attendanceService.hasAttended(
        widget.scheduleId,
        _emailController.text.trim(),
      );

      if (hasAttended) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text('Email ini sudah melakukan absensi untuk event ini'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        setState(() {
          _isSubmitting = false;
        });
        return;
      }

      // Record attendance
      await _attendanceService.recordAttendance(
        scheduleId: widget.scheduleId,
        scheduleName: _schedule!.title,
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        schoolOrigin: _schoolOriginController.text.trim(),
        birthPlace: _birthPlaceController.text.trim(),
        birthDate: _birthDate!,
      );

      if (mounted) {
        // Show success dialog
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green[700], size: 32),
                SizedBox(width: AppSpacing.md),
                const Text('Berhasil!'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Kehadiran Anda telah tercatat.',
                  style: TextStyle(fontWeight: AppTypography.bold),
                ),
                SizedBox(height: AppSpacing.md),
                const Text(
                  'Terima kasih telah menghadiri event ini. Sertifikat akan dikirimkan ke email Anda setelah event selesai.',
                ),
                SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: AppSpacing.roundedSm,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue[700], size: 20),
                      SizedBox(width: AppSpacing.sm),
                      const Expanded(
                        child: Text(
                          'Pastikan email Anda aktif untuk menerima sertifikat.',
                          style: TextStyle(fontSize: AppTypography.labelMedium),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(context); // Close form page
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentTeal,
                ),
                child: const Text('Selesai'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }
}
