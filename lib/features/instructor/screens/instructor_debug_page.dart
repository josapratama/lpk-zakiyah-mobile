import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/services/services_exports.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class InstructorDebugPage extends StatefulWidget {
  const InstructorDebugPage({super.key});

  @override
  State<InstructorDebugPage> createState() => _InstructorDebugPageState();
}

class _InstructorDebugPageState extends State<InstructorDebugPage> {
  final _authService = AuthService();
  final _firestore = FirebaseFirestore.instance;

  Map<String, dynamic>? _userData;
  List<Map<String, dynamic>> _allClasses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDebugInfo();
  }

  Future<void> _loadDebugInfo() async {
    try {
      final user = _authService.currentUser;
      if (user == null) return;

      // Get user data from Firestore
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      _userData = userDoc.data();
      _userData?['uid'] = user.uid;
      _userData?['email'] = user.email;

      // Get all classes
      final classesSnapshot = await _firestore.collection('classes').get();
      _allClasses = classesSnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      setState(() => _isLoading = false);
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
        title: const Text('Debug Info'),
        backgroundColor: AppColors.primary,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSection('User Data', _userData),
                  SizedBox(height: AppSpacing.xxl),
                  _buildSection('All Classes', {'classes': _allClasses}),
                  SizedBox(height: AppSpacing.xxl),
                  _buildMatchingClasses(),
                ],
              ),
            ),
    );
  }

  Widget _buildSection(String title, Map<String, dynamic>? data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedMd,
        border: Border.all(color: AppColors.divider!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: AppTypography.headlineSmall,
              fontWeight: AppTypography.bold,
            ),
          ),
          const Divider(),
          if (data != null)
            Text(
              _prettyPrint(data),
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: AppTypography.labelMedium,
              ),
            )
          else
            const Text('No data'),
        ],
      ),
    );
  }

  Widget _buildMatchingClasses() {
    if (_userData == null) return const SizedBox();

    final uid = _userData!['uid'];
    final matchingClasses =
        _allClasses.where((c) => c['instructorId'] == uid).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: matchingClasses.isEmpty ? Colors.red[50] : Colors.green[50],
        borderRadius: AppSpacing.roundedMd,
        border: Border.all(
          color: matchingClasses.isEmpty ? Colors.red : Colors.green,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                matchingClasses.isEmpty ? Icons.error : Icons.check_circle,
                color: matchingClasses.isEmpty ? Colors.red : Colors.green,
              ),
              SizedBox(width: AppSpacing.sm),
              Text(
                'Matching Classes: ${matchingClasses.length}',
                style: TextStyle(
                  fontSize: AppTypography.headlineSmall,
                  fontWeight: AppTypography.bold,
                  color: matchingClasses.isEmpty ? Colors.red : Colors.green,
                ),
              ),
            ],
          ),
          const Divider(),
          if (matchingClasses.isEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'No classes found with instructorId matching your UID.',
                  style: TextStyle(color: Colors.red),
                ),
                SizedBox(height: AppSpacing.sm),
                Text('Your UID: $uid'),
                SizedBox(height: AppSpacing.sm),
                const Text('Available classes:'),
                ..._allClasses.map((c) => Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('• ${c['name']}'),
                          Text(
                            '  Current instructorId: ${c['instructorId']}',
                            style: TextStyle(
                              fontSize: AppTypography.labelMedium,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          SizedBox(height: AppSpacing.xs),
                          ElevatedButton.icon(
                            onPressed: () =>
                                _assignMeAsInstructor(c['id'], c['name']),
                            icon: const Icon(Icons.person_add, size: 16),
                            label: const Text('Assign Me'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            )
          else
            ...matchingClasses.map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('✓ ${c['name']} (${c['id']})'),
                )),
        ],
      ),
    );
  }

  String _prettyPrint(Map<String, dynamic> data) {
    final buffer = StringBuffer();
    data.forEach((key, value) {
      if (value is List) {
        buffer.writeln('$key: [${value.length} items]');
      } else if (value is Map) {
        buffer.writeln('$key: {...}');
      } else {
        buffer.writeln('$key: $value');
      }
    });
    return buffer.toString();
  }

  Future<void> _assignMeAsInstructor(String classId, String className) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Assign as Instructor'),
        content: Text(
          'Apakah Anda yakin ingin menjadi instructor untuk kelas "$className"?\n\n'
          'Ini akan mengubah instructorId di kelas tersebut.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
            ),
            child: const Text('Ya, Assign'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final uid = _userData!['uid'];
      final displayName = _userData!['displayName'] ?? 'Instructor';

      await _firestore.collection('classes').doc(classId).update({
        'instructorId': uid,
        'instructorName': displayName,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Berhasil! Anda sekarang instructor kelas ini.'),
            backgroundColor: Colors.green,
          ),
        );

        // Reload data
        _loadDebugInfo();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
