import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/models/class_model.dart';
import '../../../core/models/class_enrollment_model.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class InstructorStudentsPage extends StatefulWidget {
  const InstructorStudentsPage({super.key});

  @override
  State<InstructorStudentsPage> createState() => _InstructorStudentsPageState();
}

class _InstructorStudentsPageState extends State<InstructorStudentsPage> {
  final _authService = AuthService();
  final _classService = ClassService();
  final _enrollmentService = ClassEnrollmentService();

  List<ClassModel> _classes = [];
  String? _selectedClassId;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundGrey,
      appBar: AppBar(
        title: const Text(
          'My Students',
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
                    _buildClassSelector(),
                    Expanded(
                      child: _selectedClassId != null
                          ? _buildStudentsList()
                          : const Center(child: Text('Select a class')),
                    ),
                  ],
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.people, size: 80, color: AppColors.border),
          SizedBox(height: AppSpacing.lg),
          Text(
            'No Classes Assigned',
            style: TextStyle(
              fontSize: AppTypography.headlineMedium,
              fontWeight: AppTypography.bold,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            'You don\'t have any classes yet',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildClassSelector() {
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
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: AppSpacing.roundedSm,
                      ),
                      child: const Icon(
                        Iconsax.book,
                        size: AppSpacing.iconSm,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            classItem.name,
                            style: const TextStyle(fontWeight: AppTypography.semiBold),
                          ),
                          Text(
                            '${classItem.enrolledCount} students',
                            style: TextStyle(
                              fontSize: AppTypography.labelMedium,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() => _selectedClassId = value);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStudentsList() {
    return StreamBuilder<List<ClassEnrollmentModel>>(
      stream: _enrollmentService.getClassEnrollments(_selectedClassId!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final students = snapshot.data ?? [];

        if (students.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Iconsax.user_search, size: 64, color: AppColors.border),
                SizedBox(height: AppSpacing.lg),
                Text(
                  'No Students Enrolled',
                  style: TextStyle(
                    fontSize: AppTypography.headlineSmall,
                    fontWeight: AppTypography.bold,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: students.length,
          itemBuilder: (context, index) {
            final student = students[index];
            return _buildStudentCard(student, index + 1);
          },
        );
      },
    );
  }

  Widget _buildStudentCard(ClassEnrollmentModel student, int number) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: ListTile(
        contentPadding: const EdgeInsets.all(AppSpacing.lg),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
          child: Text(
            student.studentName[0].toUpperCase(),
            style: const TextStyle(
              fontSize: AppTypography.headlineMedium,
              fontWeight: AppTypography.bold,
              color: AppColors.primary,
            ),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: AppSpacing.roundedXs,
              ),
              child: Text(
                '#$number',
                style: const TextStyle(
                  fontSize: AppTypography.labelMedium,
                  fontWeight: AppTypography.bold,
                ),
              ),
            ),
            SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                student.studentName,
                style: const TextStyle(
                  fontWeight: AppTypography.bold,
                  fontSize: AppTypography.titleLarge,
                ),
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(Iconsax.sms, size: AppSpacing.iconXs, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    student.studentEmail,
                    style: TextStyle(
                      fontSize: AppTypography.bodySmall,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Icon(Iconsax.calendar, size: AppSpacing.iconXs, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Text(
                  'Enrolled: ${_formatDate(student.enrolledAt)}',
                  style: TextStyle(
                    fontSize: AppTypography.labelMedium,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: student.status == 'enrolled'
                ? Colors.green.withValues(alpha: 0.1)
                : Colors.grey.withValues(alpha: 0.1),
            borderRadius: AppSpacing.roundedFull,
          ),
          child: Text(
            student.status.toUpperCase(),
            style: TextStyle(
              fontSize: AppTypography.labelSmall,
              fontWeight: AppTypography.bold,
              color: student.status == 'enrolled' ? Colors.green : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
