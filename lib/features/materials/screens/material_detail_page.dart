import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/models/material_model.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class MaterialDetailPage extends StatefulWidget {
  final MaterialModel material;

  const MaterialDetailPage({super.key, required this.material});

  @override
  State<MaterialDetailPage> createState() => _MaterialDetailPageState();
}

class _MaterialDetailPageState extends State<MaterialDetailPage> {
  final _materialService = MaterialService();
  bool _hasIncrementedView = false;

  @override
  void initState() {
    super.initState();
    // Increment view count once when page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasIncrementedView) {
        _materialService.incrementViewCount(widget.material.id);
        _hasIncrementedView = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Material Details'),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.xxl),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.primary, Colors.green[700]!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(50),
                      borderRadius: AppSpacing.roundedMd,
                    ),
                    child: Icon(
                      _getFileTypeIcon(widget.material.fileType),
                      size: AppSpacing.iconXxl,
                      color: AppColors.cardBackground,
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  Text(
                    widget.material.title,
                    style: const TextStyle(
                      fontSize: AppTypography.displaySmall,
                      fontWeight: AppTypography.bold,
                      color: AppColors.cardBackground,
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(50),
                      borderRadius: AppSpacing.roundedFull,
                    ),
                    child: Text(
                      widget.material.category,
                      style: const TextStyle(color: AppColors.cardBackground, fontSize: AppTypography.titleSmall),
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Stats Row
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          Icons.visibility,
                          '${widget.material.viewCount}',
                          'Views',
                          Colors.blue,
                        ),
                      ),
                      SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _buildStatCard(
                          Icons.download,
                          '${widget.material.downloadCount}',
                          'Downloads',
                          Colors.green,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xxl),
                  // Description
                  const Text(
                    'Description',
                    style: TextStyle(fontSize: AppTypography.headlineSmall, fontWeight: AppTypography.bold),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    widget.material.description,
                    style: TextStyle(
                        fontSize: AppTypography.titleLarge, color: AppColors.textPrimary, height: 1.5),
                  ),
                  SizedBox(height: AppSpacing.xxl),
                  // Details
                  const Text(
                    'Details',
                    style: TextStyle(fontSize: AppTypography.headlineSmall, fontWeight: AppTypography.bold),
                  ),
                  SizedBox(height: AppSpacing.md),
                  _buildDetailRow(Icons.person, 'Created by',
                      widget.material.createdByName),
                  _buildDetailRow(
                    Icons.calendar_today,
                    'Added on',
                    DateFormat('dd MMMM yyyy')
                        .format(widget.material.createdAt),
                  ),
                  _buildDetailRow(
                    Icons.update,
                    'Last updated',
                    DateFormat('dd MMMM yyyy')
                        .format(widget.material.updatedAt),
                  ),
                  _buildDetailRow(
                    Icons.insert_drive_file,
                    'File type',
                    widget.material.fileType.toUpperCase(),
                  ),
                  SizedBox(height: AppSpacing.xxxl),
                  // Action Buttons
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _downloadMaterial,
                      icon: const Icon(Icons.download),
                      label: const Text('Download Material'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppSpacing.roundedMd,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: _viewMaterial,
                      icon: const Icon(Icons.visibility),
                      label: const Text('View Material'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppSpacing.roundedMd,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
      IconData icon, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: AppSpacing.roundedMd,
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          SizedBox(height: AppSpacing.sm),
          Text(
            value,
            style: TextStyle(
                fontSize: AppTypography.displaySmall, fontWeight: AppTypography.bold, color: color),
          ),
          Text(label, style: TextStyle(fontSize: AppTypography.titleSmall, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: AppSpacing.iconSm, color: AppColors.textSecondary),
          SizedBox(width: AppSpacing.md),
          Text(
            '$label: ',
            style: TextStyle(fontSize: AppTypography.titleSmall, color: AppColors.textSecondary),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: AppTypography.titleSmall, fontWeight: AppTypography.medium),
            ),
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

  Future<void> _downloadMaterial() async {
    try {
      // Increment download count
      await _materialService.incrementDownloadCount(widget.material.id);

      // Open URL
      final url = Uri.parse(widget.material.fileUrl);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Opening download...')),
          );
        }
      } else {
        throw 'Could not launch URL';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _viewMaterial() async {
    try {
      final url = Uri.parse(widget.material.fileUrl);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.inAppBrowserView);
      } else {
        throw 'Could not launch URL';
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
