import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/models/schedule_model.dart';
import '../../../../core/models/event_attendance_model.dart';
import '../../../../core/services/services_exports.dart';

class EventAttendanceListPage extends StatefulWidget {
  final ScheduleModel schedule;

  const EventAttendanceListPage({super.key, required this.schedule});

  @override
  State<EventAttendanceListPage> createState() =>
      _EventAttendanceListPageState();
}

class _EventAttendanceListPageState extends State<EventAttendanceListPage> {
  final _attendanceService = EventAttendanceService();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Attendances'),
        backgroundColor: const Color.fromARGB(255, 130, 160, 130),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: _exportAttendances,
            tooltip: 'Export for Certificates',
          ),
        ],
      ),
      body: Column(
        children: [
          // Event Info
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.green[50],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.schedule.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('EEEE, dd MMMM yyyy').format(widget.schedule.date),
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ],
            ),
          ),

          // Search
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by name or email...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value.toLowerCase());
              },
            ),
          ),

          // Attendances List
          Expanded(
            child: StreamBuilder<List<EventAttendanceModel>>(
              stream:
                  _attendanceService.getScheduleAttendances(widget.schedule.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                var attendances = snapshot.data ?? [];

                // Apply search
                if (_searchQuery.isNotEmpty) {
                  attendances = attendances.where((a) {
                    return a.fullName.toLowerCase().contains(_searchQuery) ||
                        a.email.toLowerCase().contains(_searchQuery) ||
                        a.schoolOrigin.toLowerCase().contains(_searchQuery);
                  }).toList();
                }

                if (attendances.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline,
                            size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isEmpty
                              ? 'Belum ada peserta yang absen'
                              : 'Tidak ada hasil pencarian',
                          style:
                              TextStyle(fontSize: 16, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    // Count
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          const Icon(Icons.people,
                              color: Color.fromARGB(255, 130, 160, 130)),
                          const SizedBox(width: 8),
                          Text(
                            '${attendances.length} Peserta Hadir',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: attendances.length,
                        itemBuilder: (context, index) {
                          final attendance = attendances[index];
                          return _buildAttendanceCard(attendance);
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceCard(EventAttendanceModel attendance) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: const Color.fromARGB(255, 130, 160, 130),
          child: Text(
            attendance.fullName[0].toUpperCase(),
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(
          attendance.fullName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(attendance.email),
            Text(
              'Hadir: ${DateFormat('HH:mm, dd MMM').format(attendance.attendedAt)}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Email', attendance.email),
                _buildDetailRow('No. Telepon', attendance.phoneNumber),
                _buildDetailRow('Alamat', attendance.address),
                _buildDetailRow('Asal Sekolah', attendance.schoolOrigin),
                _buildDetailRow(
                  'Tempat, Tanggal Lahir',
                  '${attendance.birthPlace}, ${DateFormat('dd MMMM yyyy').format(attendance.birthDate)}',
                ),
                _buildDetailRow(
                  'Waktu Absen',
                  DateFormat('HH:mm:ss, dd MMMM yyyy')
                      .format(attendance.attendedAt),
                ),
                if (attendance.notes != null && attendance.notes!.isNotEmpty)
                  _buildDetailRow('Catatan', attendance.notes!),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      attendance.certificateEligible
                          ? Icons.check_circle
                          : Icons.cancel,
                      color: attendance.certificateEligible
                          ? Colors.green
                          : Colors.red,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      attendance.certificateEligible
                          ? 'Eligible for Certificate'
                          : 'Not Eligible for Certificate',
                      style: TextStyle(
                        color: attendance.certificateEligible
                            ? Colors.green
                            : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () => _deleteAttendance(attendance),
                      icon: const Icon(Icons.delete, color: Colors.red),
                      label: const Text(
                        'Delete',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAttendance(EventAttendanceModel attendance) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Attendance'),
        content: Text(
            'Are you sure you want to delete attendance for ${attendance.fullName}?'),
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
        await _attendanceService.deleteAttendance(attendance.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Attendance deleted')),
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

  Future<void> _exportAttendances() async {
    try {
      final attendances =
          await _attendanceService.exportAttendances(widget.schedule.id);

      if (attendances.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No attendances to export'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      // Show export dialog
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Export Attendances'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total: ${attendances.length} peserta'),
                const SizedBox(height: 8),
                const Text(
                  'Data siap untuk pembuatan sertifikat.',
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  // TODO: Implement actual export (CSV, Excel, etc.)
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Export feature coming soon'),
                    ),
                  );
                },
                child: const Text('Export CSV'),
              ),
            ],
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
}
