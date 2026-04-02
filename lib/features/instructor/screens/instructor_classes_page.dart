import 'package:flutter/material.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/models/class_model.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class InstructorClassesPage extends StatefulWidget {
  const InstructorClassesPage({super.key});

  @override
  State<InstructorClassesPage> createState() => _InstructorClassesPageState();
}

class _InstructorClassesPageState extends State<InstructorClassesPage> {
  final _authService = AuthService();
  final _classService = ClassService();
  List<ClassModel> _classes = [];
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
      appBar: AppBar(
        title: const Text('My Classes'),
        backgroundColor: AppColors.primary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _classes.isEmpty
              ? const Center(child: Text('No classes assigned'))
              : ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: _classes.length,
                  itemBuilder: (context, index) {
                    final classItem = _classes[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primary,
                          child: Text(
                            classItem.name[0].toUpperCase(),
                            style: const TextStyle(color: AppColors.cardBackground),
                          ),
                        ),
                        title: Text(classItem.name),
                        subtitle: Text(
                          '${classItem.enrolledCount}/${classItem.capacity} students',
                        ),
                        trailing: Chip(
                          label: Text(classItem.status),
                          backgroundColor: classItem.status == 'active'
                              ? Colors.green.shade100
                              : Colors.grey.shade100,
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
