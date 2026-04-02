import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/services_exports.dart';
import '../../../../core/models/class_model.dart';
import 'create_class_page.dart';
import 'class_detail_page.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class ClassManagementPage extends StatefulWidget {
  const ClassManagementPage({super.key});

  @override
  State<ClassManagementPage> createState() => _ClassManagementPageState();
}

class _ClassManagementPageState extends State<ClassManagementPage> {
  final _classService = ClassService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Class Management'),
        backgroundColor: AppColors.primary,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateClassPage()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Class'),
        backgroundColor: AppColors.primary,
      ),
      body: StreamBuilder<List<ClassModel>>(
        stream: _classService.getAllClasses(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final classes = snapshot.data ?? [];

          if (classes.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.class_, size: 64, color: Colors.grey),
                  SizedBox(height: AppSpacing.lg),
                  Text(
                    'No classes yet',
                    style: TextStyle(fontSize: AppTypography.headlineSmall, color: Colors.grey),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    'Tap + to create your first class',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: classes.length,
            itemBuilder: (context, index) {
              final classItem = classes[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ClassDetailPage(classItem: classItem),
                      ),
                    );
                  },
                  child: ExpansionTile(
                    leading: CircleAvatar(
                      backgroundColor: _getStatusColor(classItem.status),
                      child: const Icon(Icons.class_, color: AppColors.cardBackground),
                    ),
                    title: Text(
                      classItem.name,
                      style: const TextStyle(fontWeight: AppTypography.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: AppSpacing.xs),
                        Text('Instructor: ${classItem.instructorName}'),
                        Text(
                          '${DateFormat('dd MMM yyyy').format(classItem.startDate)} - ${DateFormat('dd MMM yyyy').format(classItem.endDate)}',
                          style: const TextStyle(fontSize: AppTypography.labelMedium),
                        ),
                        Text(
                          'Students: ${classItem.enrolledCount}/${classItem.capacity}',
                          style: const TextStyle(
                              fontSize: AppTypography.labelMedium, fontWeight: AppTypography.bold),
                        ),
                      ],
                    ),
                    trailing: _buildStatusChip(classItem.status),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              classItem.description,
                              style: TextStyle(color: AppColors.textPrimary),
                            ),
                            SizedBox(height: AppSpacing.md),
                            Row(
                              children: [
                                const Icon(Icons.people, size: 16),
                                SizedBox(width: AppSpacing.xs),
                                Text('Capacity: ${classItem.capacity}'),
                                SizedBox(width: AppSpacing.lg),
                                const Icon(Icons.room, size: 16),
                                SizedBox(width: AppSpacing.xs),
                                Text('Room: ${classItem.roomName}'),
                              ],
                            ),
                            SizedBox(height: AppSpacing.md),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => CreateClassPage(
                                            classItem: classItem),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.edit, size: 18),
                                  label: const Text('Edit'),
                                ),
                                SizedBox(width: AppSpacing.sm),
                                TextButton.icon(
                                  onPressed: () => _deleteClass(classItem),
                                  icon: const Icon(Icons.delete,
                                      size: AppSpacing.iconSm, color: Colors.red),
                                  label: const Text('Delete',
                                      style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.2),
        borderRadius: AppSpacing.roundedMd,
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: _getStatusColor(status),
          fontSize: AppTypography.caption,
          fontWeight: AppTypography.bold,
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'inactive':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  Future<void> _deleteClass(ClassModel classItem) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Class'),
        content: Text('Are you sure you want to delete "${classItem.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _classService.deleteClass(classItem.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Class deleted successfully')),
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
