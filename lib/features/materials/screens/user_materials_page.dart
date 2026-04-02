import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/models/material_model.dart';
import 'material_detail_page.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class UserMaterialsPage extends StatefulWidget {
  const UserMaterialsPage({super.key});

  @override
  State<UserMaterialsPage> createState() => _UserMaterialsPageState();
}

class _UserMaterialsPageState extends State<UserMaterialsPage> {
  final _materialService = MaterialService();
  String _selectedCategory = 'all';
  String _searchQuery = '';

  final List<String> _categories = [
    'all',
    'Programming',
    'Database',
    'Design',
    'Business',
    'Language',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Materials'),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          // Search and Filter
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            color: AppColors.backgroundGrey,
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search materials...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: AppSpacing.roundedMd,
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value.toLowerCase());
                  },
                ),
                SizedBox(height: AppSpacing.md),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((category) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(category == 'all' ? 'All' : category),
                          selected: _selectedCategory == category,
                          onSelected: (selected) {
                            setState(() => _selectedCategory = category);
                          },
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: _selectedCategory == category
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          // Materials List
          Expanded(
            child: StreamBuilder<List<MaterialModel>>(
              stream: _materialService.getPublishedMaterials(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                var materials = snapshot.data ?? [];

                // Apply category filter
                if (_selectedCategory != 'all') {
                  materials = materials
                      .where((m) => m.category == _selectedCategory)
                      .toList();
                }

                // Apply search
                if (_searchQuery.isNotEmpty) {
                  materials = materials.where((m) {
                    return m.title.toLowerCase().contains(_searchQuery) ||
                        m.description.toLowerCase().contains(_searchQuery);
                  }).toList();
                }

                if (materials.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.book_outlined,
                            size: 80, color: AppColors.border),
                        SizedBox(height: AppSpacing.lg),
                        Text('No materials available',
                            style: TextStyle(
                                fontSize: AppTypography.headlineSmall, color: AppColors.textSecondary)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: materials.length,
                  itemBuilder: (context, index) {
                    final material = materials[index];
                    return _buildMaterialCard(material);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialCard(MaterialModel material) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MaterialDetailPage(material: material),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: _getFileTypeColor(material.fileType).withAlpha(25),
                      borderRadius: AppSpacing.roundedSm,
                    ),
                    child: Icon(
                      _getFileTypeIcon(material.fileType),
                      color: _getFileTypeColor(material.fileType),
                      size: AppSpacing.iconMd,
                    ),
                  ),
                  SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          material.title,
                          style: const TextStyle(
                              fontSize: AppTypography.titleLarge, fontWeight: AppTypography.bold),
                        ),
                        Text(
                          material.category,
                          style:
                              TextStyle(fontSize: AppTypography.titleSmall, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios,
                      size: 16, color: Colors.grey),
                ],
              ),
              SizedBox(height: AppSpacing.md),
              Text(
                material.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: AppColors.textPrimary),
              ),
              SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  _buildStatChip(
                      Icons.visibility, '${material.viewCount} views'),
                  SizedBox(width: AppSpacing.sm),
                  _buildStatChip(
                      Icons.download, '${material.downloadCount} downloads'),
                  SizedBox(width: AppSpacing.sm),
                  _buildStatChip(Icons.person, material.createdByName),
                ],
              ),
              SizedBox(height: AppSpacing.sm),
              Text(
                'Added ${DateFormat('dd MMM yyyy').format(material.createdAt)}',
                style: TextStyle(fontSize: AppTypography.labelMedium, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: AppSpacing.roundedMd,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSpacing.iconXs, color: AppColors.textPrimary),
          SizedBox(width: AppSpacing.xs),
          Text(label, style: TextStyle(fontSize: AppTypography.labelMedium, color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  IconData _getFileTypeIcon(String fileType) {
    switch (fileType) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'video':
        return Icons.video_library;
      case 'document':
        return Icons.description;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color _getFileTypeColor(String fileType) {
    switch (fileType) {
      case 'pdf':
        return Colors.red;
      case 'video':
        return Colors.blue;
      case 'document':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
