import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/models/class_model.dart';
import '../../../core/models/curriculum_model.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class InstructorMaterialsPage extends StatefulWidget {
  const InstructorMaterialsPage({super.key});

  @override
  State<InstructorMaterialsPage> createState() =>
      _InstructorMaterialsPageState();
}

class _InstructorMaterialsPageState extends State<InstructorMaterialsPage> {
  final _materialService = MaterialService();
  final _curriculumService = CurriculumService();
  final _classService = ClassService();
  String? _selectedClassId;
  List<ClassModel> _instructorClasses = [];

  @override
  void initState() {
    super.initState();
    _loadInstructorClasses();
  }

  Future<void> _loadInstructorClasses() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final classes = await _classService.getInstructorClasses(user.uid);
      setState(() {
        _instructorClasses = classes;
        if (classes.isNotEmpty) {
          _selectedClassId = classes.first.id;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Materi Pembelajaran'),
        backgroundColor: AppColors.primary,
        elevation: 0,
      ),
      body: _instructorClasses.isEmpty
          ? const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            )
          : Column(
              children: [
                _buildClassSelector(),
                Expanded(
                  child: _selectedClassId != null
                      ? _buildMaterialsList()
                      : const Center(
                          child: Text('Pilih kelas untuk melihat materi'),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildClassSelector() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primary,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pilih Kelas',
            style: TextStyle(
              color: AppColors.cardBackground,
              fontSize: AppTypography.titleSmall,
              fontWeight: AppTypography.medium,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.cardBackground,
              borderRadius: AppSpacing.roundedSm,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedClassId,
                isExpanded: true,
                icon: const Icon(Icons.arrow_drop_down),
                items: _instructorClasses.map((classItem) {
                  return DropdownMenuItem(
                    value: classItem.id,
                    child: Text(classItem.name),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedClassId = value;
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialsList() {
    return StreamBuilder<List<CurriculumModel>>(
      stream: _curriculumService.getCurriculumsByClass(_selectedClassId!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppColors.primary,
            ),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error: ${snapshot.error}'),
          );
        }

        final curriculums = snapshot.data ?? [];

        if (curriculums.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.book_outlined,
                  size: 64,
                  color: AppColors.border,
                ),
                SizedBox(height: AppSpacing.lg),
                Text(
                  'Belum ada materi',
                  style: TextStyle(
                    fontSize: AppTypography.titleLarge,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: curriculums.length,
          itemBuilder: (context, index) {
            return _buildMaterialCard(curriculums[index], index + 1);
          },
        );
      },
    );
  }

  Widget _buildMaterialCard(CurriculumModel curriculum, int number) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: AppSpacing.roundedMd,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppSpacing.roundedMd,
          onTap: () => _showMaterialDetail(curriculum),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: AppSpacing.roundedSm,
                  ),
                  child: Center(
                    child: Text(
                      '$number',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: AppTypography.headlineSmall,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        curriculum.materialTitle,
                        style: const TextStyle(
                          fontSize: AppTypography.titleLarge,
                          fontWeight: AppTypography.semiBold,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: AppSpacing.iconXs,
                            color: AppColors.textSecondary,
                          ),
                          SizedBox(width: AppSpacing.xs),
                          Text(
                            curriculum.instructorName,
                            style: TextStyle(
                              fontSize: AppTypography.labelMedium,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: curriculum.status == 'active'
                              ? AppColors.primary.withValues(alpha: 0.1)
                              : Colors.grey.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          curriculum.status == 'active' ? 'Aktif' : 'Selesai',
                          style: TextStyle(
                            fontSize: AppTypography.labelSmall,
                            color: curriculum.status == 'active'
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontWeight: AppTypography.medium,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: AppColors.border,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showMaterialDetail(CurriculumModel curriculum) async {
    final material =
        await _materialService.getMaterialById(curriculum.materialId);

    if (!mounted) return;

    if (material == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Materi tidak ditemukan')),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      material.title,
                      style: const TextStyle(
                        fontSize: AppTypography.displaySmall,
                        fontWeight: AppTypography.bold,
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg),
                    _buildInfoRow(
                        Icons.category, 'Kategori', material.category),
                    SizedBox(height: AppSpacing.sm),
                    _buildInfoRow(Icons.insert_drive_file, 'Tipe File',
                        material.fileType.toUpperCase()),
                    SizedBox(height: AppSpacing.sm),
                    _buildInfoRow(
                        Icons.person, 'Dibuat oleh', material.createdByName),
                    SizedBox(height: AppSpacing.sm),
                    _buildInfoRow(
                        Icons.visibility, 'Dilihat', '${material.viewCount}x'),
                    SizedBox(height: AppSpacing.sm),
                    _buildInfoRow(Icons.download, 'Diunduh',
                        '${material.downloadCount}x'),
                    SizedBox(height: AppSpacing.xxl),
                    const Text(
                      'Deskripsi',
                      style: TextStyle(
                        fontSize: AppTypography.titleLarge,
                        fontWeight: AppTypography.semiBold,
                      ),
                    ),
                    SizedBox(height: AppSpacing.sm),
                    Text(
                      material.description,
                      style: TextStyle(
                        fontSize: AppTypography.titleSmall,
                        color: AppColors.textPrimary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: AppSpacing.iconSm, color: AppColors.textSecondary),
        SizedBox(width: AppSpacing.sm),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: AppTypography.titleSmall,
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
    );
  }
}
