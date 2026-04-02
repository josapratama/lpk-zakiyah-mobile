import 'package:flutter/material.dart';
import '../../../../core/models/curriculum_model.dart';
import '../../../../core/models/material_model.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/services/services_exports.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class CreateCurriculumPage extends StatefulWidget {
  final String classId;

  const CreateCurriculumPage({super.key, required this.classId});

  @override
  State<CreateCurriculumPage> createState() => _CreateCurriculumPageState();
}

class _CreateCurriculumPageState extends State<CreateCurriculumPage> {
  final _formKey = GlobalKey<FormState>();
  final _curriculumService = CurriculumService();
  final _materialService = MaterialService();
  final _userService = UserService();

  final _orderController = TextEditingController(text: '1');

  String? _selectedMaterialId;
  String? _selectedMaterialTitle;
  String? _selectedInstructorId;
  String? _selectedInstructorName;
  final List<int> _selectedDays = [];

  List<MaterialModel> _materials = [];
  List<UserModel> _instructors = [];
  bool _isLoading = false;
  bool _isLoadingData = true;

  final List<Map<String, dynamic>> _days = [
    {'value': 1, 'label': 'Senin'},
    {'value': 2, 'label': 'Selasa'},
    {'value': 3, 'label': 'Rabu'},
    {'value': 4, 'label': 'Kamis'},
    {'value': 5, 'label': 'Jumat'},
    {'value': 6, 'label': 'Sabtu'},
    {'value': 7, 'label': 'Minggu'},
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // Load materials
      final materials = await _materialService.getAllMaterials().first;

      // Load instructors (approved users with role 'instructor')
      final users = await _userService.getAllUsers();
      final instructors = users
          .where((u) => u.status == 'approved' && u.role == 'instructor')
          .toList();

      setState(() {
        _materials = materials;
        _instructors = instructors;
        _isLoadingData = false;
      });
    } catch (e) {
      setState(() => _isLoadingData = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _orderController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Curriculum'),
        backgroundColor: AppColors.primary,
      ),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  // Info Card
                  Card(
                    color: Colors.blue[50],
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          Icon(Icons.info, color: Colors.blue[700], size: 20),
                          SizedBox(width: AppSpacing.sm),
                          const Expanded(
                            child: Text(
                              'Pilih Material, Instructor, dan Hari untuk materi ini',
                              style: TextStyle(fontSize: AppTypography.bodySmall),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),

                  // Order
                  TextFormField(
                    controller: _orderController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Order',
                      hintText: 'Urutan materi (1, 2, 3, ...)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.numbers),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter order';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Please enter valid number';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: AppSpacing.lg),

                  // Material Selection
                  DropdownButtonFormField<String>(
                    value: _selectedMaterialId,
                    decoration: const InputDecoration(
                      labelText: 'Material *',
                      hintText: 'Pilih material',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.book),
                    ),
                    items: _materials.isEmpty
                        ? [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('No materials available'),
                            )
                          ]
                        : _materials.map((material) {
                            return DropdownMenuItem(
                              value: material.id,
                              child: Text(material.title),
                            );
                          }).toList(),
                    onChanged: _materials.isEmpty
                        ? null
                        : (value) {
                            setState(() {
                              _selectedMaterialId = value;
                              _selectedMaterialTitle = value == null
                                  ? null
                                  : _materials
                                      .firstWhere((m) => m.id == value)
                                      .title;
                            });
                          },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a material';
                      }
                      return null;
                    },
                  ),
                  if (_materials.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Belum ada material. Buat material dulu.',
                        style:
                            TextStyle(color: Colors.orange[700], fontSize: AppTypography.labelMedium),
                      ),
                    ),
                  SizedBox(height: AppSpacing.lg),

                  // Instructor Selection
                  DropdownButtonFormField<String>(
                    value: _selectedInstructorId,
                    decoration: const InputDecoration(
                      labelText: 'Instructor *',
                      hintText: 'Pilih instructor',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    items: _instructors.isEmpty
                        ? [
                            const DropdownMenuItem(
                              value: null,
                              child: Text('No instructors available'),
                            )
                          ]
                        : _instructors.map((user) {
                            return DropdownMenuItem(
                              value: user.id,
                              child: Text(user.displayName),
                            );
                          }).toList(),
                    onChanged: _instructors.isEmpty
                        ? null
                        : (value) {
                            setState(() {
                              _selectedInstructorId = value;
                              _selectedInstructorName = value == null
                                  ? null
                                  : _instructors
                                      .firstWhere((u) => u.id == value)
                                      .displayName;
                            });
                          },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select an instructor';
                      }
                      return null;
                    },
                  ),
                  if (_instructors.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Belum ada instructor. Approve user dengan role instructor dulu.',
                        style:
                            TextStyle(color: Colors.orange[700], fontSize: AppTypography.labelMedium),
                      ),
                    ),
                  SizedBox(height: AppSpacing.lg),

                  // Day Selection
                  const Text(
                    'Schedule Days *',
                    style: TextStyle(fontSize: AppTypography.titleLarge, fontWeight: AppTypography.bold),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _days.map((day) {
                      final isSelected = _selectedDays.contains(day['value']);
                      return FilterChip(
                        label: Text(day['label']),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedDays.add(day['value']);
                              _selectedDays.sort();
                            } else {
                              _selectedDays.remove(day['value']);
                            }
                          });
                        },
                        selectedColor: AppColors.primary,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                      );
                    }).toList(),
                  ),
                  if (_selectedDays.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        'Please select at least one day',
                        style: TextStyle(color: Colors.red, fontSize: AppTypography.labelMedium),
                      ),
                    ),
                  SizedBox(height: AppSpacing.xxl),

                  // Submit Button
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: (_isLoading ||
                              _materials.isEmpty ||
                              _instructors.isEmpty)
                          ? null
                          : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: AppColors.cardBackground)
                          : const Text('Add Curriculum'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one day')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final curriculum = CurriculumModel(
        id: '',
        classId: widget.classId,
        materialId: _selectedMaterialId!,
        materialTitle: _selectedMaterialTitle!,
        instructorId: _selectedInstructorId!,
        instructorName: _selectedInstructorName!,
        scheduleId:
            _selectedDays.join(','), // Store days as comma-separated string
        order: int.parse(_orderController.text),
        status: 'active',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _curriculumService.createCurriculum(curriculum);

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Curriculum added successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
