import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../../../../core/services/services_exports.dart';
import '../../../../core/models/material_model.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class MaterialManagementPage extends StatefulWidget {
  const MaterialManagementPage({super.key});

  @override
  State<MaterialManagementPage> createState() => _MaterialManagementPageState();
}

class _MaterialManagementPageState extends State<MaterialManagementPage> {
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
        title: const Text('Material Management'),
        backgroundColor: AppColors.primary,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMaterialDialog(),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Add Material'),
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
              stream: _materialService.getAllMaterials(),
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
                        Text(
                          'No materials found',
                          style:
                              TextStyle(fontSize: AppTypography.headlineSmall, color: AppColors.textSecondary),
                        ),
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
                    color: _getFileTypeColor(material.fileType)
                        .withValues(alpha: 0.1),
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
                          fontSize: AppTypography.titleLarge,
                          fontWeight: AppTypography.bold,
                        ),
                      ),
                      Text(
                        material.category,
                        style: TextStyle(
                          fontSize: AppTypography.titleSmall,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(material.isPublished),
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
                _buildStatChip(Icons.visibility, '${material.viewCount}'),
                SizedBox(width: AppSpacing.sm),
                _buildStatChip(Icons.download, '${material.downloadCount}'),
                SizedBox(width: AppSpacing.sm),
                _buildStatChip(
                  Icons.person,
                  material.createdByName,
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _editMaterial(material),
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Edit'),
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _togglePublish(material),
                    icon: Icon(
                      material.isPublished
                          ? Icons.visibility_off
                          : Icons.visibility,
                      size: AppSpacing.iconSm,
                    ),
                    label: Text(material.isPublished ? 'Unpublish' : 'Publish'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          material.isPublished ? Colors.orange : Colors.green,
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.sm),
                IconButton(
                  onPressed: () => _deleteMaterial(material),
                  icon: const Icon(Icons.delete, color: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(bool isPublished) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isPublished
            ? Colors.green.withValues(alpha: 0.2)
            : Colors.grey.withValues(alpha: 0.2),
        borderRadius: AppSpacing.roundedSm,
      ),
      child: Text(
        isPublished ? 'Published' : 'Draft',
        style: TextStyle(
          fontSize: AppTypography.labelSmall,
          color: isPublished ? Colors.green[700] : AppColors.textPrimary,
          fontWeight: AppTypography.bold,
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
          Text(
            label,
            style: TextStyle(fontSize: AppTypography.labelMedium, color: AppColors.textPrimary),
          ),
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

  Future<void> _showAddMaterialDialog() async {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    String selectedCategory = 'Programming';
    bool publishImmediately = false;
    File? selectedFile;
    String? fileName;
    bool isUploading = false;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Material'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title *',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: AppSpacing.md),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(
                    labelText: 'Description *',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories
                      .where((c) => c != 'all')
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (value) {
                    setState(() => selectedCategory = value!);
                  },
                ),
                SizedBox(height: AppSpacing.md),
                // File Upload Section
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: AppSpacing.roundedSm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.picture_as_pdf, color: Colors.red),
                          SizedBox(width: AppSpacing.sm),
                          const Text(
                            'PDF/Ebook File *',
                            style: TextStyle(fontWeight: AppTypography.bold),
                          ),
                        ],
                      ),
                      SizedBox(height: AppSpacing.sm),
                      if (fileName != null)
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle,
                                  color: Colors.green, size: 20),
                              SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  fileName!,
                                  style: const TextStyle(fontSize: AppTypography.labelMedium),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () {
                                  setState(() {
                                    selectedFile = null;
                                    fileName = null;
                                  });
                                },
                              ),
                            ],
                          ),
                        )
                      else
                        ElevatedButton.icon(
                          onPressed: isUploading
                              ? null
                              : () async {
                                  final result =
                                      await FilePicker.platform.pickFiles(
                                    type: FileType.custom,
                                    allowedExtensions: ['pdf'],
                                  );

                                  if (result != null) {
                                    final file =
                                        File(result.files.single.path!);
                                    final fileSize = await file.length();

                                    // Check file size (max 50MB)
                                    if (fileSize > 50 * 1024 * 1024) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'File too large. Max 50MB'),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                      return;
                                    }

                                    setState(() {
                                      selectedFile = file;
                                      fileName = result.files.single.name;
                                    });
                                  }
                                },
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Choose PDF File'),
                        ),
                      SizedBox(height: AppSpacing.xs),
                      const Text(
                        'Required: PDF only, max 50MB',
                        style: TextStyle(fontSize: AppTypography.labelSmall, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppSpacing.md),
                CheckboxListTile(
                  title: const Text('Publish immediately'),
                  value: publishImmediately,
                  onChanged: (value) {
                    setState(() => publishImmediately = value!);
                  },
                ),
                if (isUploading)
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: AppSpacing.sm),
                        Text('Uploading file...'),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed:
                  isUploading ? null : () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isUploading
                  ? null
                  : () async {
                      // Validation
                      if (titleController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter title')),
                        );
                        return;
                      }
                      if (descController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Please enter description')),
                        );
                        return;
                      }
                      if (selectedFile == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please select a PDF file'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      setState(() => isUploading = true);

                      try {
                        final currentUser = FirebaseAuth.instance.currentUser;
                        if (currentUser == null) return;

                        // Upload file to Firebase Storage
                        final storageRef = FirebaseStorage.instance
                            .ref()
                            .child('materials')
                            .child(
                                '${DateTime.now().millisecondsSinceEpoch}_$fileName');

                        final uploadTask = storageRef.putFile(selectedFile!);
                        final snapshot = await uploadTask;
                        final downloadUrl = await snapshot.ref.getDownloadURL();

                        // Create material with file URL
                        await _materialService.createMaterial(
                          title: titleController.text.trim(),
                          description: descController.text.trim(),
                          category: selectedCategory,
                          fileUrl: downloadUrl,
                          fileType: 'pdf',
                          createdBy: currentUser.uid,
                          createdByName: currentUser.displayName ?? 'Admin',
                          isPublished: publishImmediately,
                        );

                        if (context.mounted) {
                          Navigator.pop(context, true);
                        }
                      } catch (e) {
                        setState(() => isUploading = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error uploading: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Material created successfully')),
      );
    }
  }

  Future<void> _editMaterial(MaterialModel material) async {
    final titleController = TextEditingController(text: material.title);
    final descController = TextEditingController(text: material.description);
    String selectedCategory = material.category;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Edit Material'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: AppSpacing.md),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories
                      .where((c) => c != 'all')
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (value) {
                    setState(() => selectedCategory = value!);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      try {
        await _materialService.updateMaterial(material.id, {
          'title': titleController.text,
          'description': descController.text,
          'category': selectedCategory,
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Material updated successfully')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  Future<void> _togglePublish(MaterialModel material) async {
    try {
      if (material.isPublished) {
        await _materialService.unpublishMaterial(material.id);
      } else {
        await _materialService.publishMaterial(material.id);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              material.isPublished
                  ? 'Material unpublished'
                  : 'Material published',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _deleteMaterial(MaterialModel material) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Material'),
        content: Text(
          'Are you sure you want to delete "${material.title}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _materialService.deleteMaterial(material.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Material deleted')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }
}
