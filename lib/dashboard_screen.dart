import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'auth_service.dart';
import 'task_service.dart';
import 'task_model.dart';
import 'dialogs/task_creation_dialog.dart';
import 'navigation/app_routes.dart';
import 'services/notification_service.dart';
import 'screens/settings_screen.dart';
import 'screens/smart_planner_screen.dart';
import 'screens/profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  final int initialTab;

  const DashboardScreen({this.initialTab = 0, Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AuthService _authService = AuthService();
  final TaskService _taskService = TaskService();
  int _selectedIndex = 0;
  late UserProfile _userProfile;

  @override
  void initState() {
    super.initState();
    _userProfile = _authService.currentUser!;
    _selectedIndex = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text('LifeSync'),
        backgroundColor: Color(0xFF1976D2),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHomeTab(),
          _buildTasksTab(),
          _buildSmartPlannerTab(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: (int index) {
          setState(() => _selectedIndex = index);
        },
        selectedIndex: _selectedIndex,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.task_alt),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome),
            label: 'Smart Planner',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    final now = DateTime.now();
    final pendingTasks = _taskService.getPendingTasks(_userProfile.uid);
    final completedTasks = _taskService.getCompletedTasks(_userProfile.uid);
    final completionPercentage =
        _taskService.getCompletionPercentage(_userProfile.uid);
    final hoursToday = _taskService.getTotalHoursToday(_userProfile.uid);

    return SingleChildScrollView(
      child: Column(
        children: [
          // GREETING SECTION
          Container(
            margin: EdgeInsets.all(16),
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1976D2), Color(0xFF00BCD4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_getGreeting()}, ${_userProfile.displayName}! 👋',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  DateFormat('EEEE, dd MMMM').format(now),
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                SizedBox(height: 12),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '😊 Happy',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),

          // STATS SECTION
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildStatCard(
                  title: 'Pending',
                  value: '${pendingTasks.length}',
                  icon: Icons.pending_actions,
                  color: Colors.orange,
                ),
                SizedBox(width: 12),
                _buildStatCard(
                  title: 'Completed',
                  value: '${completedTasks.length}',
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
                SizedBox(width: 12),
                _buildStatCard(
                  title: 'Completion',
                  value: '$completionPercentage%',
                  icon: Icons.trending_up,
                  color: Color(0xFF1976D2),
                ),
              ],
            ),
          ),

          SizedBox(height: 16),

          // DATA VISUALIZATION (ADVANCED FEATURE)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: _buildTaskCompletionChart(
                pendingTasks.length, completedTasks.length),
          ),

          SizedBox(height: 16),

          // PROGRESS SECTION
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today\'s Progress',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: completionPercentage / 100,
                        minHeight: 12,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation(
                          Color(0xFF1976D2),
                        ),
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Hours today: $hoursToday h',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        Text(
                          '$completionPercentage% complete',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1976D2),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          SizedBox(height: 16),

          // NOTIFICATION CONTROLS
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notifications',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _sendImmediateNotification,
                            child: Text('Send Now'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF1976D2),
                              minimumSize: Size(double.infinity, 44),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _scheduleTestNotification,
                            child: Text('Schedule +15s'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF00BCD4),
                              minimumSize: Size(double.infinity, 44),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Tap the notification to open your Tasks tab.',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SizedBox(height: 16),

          // UPCOMING TASKS
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Upcoming Tasks',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 12),
                if (pendingTasks.isEmpty)
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.assignment_turned_in,
                              size: 48,
                              color: Colors.grey[300],
                            ),
                            SizedBox(height: 12),
                            Text(
                              'No pending tasks!\nYou\'re all caught up 🎉',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  ...pendingTasks.take(3).map((task) {
                    return Card(
                      elevation: 1,
                      margin: EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        title: Text(
                          task.title,
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Due: ${DateFormat('MMM dd').format(task.deadline)}',
                        ),
                        trailing: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getPriorityColor(task.priority)
                                .withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            task.priority
                                .toString()
                                .split('.')
                                .last
                                .toUpperCase(),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _getPriorityColor(task.priority),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
              ],
            ),
          ),

          SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildTasksTab() {
    return StreamBuilder<List<Task>>(
      stream: _taskService.tasksStream,
      builder: (context, snapshot) {
        final allTasks = snapshot.data ?? [];
        final pendingTasks =
            allTasks.where((task) => task.status == 0).toList();
        final completedTasks =
            allTasks.where((task) => task.status == 2).toList();

        return SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                // ADD NEW TASK BUTTON
                ElevatedButton.icon(
                  onPressed: () => _showCreateTaskDialog(),
                  icon: Icon(Icons.add),
                  label: Text('Add New Task'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF1976D2),
                    minimumSize: Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // PENDING TASKS
                if (pendingTasks.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '📌 Pending Tasks (${pendingTasks.length})',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      ...pendingTasks.map((task) {
                        return Card(
                          elevation: 2,
                          margin: EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            leading: Checkbox(
                              value: false,
                              onChanged: (value) {
                                _taskService.toggleTaskCompletion(
                                  _userProfile.uid,
                                  task.id ?? 0,
                                );
                              },
                            ),
                            title: Text(
                              task.title,
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${task.estimatedHours.toInt()}h • Due: ${DateFormat('MMM dd').format(task.deadline)}',
                            ),
                            trailing: PopupMenuButton(
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  child: Text('Edit'),
                                  onTap: () => _showEditTaskDialog(task),
                                ),
                                PopupMenuItem(
                                  child: Text('Delete',
                                      style: TextStyle(color: Colors.red)),
                                  onTap: () => _deleteTask(task.id ?? 0),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                      SizedBox(height: 20),
                    ],
                  ),

                // COMPLETED TASKS
                if (completedTasks.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '✅ Completed Tasks (${completedTasks.length})',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 12),
                      ...completedTasks.map((task) {
                        return Card(
                          elevation: 1,
                          margin: EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          color: Colors.grey[50],
                          child: ListTile(
                            leading: Checkbox(
                              value: true,
                              onChanged: (value) {
                                _taskService.toggleTaskCompletion(
                                  _userProfile.uid,
                                  task.id ?? 0,
                                );
                              },
                            ),
                            title: Text(
                              task.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.lineThrough,
                                color: Colors.grey[600],
                              ),
                            ),
                            trailing: IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteTask(task.id ?? 0),
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ),

                // EMPTY STATE
                if (allTasks.isEmpty)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Column(
                        children: [
                          Icon(
                            Icons.inbox,
                            size: 64,
                            color: Colors.grey[300],
                          ),
                          SizedBox(height: 16),
                          Text(
                            'No tasks yet!\nCreate one to get started.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSmartPlannerTab() {
    return SmartPlannerScreen();
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(icon, size: 32, color: color),
              SizedBox(height: 8),
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTaskCompletionChart(int pendingCount, int completedCount) {
    final total = (pendingCount + completedCount).clamp(1, 9999);
    final pendingPercent = (pendingCount / total) * 100;
    final completedPercent = (completedCount / total) * 100;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Task Completion Breakdown',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            SizedBox(
              height: 180,
              child: CustomPaint(
                painter: _TaskPieChartPainter(
                  pendingCount: pendingCount,
                  completedCount: completedCount,
                ),
                child: Center(
                  child: Text(
                    '${completedPercent.toStringAsFixed(0)}% done',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1976D2),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                _legendDot(Colors.green, 'Completed: $completedCount'),
                SizedBox(width: 16),
                _legendDot(Colors.orange, 'Pending: $pendingCount'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: 6),
        Text(label, style: TextStyle(color: Colors.grey[700])),
      ],
    );
  }

  Future<void> _sendImmediateNotification() async {
    await NotificationService().showNotification(
      999,
      '🌟 LifeSync Reminder',
      'This is an immediate local notification.',
      payload: AppRoutes.tasks,
    );
  }

  Future<void> _scheduleTestNotification() async {
    final scheduledTime = DateTime.now().add(Duration(seconds: 15));
    await NotificationService().scheduleNotification(
      1000,
      '⏰ Scheduled Reminder',
      'Scheduled 15 seconds from now.',
      scheduledTime,
      payload: AppRoutes.tasks,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Scheduled notification at $scheduledTime')),
    );
  }

  Future<void> _showCreateTaskDialog() async {
    final result = await showDialog<Task>(
      context: context,
      builder: (context) => TaskCreationDialog(
        onTaskCreated: (task) async {
          await _taskService.addTask(_userProfile.uid, task);
        },
      ),
    );

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Task created: ${result.title}'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _showEditTaskDialog(Task task) async {
    final result = await showDialog<Task>(
      context: context,
      builder: (context) => TaskCreationDialog(
        existingTask: task,
        onTaskCreated: (updatedTask) async {
          await _taskService.updateTask(_userProfile.uid, updatedTask);
        },
      ),
    );

    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Task updated'),
          backgroundColor: Colors.blue,
        ),
      );
    }
  }

  Future<void> _deleteTask(int taskId) async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Delete Task'),
            content: Text('Are you sure you want to delete this task?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;

    if (confirmed) {
      await _taskService.deleteTask(_userProfile.uid, taskId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Task deleted'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 18) return 'Good Afternoon';
    return 'Good Evening';
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Colors.red;
      case TaskPriority.medium:
        return Colors.orange;
      case TaskPriority.low:
        return Colors.green;
    }
  }
}

class _TaskPieChartPainter extends CustomPainter {
  final int pendingCount;
  final int completedCount;

  _TaskPieChartPainter({
    required this.pendingCount,
    required this.completedCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) * 0.35;
    final completed = completedCount.toDouble();
    final pending = pendingCount.toDouble();
    final total = (completed + pending).clamp(1.0, double.infinity);

    final completedSweep = (completed / total) * 2 * pi;

    final completedPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round
      ..color = Colors.green;

    final pendingPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round
      ..color = Colors.orange;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      completedSweep,
      false,
      completedPaint,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2 + completedSweep,
      (pending / total) * 2 * pi,
      false,
      pendingPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TaskPieChartPainter oldDelegate) {
    return oldDelegate.pendingCount != pendingCount ||
        oldDelegate.completedCount != completedCount;
  }

  @override
  bool shouldRebuildSemantics(covariant CustomPainter oldDelegate) => false;
}
