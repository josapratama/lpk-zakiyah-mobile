import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/models/class_model.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class InstructorAttendancePage extends StatefulWidget {
  const InstructorAttendancePage({super.key});

  @override
  State<InstructorAttendancePage> createState() =>
      _InstructorAttendancePageState();
}

class _InstructorAttendancePageState extends State<InstructorAttendancePage> {
  final _authService = AuthService();
  final _classService = ClassService();

  List<ClassModel> _classes = [];
  String? _selectedClassId;
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadClasses();
  }

  Future<void> _loadClasses() async {
    try {
      final user = _authService.currentUser;
      if (user == null) return;

      final classes = await _classService.getInstructorClasses(user.uid);
      setState(() {
        _classes = classes;
        _isLoading = false;
        if (classes.isNotEmpty) {
          _selectedClassId = classes.first.id;
        }
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text(
          'Attendance Report',
          style: TextStyle(fontWeight: AppTypography.bold),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _classes.isEmpty
              ? _buildEmptyState()
              : Column(
                  children: [
                    _buildFilters(),
                    Expanded(child: _buildAttendanceReport()),
                  ],
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.clipboard_text, size: 80, color: AppColors.border),
          SizedBox(height: AppSpacing.lg),
          Text(
            'No Classes Assigned',
            style: TextStyle(
              fontSize: AppTypography.headlineMedium,
              fontWeight: AppTypography.bold,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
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
          const Text(
            'Select Class',
            style: TextStyle(
              fontSize: AppTypography.titleSmall,
              fontWeight: AppTypography.semiBold,
              color: Colors.grey,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            value: _selectedClassId,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: AppSpacing.roundedMd,
              ),
              filled: true,
              fillColor: AppColors.backgroundGrey,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            items: _classes.map((classItem) {
              return DropdownMenuItem<String>(
                value: classItem.id,
                child: Text(classItem.name),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => _selectedClassId = value);
            },
          ),
          SizedBox(height: AppSpacing.lg),
          const Text(
            'Select Date',
            style: TextStyle(
              fontSize: AppTypography.titleSmall,
              fontWeight: AppTypography.semiBold,
              color: Colors.grey,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          InkWell(
            onTap: _selectDate,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.divider!),
                borderRadius: AppSpacing.roundedMd,
                color: AppColors.backgroundGrey,
              ),
              child: Row(
                children: [
                  const Icon(Iconsax.calendar, color: AppColors.primary),
                  SizedBox(width: AppSpacing.md),
                  Text(
                    DateFormat('EEEE, dd MMMM yyyy').format(_selectedDate),
                    style: const TextStyle(
                      fontSize: AppTypography.titleLarge,
                      fontWeight: AppTypography.medium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceReport() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          _buildStatisticsCards(),
          SizedBox(height: AppSpacing.lg),
          _buildAttendanceList(),
        ],
      ),
    );
  }

  Widget _buildStatisticsCards() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Present',
            '24',
            Iconsax.tick_circle,
            Colors.green,
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: _buildStatCard(
            'Absent',
            '3',
            Iconsax.close_circle,
            Colors.red,
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: _buildStatCard(
            'Late',
            '2',
            Iconsax.clock,
            Colors.orange,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedLg,
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: TextStyle(
              fontSize: AppTypography.displaySmall,
              fontWeight: AppTypography.bold,
              color: color,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: TextStyle(
              fontSize: AppTypography.labelMedium,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceList() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedLg,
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
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                const Icon(Iconsax.people, color: AppColors.primary),
                SizedBox(width: AppSpacing.sm),
                const Text(
                  'Student Attendance',
                  style: TextStyle(
                    fontSize: AppTypography.titleLarge,
                    fontWeight: AppTypography.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 5,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      AppColors.primary.withValues(alpha: 0.1),
                  child: Text(
                    'S${index + 1}',
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: AppTypography.bold,
                    ),
                  ),
                ),
                title: Text('Student ${index + 1}'),
                subtitle: Text('09:${15 + index}:00'),
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: index < 3
                        ? Colors.green.withValues(alpha: 0.1)
                        : Colors.orange.withValues(alpha: 0.1),
                    borderRadius: AppSpacing.roundedFull,
                  ),
                  child: Text(
                    index < 3 ? 'PRESENT' : 'LATE',
                    style: TextStyle(
                      fontSize: AppTypography.labelSmall,
                      fontWeight: AppTypography.bold,
                      color: index < 3 ? Colors.green : Colors.orange,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
