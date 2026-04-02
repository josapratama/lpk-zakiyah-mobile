import 'package:flutter/material.dart';
import '../../../../core/models/class_model.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/services/services_exports.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class AddStudentToClassPage extends StatefulWidget {
  final ClassModel classItem;

  const AddStudentToClassPage({super.key, required this.classItem});

  @override
  State<AddStudentToClassPage> createState() => _AddStudentToClassPageState();
}

class _AddStudentToClassPageState extends State<AddStudentToClassPage> {
  final _userService = UserService();
  final _enrollmentService = ClassEnrollmentService();
  final _searchController = TextEditingController();
  List<UserModel> _allUsers = [];
  List<UserModel> _filteredUsers = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      // Get all approved users with role 'user'
      final users = await _userService.getAllUsers();
      _allUsers = users
          .where((u) => u.role == 'user' && u.status == 'approved')
          .toList();

      // Filter out already enrolled students
      final enrolledIds = widget.classItem.enrolledStudents;
      _allUsers = _allUsers.where((u) => !enrolledIds.contains(u.id)).toList();

      _filteredUsers = _allUsers;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading users: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _filterUsers(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredUsers = _allUsers;
      } else {
        _filteredUsers = _allUsers.where((user) {
          return user.displayName.toLowerCase().contains(query.toLowerCase()) ||
              user.email.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final availableSlots = widget.classItem.availableSlots;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Student'),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            color: AppColors.backgroundGrey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.classItem.name,
                  style: const TextStyle(
                    fontSize: AppTypography.headlineSmall,
                    fontWeight: AppTypography.bold,
                  ),
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  'Available slots: $availableSlots',
                  style: TextStyle(
                    color: availableSlots > 0 ? Colors.green : Colors.red,
                    fontWeight: AppTypography.bold,
                  ),
                ),
              ],
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by name or email',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: AppSpacing.roundedSm,
                ),
              ),
              onChanged: _filterUsers,
            ),
          ),

          // Users List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredUsers.isEmpty
                    ? const Center(
                        child: Text('No available students'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _filteredUsers.length,
                        itemBuilder: (context, index) {
                          final user = _filteredUsers[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: AppColors.primary,
                                child: Text(
                                  user.displayName
                                      .substring(0, 1)
                                      .toUpperCase(),
                                  style: const TextStyle(color: AppColors.cardBackground),
                                ),
                              ),
                              title: Text(user.displayName),
                              subtitle: Text(user.email),
                              trailing: ElevatedButton(
                                onPressed: availableSlots > 0
                                    ? () => _enrollStudent(user)
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                ),
                                child: const Text('Add'),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Future<void> _enrollStudent(UserModel user) async {
    try {
      await _enrollmentService.enrollStudent(
        classId: widget.classItem.id,
        className: widget.classItem.name,
        studentId: user.id,
        studentName: user.displayName,
        studentEmail: user.email,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${user.displayName} added to class')),
        );
        Navigator.pop(context);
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
