import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../core/services/user_management_service.dart';
import '../../../core/services/attendance_service.dart';
import '../../../core/services/schedule_service.dart';
import '../../../core/services/auth_service.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  final _userManagementService = UserManagementService();
  final _attendanceService = AttendanceService();
  final _scheduleService = ScheduleService();
  final _authService = AuthService();

  Map<String, int> _userStats = {};
  int _todayAttendance = 0;
  int _activeSchedules = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    try {
      // Load user statistics
      final userStats = await _userManagementService.getUserStatistics();

      // Load today's attendance (get first value from stream)
      final attendanceList =
          await _attendanceService.getTodayAttendance().first;

      // Load schedule statistics
      final scheduleStats = await _scheduleService.getScheduleStatistics();

      // Count active schedules (upcoming + scheduled)
      final upcomingCount = scheduleStats['upcoming'] ?? 0;
      final scheduledCount = scheduleStats['scheduled'] ?? 0;
      final activeSchedules = upcomingCount + scheduledCount;

      setState(() {
        _userStats = userStats;
        _todayAttendance = attendanceList.length;
        _activeSchedules = activeSchedules;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memuat statistik: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: Colors.deepPurple,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _isLoading = true);
              _loadStatistics();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _authService.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadStatistics,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Section
                    _buildWelcomeSection(),
                    const SizedBox(height: 24),

                    // Statistics Cards
                    _buildStatisticsSection(),
                    const SizedBox(height: 24),

                    // Quick Actions
                    const Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildQuickActions(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildWelcomeSection() {
    final user = FirebaseAuth.instance.currentUser;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.deepPurple, Colors.purpleAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Text(
              user?.displayName?.substring(0, 1).toUpperCase() ?? 'A',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome back,',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                Text(
                  user?.displayName ?? 'Admin',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsSection() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.7,
      children: [
        _buildStatCard(
          'Total Users',
          '${_userStats['total'] ?? 0}',
          Icons.people,
          Colors.blue,
        ),
        _buildStatCard(
          'Pending Approvals',
          '${_userStats['pending'] ?? 0}',
          Icons.pending_actions,
          Colors.orange,
          badge: _userStats['pending'] ?? 0,
        ),
        _buildStatCard(
          'Today\'s Attendance',
          '$_todayAttendance',
          Icons.check_circle,
          Colors.green,
        ),
        _buildStatCard(
          'Active Schedules',
          '$_activeSchedules',
          Icons.calendar_today,
          Colors.purple,
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color, {
    int? badge,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              if (badge != null && badge > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$badge',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[600],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        _buildActionCard(
          'Pending Registrations',
          Icons.person_add,
          Colors.orange,
          () => Navigator.pushNamed(context, '/admin/users'),
        ),
        _buildActionCard(
          'Generate QR Code',
          Icons.qr_code,
          Colors.blue,
          () => Navigator.pushNamed(context, '/admin-qr-generator'),
        ),
        _buildActionCard(
          'Manage Classes',
          Icons.class_,
          Colors.deepPurple,
          () => Navigator.pushNamed(context, '/admin/classes'),
        ),
        _buildActionCard(
          'Manage Rooms',
          Icons.meeting_room,
          Colors.teal,
          () => Navigator.pushNamed(context, '/admin/rooms'),
        ),
        _buildActionCard(
          'Recurring Schedules',
          Icons.repeat,
          Colors.indigo,
          () => Navigator.pushNamed(context, '/admin/recurring-schedules'),
        ),
        _buildActionCard(
          'Manage Materials',
          Icons.book,
          Colors.green,
          () => Navigator.pushNamed(context, '/admin/materials'),
        ),
        _buildActionCard(
          'One-Time Events',
          Icons.calendar_month,
          Colors.purple,
          () => Navigator.pushNamed(context, '/admin/schedules'),
        ),
        _buildActionCard(
          'News Management',
          Icons.newspaper,
          Colors.cyan,
          () => Navigator.pushNamed(context, '/admin/news'),
        ),
        _buildActionCard(
          'View Attendance',
          Icons.fact_check,
          Colors.pink,
          () => Navigator.pushNamed(context, '/admin/attendance'),
        ),
      ],
    );
  }

  Widget _buildActionCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.deepPurple, Colors.purpleAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.admin_panel_settings,
                      size: 35, color: Colors.deepPurple),
                ),
                const SizedBox(height: 10),
                Text(
                  FirebaseAuth.instance.currentUser?.displayName ?? 'Admin',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  FirebaseAuth.instance.currentUser?.email ?? '',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('User Management'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/users');
            },
          ),
          ListTile(
            leading: const Icon(Icons.class_),
            title: const Text('Class Management'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/classes');
            },
          ),
          ListTile(
            leading: const Icon(Icons.meeting_room),
            title: const Text('Room Management'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/rooms');
            },
          ),
          ListTile(
            leading: const Icon(Icons.repeat),
            title: const Text('Recurring Schedules'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/recurring-schedules');
            },
          ),
          ListTile(
            leading: const Icon(Icons.book),
            title: const Text('Material Management'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/materials');
            },
          ),
          ListTile(
            leading: const Icon(Icons.calendar_month),
            title: const Text('One-Time Events'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/schedules');
            },
          ),
          ListTile(
            leading: const Icon(Icons.newspaper),
            title: const Text('News Management'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/news');
            },
          ),
          ListTile(
            leading: const Icon(Icons.fact_check),
            title: const Text('Attendance Reports'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin/attendance');
            },
          ),
          ListTile(
            leading: const Icon(Icons.qr_code),
            title: const Text('QR Code Generator'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin-qr-generator');
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin-settings');
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () async {
              await _authService.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
