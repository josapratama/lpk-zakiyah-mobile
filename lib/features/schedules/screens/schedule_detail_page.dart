import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/models/schedule_model.dart';
import 'package:lpkzkyh/core/constants/constants.dart';

class ScheduleDetailPage extends StatefulWidget {
  final ScheduleModel schedule;

  const ScheduleDetailPage({super.key, required this.schedule});

  @override
  State<ScheduleDetailPage> createState() => _ScheduleDetailPageState();
}

class _ScheduleDetailPageState extends State<ScheduleDetailPage> {
  final _scheduleService = ScheduleService();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final isEnrolled = currentUserId != null &&
        widget.schedule.participants.contains(currentUserId);
    final isFull =
        widget.schedule.participants.length >= widget.schedule.maxParticipants;
    final canEnroll =
        !isEnrolled && !isFull && widget.schedule.status == 'scheduled';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule Details'),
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
                      widget.schedule.type == 'online'
                          ? Icons.videocam
                          : Icons.room,
                      size: AppSpacing.iconXxl,
                      color: AppColors.cardBackground,
                    ),
                  ),
                  SizedBox(height: AppSpacing.lg),
                  Text(
                    widget.schedule.title,
                    style: const TextStyle(
                        fontSize: AppTypography.displaySmall,
                        fontWeight: AppTypography.bold,
                        color: AppColors.cardBackground),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(50),
                          borderRadius: AppSpacing.roundedFull,
                        ),
                        child: Text(
                          widget.schedule.type.toUpperCase(),
                          style: const TextStyle(
                              color: AppColors.cardBackground, fontSize: AppTypography.titleSmall),
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _getStatusColor(widget.schedule.status)
                              .withAlpha(100),
                          borderRadius: AppSpacing.roundedFull,
                        ),
                        child: Text(
                          widget.schedule.status.toUpperCase(),
                          style: const TextStyle(
                              color: AppColors.cardBackground,
                              fontSize: AppTypography.titleSmall,
                              fontWeight: AppTypography.bold),
                        ),
                      ),
                    ],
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
                  // Enrollment Status
                  if (isEnrolled)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: Colors.green.withAlpha(25),
                        borderRadius: AppSpacing.roundedMd,
                        border: Border.all(color: Colors.green),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle,
                              color: Colors.green, size: 24),
                          SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              'You are enrolled in this class',
                              style: TextStyle(
                                  color: Colors.green,
                                  fontSize: AppTypography.titleLarge,
                                  fontWeight: AppTypography.medium),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (isEnrolled) SizedBox(height: AppSpacing.lg),
                  // Stats Row
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          Icons.people,
                          '${widget.schedule.participants.length}/${widget.schedule.maxParticipants}',
                          'Participants',
                          Colors.blue,
                        ),
                      ),
                      SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _buildStatCard(
                          Icons.event_available,
                          widget.schedule.status == 'scheduled'
                              ? 'Open'
                              : 'Closed',
                          'Status',
                          _getStatusColor(widget.schedule.status),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.xxl),
                  // Description
                  const Text('Description',
                      style:
                          TextStyle(fontSize: AppTypography.headlineSmall, fontWeight: AppTypography.bold)),
                  SizedBox(height: AppSpacing.sm),
                  Text(
                    widget.schedule.description,
                    style: TextStyle(
                        fontSize: AppTypography.titleLarge, color: AppColors.textPrimary, height: 1.5),
                  ),
                  SizedBox(height: AppSpacing.xxl),
                  // Schedule Details
                  const Text('Schedule Details',
                      style:
                          TextStyle(fontSize: AppTypography.headlineSmall, fontWeight: AppTypography.bold)),
                  SizedBox(height: AppSpacing.md),
                  _buildDetailRow(
                      Icons.person, 'Instructor', widget.schedule.instructor),
                  _buildDetailRow(
                    Icons.calendar_today,
                    'Date',
                    DateFormat('EEEE, dd MMMM yyyy')
                        .format(widget.schedule.date),
                  ),
                  _buildDetailRow(Icons.access_time, 'Time',
                      '${widget.schedule.startTime} - ${widget.schedule.endTime}'),
                  _buildDetailRow(
                      Icons.location_on, 'Location', widget.schedule.location),
                  if (widget.schedule.type == 'online' &&
                      widget.schedule.meetingLink != null)
                    _buildDetailRow(Icons.link, 'Meeting Link',
                        widget.schedule.meetingLink!,
                        isLink: true),
                  SizedBox(height: AppSpacing.xxxl),
                  // Action Buttons
                  if (canEnroll)
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _enrollInSchedule,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    color: AppColors.cardBackground, strokeWidth: 2),
                              )
                            : const Icon(Icons.add_circle),
                        label: Text(_isLoading
                            ? 'Enrolling...'
                            : 'Enroll in This Class'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: AppSpacing.roundedMd),
                        ),
                      ),
                    ),
                  if (isEnrolled && widget.schedule.status == 'scheduled')
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : _unenrollFromSchedule,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.remove_circle),
                        label: Text(_isLoading
                            ? 'Unenrolling...'
                            : 'Unenroll from This Class'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(
                              borderRadius: AppSpacing.roundedMd),
                        ),
                      ),
                    ),
                  if (isEnrolled &&
                      widget.schedule.type == 'online' &&
                      widget.schedule.meetingLink != null) ...[
                    SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _joinMeeting,
                        icon: const Icon(Icons.videocam),
                        label: const Text('Join Meeting'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: AppSpacing.roundedMd),
                        ),
                      ),
                    ),
                  ],
                  if (isFull && !isEnrolled)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: Colors.orange.withAlpha(25),
                        borderRadius: AppSpacing.roundedMd,
                        border: Border.all(color: Colors.orange),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info, color: Colors.orange, size: 24),
                          SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Text(
                              'This class is full',
                              style: TextStyle(
                                  color: Colors.orange,
                                  fontSize: AppTypography.titleLarge,
                                  fontWeight: AppTypography.medium),
                            ),
                          ),
                        ],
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
          Text(value,
              style: TextStyle(
                  fontSize: AppTypography.headlineMedium, fontWeight: AppTypography.bold, color: color)),
          Text(label, style: TextStyle(fontSize: AppTypography.titleSmall, color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value,
      {bool isLink = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: AppSpacing.iconSm, color: AppColors.textSecondary),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(fontSize: AppTypography.titleSmall, color: AppColors.textSecondary)),
                SizedBox(height: AppSpacing.xs),
                isLink
                    ? InkWell(
                        onTap: () => _openLink(value),
                        child: Text(
                          value,
                          style: const TextStyle(
                            fontSize: AppTypography.titleSmall,
                            fontWeight: AppTypography.medium,
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      )
                    : Text(value,
                        style: const TextStyle(
                            fontSize: AppTypography.titleSmall, fontWeight: AppTypography.medium)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'scheduled':
        return Colors.blue;
      case 'ongoing':
        return Colors.green;
      case 'completed':
        return Colors.grey;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Future<void> _enrollInSchedule() async {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) return;

    setState(() => _isLoading = true);

    try {
      await _scheduleService.addParticipant(widget.schedule.id, currentUserId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Successfully enrolled in class')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _unenrollFromSchedule() async {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    if (currentUserId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unenroll from Class'),
        content:
            const Text('Are you sure you want to unenroll from this class?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Unenroll'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);

    try {
      await _scheduleService.removeParticipant(
          widget.schedule.id, currentUserId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Successfully unenrolled from class')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _joinMeeting() async {
    if (widget.schedule.meetingLink == null) return;
    await _openLink(widget.schedule.meetingLink!);
  }

  Future<void> _openLink(String urlString) async {
    try {
      final url = Uri.parse(urlString);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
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
