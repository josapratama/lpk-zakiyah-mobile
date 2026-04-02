import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/services/attendance/absence_request_service.dart';
import '../../../core/models/absence_request_model.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class AbsenceApprovalPage extends StatefulWidget {
  const AbsenceApprovalPage({super.key});

  @override
  State<AbsenceApprovalPage> createState() => _AbsenceApprovalPageState();
}

class _AbsenceApprovalPageState extends State<AbsenceApprovalPage> {
  final _authService = AuthService();
  final _classService = ClassService();
  final _absenceService = AbsenceRequestService();

  bool _isLoading = true;
  List<String> _classIds = [];

  @override
  void initState() {
    super.initState();
    _loadInstructorClasses();
  }

  Future<void> _loadInstructorClasses() async {
    try {
      final user = _authService.currentUser;
      if (user == null) return;

      final classes = await _classService.getInstructorClasses(user.uid);
      setState(() {
        _classIds = classes.map((c) => c.id).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text(
          'Persetujuan Izin',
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
          : StreamBuilder<List<AbsenceRequestModel>>(
              stream: _absenceService
                  .getPendingAbsenceRequestsForInstructor(_classIds),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final requests = snapshot.data ?? [];

                if (requests.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    return _buildRequestCard(requests[index]);
                  },
                );
              },
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.task_square, size: 80, color: AppColors.border),
          SizedBox(height: AppSpacing.lg),
          Text(
            'Tidak ada permohonan izin',
            style: TextStyle(
              fontSize: AppTypography.headlineSmall,
              color: AppColors.textSecondary,
              fontWeight: AppTypography.medium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(AbsenceRequestModel request) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
          // Header
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: _getReasonColor(request.reason).withValues(alpha: 0.1),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: _getReasonColor(request.reason),
                  child: Text(
                    request.studentName.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: AppColors.cardBackground,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.studentName,
                        style: const TextStyle(
                          fontSize: AppTypography.titleLarge,
                          fontWeight: AppTypography.bold,
                        ),
                      ),
                      Text(
                        request.className,
                        style: TextStyle(
                          fontSize: AppTypography.titleSmall,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getReasonColor(request.reason),
                    borderRadius: AppSpacing.roundedFull,
                  ),
                  child: Text(
                    _getReasonLabel(request.reason),
                    style: const TextStyle(
                      color: AppColors.cardBackground,
                      fontSize: AppTypography.labelMedium,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow(
                  icon: Iconsax.calendar,
                  label: 'Tanggal',
                  value: DateFormat('EEEE, dd MMM yyyy', 'id_ID')
                      .format(request.absenceDate),
                ),
                SizedBox(height: AppSpacing.md),
                _buildInfoRow(
                  icon: Iconsax.message_text,
                  label: 'Keterangan',
                  value: request.description,
                ),
                if (request.proofImageUrl != null) ...[
                  SizedBox(height: AppSpacing.md),
                  const Text(
                    'Foto Bukti:',
                    style: TextStyle(
                      fontSize: AppTypography.titleSmall,
                      fontWeight: AppTypography.semiBold,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  ClipRRect(
                    borderRadius: AppSpacing.roundedSm,
                    child: Image.network(
                      request.proofImageUrl!,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          height: 200,
                          color: AppColors.divider,
                          child: const Center(
                            child: Icon(Icons.error, color: Colors.red),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Actions
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showRejectDialog(request),
                    icon: const Icon(Iconsax.close_circle),
                    label: const Text('Tolak'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppSpacing.roundedSm,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _approveRequest(request),
                    icon: const Icon(Iconsax.tick_circle),
                    label: const Text('Setujui'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppSpacing.roundedSm,
                      ),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: AppSpacing.iconSm, color: AppColors.textSecondary),
        SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: AppTypography.labelMedium,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: AppTypography.titleSmall,
                  fontWeight: AppTypography.medium,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getReasonColor(String reason) {
    switch (reason) {
      case 'sick':
        return Colors.red;
      case 'permission':
        return Colors.blue;
      default:
        return Colors.orange;
    }
  }

  String _getReasonLabel(String reason) {
    switch (reason) {
      case 'sick':
        return 'SAKIT';
      case 'permission':
        return 'IZIN';
      default:
        return 'LAINNYA';
    }
  }

  Future<void> _approveRequest(AbsenceRequestModel request) async {
    try {
      final user = _authService.currentUser;
      if (user == null) return;

      await _absenceService.approveAbsenceRequest(
        requestId: request.id,
        reviewedBy: user.uid,
        reviewedByName: user.displayName ?? user.email ?? 'Instructor',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permohonan disetujui'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyetujui: $e')),
        );
      }
    }
  }

  Future<void> _showRejectDialog(AbsenceRequestModel request) async {
    final noteController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppSpacing.roundedLg),
        title: const Text('Tolak Permohonan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Berikan alasan penolakan:'),
            SizedBox(height: AppSpacing.md),
            TextField(
              controller: noteController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Alasan penolakan...',
                border: OutlineInputBorder(
                  borderRadius: AppSpacing.roundedSm,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Tolak'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      try {
        final user = _authService.currentUser;
        if (user == null) return;

        await _absenceService.rejectAbsenceRequest(
          requestId: request.id,
          reviewedBy: user.uid,
          reviewedByName: user.displayName ?? user.email ?? 'Instructor',
          reviewNote: noteController.text.trim(),
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Permohonan ditolak'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menolak: $e')),
          );
        }
      }
    }

    noteController.dispose();
  }
}
