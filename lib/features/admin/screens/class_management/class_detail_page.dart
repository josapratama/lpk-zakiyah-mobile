import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/models/class_model.dart';
import '../../../../core/models/class_enrollment_model.dart';
import '../../../../core/models/curriculum_model.dart';
import '../../../../core/services/services_exports.dart';
import 'add_student_to_class_page.dart';
import '../curriculum/create_curriculum_page.dart';
import 'class_chat_page.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class ClassDetailPage extends StatefulWidget {
  final ClassModel classItem;

  const ClassDetailPage({super.key, required this.classItem});

  @override
  State<ClassDetailPage> createState() => _ClassDetailPageState();
}

class _ClassDetailPageState extends State<ClassDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _enrollmentService = ClassEnrollmentService();
  final _curriculumService = CurriculumService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Add listener to rebuild FAB when tab changes
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.classItem.name),
        backgroundColor: AppColors.primary,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Info', icon: Icon(Icons.info)),
            Tab(text: 'Students', icon: Icon(Icons.people)),
            Tab(text: 'Curriculum', icon: Icon(Icons.book)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildInfoTab(),
          _buildStudentsTab(),
          _buildCurriculumTab(),
        ],
      ),
      floatingActionButton: _tabController.index == 2
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        CreateCurriculumPage(classId: widget.classItem.id),
                  ),
                );
              },
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildInfoTab() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        // Class Info Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.classItem.name,
                  style: const TextStyle(
                    fontSize: AppTypography.displaySmall,
                    fontWeight: AppTypography.bold,
                  ),
                ),
                SizedBox(height: AppSpacing.sm),
                Text(
                  widget.classItem.description,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const Divider(height: 24),
                _buildInfoRow(Icons.person, 'Instructor',
                    widget.classItem.instructorName),
                _buildInfoRow(Icons.room, 'Room', widget.classItem.roomName),
                _buildInfoRow(Icons.people, 'Capacity',
                    '${widget.classItem.enrolledCount}/${widget.classItem.capacity}'),
                _buildInfoRow(
                  Icons.calendar_today,
                  'Period',
                  '${DateFormat('dd MMM yyyy').format(widget.classItem.startDate)} - ${DateFormat('dd MMM yyyy').format(widget.classItem.endDate)}',
                ),
                _buildInfoRow(
                  Icons.info,
                  'Status',
                  widget.classItem.status.toUpperCase(),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: AppSpacing.lg),

        // Group Chat Button
        SizedBox(
          height: 50,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ClassChatPage(classItem: widget.classItem),
                ),
              );
            },
            icon: const Icon(Icons.chat),
            label: const Text('Open Group Chat'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: AppSpacing.iconSm, color: AppColors.primary),
          SizedBox(width: AppSpacing.md),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: AppTypography.bold),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildStudentsTab() {
    return Column(
      children: [
        // Header with Add Button
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          color: AppColors.backgroundGrey,
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Enrolled: ${widget.classItem.enrolledCount}/${widget.classItem.capacity}',
                  style: const TextStyle(
                    fontSize: AppTypography.titleLarge,
                    fontWeight: AppTypography.bold,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: widget.classItem.isFull
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddStudentToClassPage(
                              classItem: widget.classItem,
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.person_add),
                label: const Text('Add Student'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
              ),
            ],
          ),
        ),

        // Students List
        Expanded(
          child: StreamBuilder<List<ClassEnrollmentModel>>(
            stream: _enrollmentService.getClassEnrollments(widget.classItem.id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final enrollments = snapshot.data ?? [];

              if (enrollments.isEmpty) {
                return const Center(
                  child: Text('No students enrolled yet'),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: enrollments.length,
                itemBuilder: (context, index) {
                  final enrollment = enrollments[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary,
                        child: Text(
                          enrollment.studentName.substring(0, 1).toUpperCase(),
                          style: const TextStyle(color: AppColors.cardBackground),
                        ),
                      ),
                      title: Text(enrollment.studentName),
                      subtitle: Text(enrollment.studentEmail),
                      trailing: IconButton(
                        icon:
                            const Icon(Icons.remove_circle, color: Colors.red),
                        onPressed: () => _removeStudent(enrollment),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCurriculumTab() {
    return StreamBuilder<List<CurriculumModel>>(
      stream: _curriculumService.getCurriculumsByClass(widget.classItem.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final curriculums = snapshot.data ?? [];

        if (curriculums.isEmpty) {
          return const Center(
            child: Text('No curriculum added yet\nTap + to add'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: curriculums.length,
          itemBuilder: (context, index) {
            final curriculum = curriculums[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Text(
                    curriculum.order.toString(),
                    style: const TextStyle(color: AppColors.cardBackground),
                  ),
                ),
                title: Text(curriculum.materialTitle),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Instructor: ${curriculum.instructorName}'),
                    Text(
                      'Days: ${_getDaysText(curriculum.scheduleId)}',
                      style: const TextStyle(fontSize: AppTypography.labelMedium),
                    ),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteCurriculum(curriculum.id),
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _getDaysText(String scheduleId) {
    const days = ['', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    try {
      final dayNumbers =
          scheduleId.split(',').map((d) => int.parse(d)).toList();
      return dayNumbers.map((d) => days[d]).join(', ');
    } catch (e) {
      return scheduleId;
    }
  }

  Future<void> _removeStudent(ClassEnrollmentModel enrollment) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Student'),
        content: Text('Remove ${enrollment.studentName} from this class?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _enrollmentService.removeStudent(
          enrollment.id,
          enrollment.classId,
          enrollment.studentId,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Student removed')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }

  Future<void> _deleteCurriculum(String curriculumId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Curriculum'),
        content: const Text('Are you sure you want to delete this curriculum?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _curriculumService.deleteCurriculum(curriculumId);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Curriculum deleted')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      }
    }
  }
}
