import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../../core/services/services_exports.dart';
import '../../../core/models/schedule_model.dart';
import 'schedule_detail_page.dart';

class UserSchedulesPage extends StatefulWidget {
  const UserSchedulesPage({super.key});

  @override
  State<UserSchedulesPage> createState() => _UserSchedulesPageState();
}

class _UserSchedulesPageState extends State<UserSchedulesPage> {
  final _scheduleService = ScheduleService();
  String _selectedFilter = 'upcoming';
  String _searchQuery = '';

  final List<String> _filters = ['upcoming', 'today', 'this_week', 'all'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Schedules'),
        backgroundColor: const Color(0xFF4CAF50),
      ),
      body: Column(
        children: [
          // Search and Filter
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search schedules...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value.toLowerCase());
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filters.map((filter) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(_getFilterLabel(filter)),
                          selected: _selectedFilter == filter,
                          onSelected: (selected) {
                            setState(() => _selectedFilter = filter);
                          },
                          selectedColor: const Color(0xFF4CAF50),
                          labelStyle: TextStyle(
                            color: _selectedFilter == filter
                                ? Colors.white
                                : Colors.black87,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          // Schedules List
          Expanded(
            child: StreamBuilder<List<ScheduleModel>>(
              stream: _getScheduleStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                var schedules = snapshot.data ?? [];

                // Apply search
                if (_searchQuery.isNotEmpty) {
                  schedules = schedules.where((s) {
                    return s.title.toLowerCase().contains(_searchQuery) ||
                        s.instructor.toLowerCase().contains(_searchQuery);
                  }).toList();
                }

                // Sort by date
                schedules.sort((a, b) => a.date.compareTo(b.date));

                if (schedules.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.calendar_today_outlined,
                            size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text('No schedules found',
                            style: TextStyle(
                                fontSize: 18, color: Colors.grey[600])),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: schedules.length,
                  itemBuilder: (context, index) {
                    final schedule = schedules[index];
                    return _buildScheduleCard(schedule);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Stream<List<ScheduleModel>> _getScheduleStream() {
    switch (_selectedFilter) {
      case 'today':
        return _scheduleService.getTodaySchedules();
      case 'this_week':
        return _scheduleService.getThisWeekSchedules();
      case 'upcoming':
        return _scheduleService.getUpcomingSchedules();
      default:
        return _scheduleService.getAllSchedules();
    }
  }

  String _getFilterLabel(String filter) {
    switch (filter) {
      case 'upcoming':
        return 'Upcoming';
      case 'today':
        return 'Today';
      case 'this_week':
        return 'This Week';
      case 'all':
        return 'All';
      default:
        return filter;
    }
  }

  Widget _buildScheduleCard(ScheduleModel schedule) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final isEnrolled =
        currentUserId != null && schedule.participants.contains(currentUserId);
    final isFull = schedule.participants.length >= schedule.maxParticipants;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ScheduleDetailPage(schedule: schedule),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getStatusColor(schedule.status).withAlpha(25),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getTypeIcon(schedule.type),
                      color: _getStatusColor(schedule.status),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(schedule.title,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                        Text(schedule.instructor,
                            style: TextStyle(
                                fontSize: 14, color: Colors.grey[600])),
                      ],
                    ),
                  ),
                  _buildStatusBadge(schedule.status),
                ],
              ),
              const SizedBox(height: 12),
              Text(schedule.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey[700])),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildInfoChip(Icons.calendar_today,
                      DateFormat('dd MMM yyyy').format(schedule.date)),
                  const SizedBox(width: 8),
                  _buildInfoChip(Icons.access_time,
                      '${schedule.startTime} - ${schedule.endTime}'),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildInfoChip(Icons.location_on, schedule.location),
                  const SizedBox(width: 8),
                  _buildInfoChip(Icons.people,
                      '${schedule.participants.length}/${schedule.maxParticipants}'),
                ],
              ),
              if (isEnrolled) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle,
                          color: Colors.green, size: 16),
                      const SizedBox(width: 8),
                      const Text('You are enrolled',
                          style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
              if (!isEnrolled && isFull) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.orange.withAlpha(25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.info, color: Colors.orange, size: 16),
                      const SizedBox(width: 8),
                      const Text('Class is full',
                          style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withAlpha(50),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
            fontSize: 11,
            color: _getStatusColor(status),
            fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.grey[700]),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[700])),
        ],
      ),
    );
  }

  IconData _getTypeIcon(String type) {
    return type == 'online' ? Icons.videocam : Icons.room;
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
}
