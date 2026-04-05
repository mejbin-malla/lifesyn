import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../task_model.dart';
import '../navigation/app_routes.dart';
import '../services/notification_service.dart';
import '../services/weather_service.dart';
import '../services/task_rescheduler.dart';

class SmartPlannerScreen extends StatefulWidget {
  @override
  State<SmartPlannerScreen> createState() => _SmartPlannerScreenState();
}

class _SmartPlannerScreenState extends State<SmartPlannerScreen> {
  List<Task> tasks = [];
  List<ExamPeriod> examPeriods = [];
  final WeatherService _weatherService = WeatherService();
  final TaskRescheduler _rescheduler = TaskRescheduler();
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('LifeSync - Smart Planner'),
        backgroundColor: Color(0xFF1976D2),
        elevation: 0,
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddTaskDialog,
        label: Text('Add Task'),
        icon: Icon(Icons.add),
        backgroundColor: Color(0xFF1976D2),
      ),
    );
  }

  Widget _buildBody() {
    return Column(
      children: [
        // Stress Indicator Card
        _buildStressIndicator(),

        // Tab Navigation
        _buildTabNavigation(),

        // Tab Content
        Expanded(
          child: _buildTabContent(),
        ),
      ],
    );
  }

  Widget _buildStressIndicator() {
    final metrics = _rescheduler.calculateStressMetrics(tasks);
    final stressLevel = metrics['stressLevel'] as double;
    final recommendation = metrics['recommendation'] as String;

    Color getStressColor(double level) {
      if (level > 0.8) return Colors.red;
      if (level > 0.6) return Colors.orange;
      if (level > 0.3) return Colors.blue;
      return Colors.green;
    }

    return Container(
      margin: EdgeInsets.all(12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: getStressColor(stressLevel).withOpacity(0.1),
        border: Border.all(color: getStressColor(stressLevel), width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stress Level',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: stressLevel,
                        minHeight: 8,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          getStressColor(stressLevel),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12),
              Text(
                '${(stressLevel * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: getStressColor(stressLevel),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            recommendation,
            style: TextStyle(fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildTabNavigation() {
    return Container(
      color: Colors.grey[100],
      child: Row(
        children: [
          _buildTabButton(0, 'Tasks', Icons.task_alt),
          _buildTabButton(1, 'Weather', Icons.cloud),
          _buildTabButton(2, 'Exams', Icons.school),
          _buildTabButton(3, 'Rescue', Icons.lightbulb),
        ],
      ),
    );
  }

  Widget _buildTabButton(int index, String label, IconData icon) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTabIndex = index),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: _selectedTabIndex == index
                    ? Color(0xFF1976D2)
                    : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  size: 20,
                  color: _selectedTabIndex == index
                      ? Color(0xFF1976D2)
                      : Colors.grey),
              SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: _selectedTabIndex == index
                      ? Color(0xFF1976D2)
                      : Colors.grey,
                  fontWeight: _selectedTabIndex == index
                      ? FontWeight.bold
                      : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedTabIndex) {
      case 0:
        return _buildTasksTab();
      case 1:
        return _buildWeatherTab();
      case 2:
        return _buildExamsTab();
      case 3:
        return _buildRescheduleTab();
      default:
        return _buildTasksTab();
    }
  }

  Widget _buildTasksTab() {
    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.task_alt, size: 64, color: Colors.grey[300]),
            SizedBox(height: 16),
            Text(
              'No tasks yet',
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
          ],
        ),
      );
    }

    // Separate tasks by status
    final incompleteTasks = tasks.where((t) => t.status != 2).toList();
    final completedTasks = tasks.where((t) => t.status == 2).toList();

    return ListView(
      padding: EdgeInsets.all(12),
      children: [
        if (incompleteTasks.isNotEmpty) ...[
          _buildTaskSection('Pending Tasks', incompleteTasks),
        ],
        if (completedTasks.isNotEmpty) ...[
          SizedBox(height: 12),
          _buildTaskSection('Completed', completedTasks),
        ],
      ],
    );
  }

  Widget _buildTaskSection(String title, List<Task> sectionTasks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 8),
        ...sectionTasks.map((task) => _buildTaskCard(task)).toList(),
      ],
    );
  }

  Widget _buildTaskCard(Task task) {
    final isPriority = task.priority == TaskPriority.high;
    final isOverdue = task.isOverdue && task.status != 2;

    Color priorityColor() {
      switch (task.priority) {
        case TaskPriority.high:
          return Colors.red;
        case TaskPriority.medium:
          return Colors.orange;
        case TaskPriority.low:
          return Colors.green;
      }
    }

    return Card(
      margin: EdgeInsets.symmetric(vertical: 6),
      elevation: isOverdue ? 4 : 1,
      color: task.status == 2 ? Colors.grey[100] : Colors.white,
      child: ListTile(
        leading: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Checkbox(
              value: task.status == 2,
              onChanged: (value) {
                setState(() {
                  task.status = value ?? false ? 2 : 0;
                  if (value ?? false) {
                    task.completionPercentage = 1.0;
                  }
                });
              },
            ),
            Container(
              width: 30,
              height: 4,
              margin: EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                widthFactor: task.completionPercentage,
                child: Container(
                  decoration: BoxDecoration(
                    color: priorityColor(),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ],
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.status == 2 ? TextDecoration.lineThrough : null,
            fontWeight: isPriority ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(
              task.description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12),
            ),
            SizedBox(height: 4),
            Text(
              '⏱️ ${task.estimatedHours.toStringAsFixed(1)}h  📅 ${DateFormat('MMM dd').format(task.scheduledDate)}',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
            if (isOverdue)
              Text(
                '⚠️ Overdue!',
                style: TextStyle(
                    color: Colors.red,
                    fontSize: 11,
                    fontWeight: FontWeight.bold),
              ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              child: Text('Edit'),
              value: 'edit',
            ),
            PopupMenuItem(
              child: Text('Delete'),
              value: 'delete',
            ),
          ],
          onSelected: (value) {
            if (value == 'delete') {
              setState(() => tasks.remove(task));
            }
          },
        ),
        isThreeLine: true,
      ),
    );
  }

  Widget _buildWeatherTab() {
    final weather = _weatherService.getCurrentWeather();
    final forecast = _weatherService.getWeatherForecast(7);

    return ListView(
      padding: EdgeInsets.all(12),
      children: [
        // Current Weather
        Card(
          elevation: 2,
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Today\'s Weather',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.cloud, size: 48, color: Colors.blue),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            weather.condition,
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Text('${weather.temperature.toStringAsFixed(1)}°C'),
                          Text('Humidity: ${weather.humidity}%'),
                          Text(
                              'Wind: ${weather.windSpeed.toStringAsFixed(1)} km/h'),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: weather.isFavorableForWork
                        ? Colors.green[100]
                        : Colors.orange[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    weather.recommendation,
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 16),

        // 7-Day Forecast
        Text('7-Day Forecast',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        SizedBox(height: 8),
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: forecast.length,
            itemBuilder: (context, index) {
              final day = forecast[index];
              return Card(
                margin: EdgeInsets.symmetric(horizontal: 4),
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('EEE').format(day.date),
                        style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                      Icon(Icons.cloud, size: 28, color: Colors.blue),
                      Text(
                        '${day.temperature.toStringAsFixed(0)}°C',
                        style: TextStyle(fontSize: 12),
                      ),
                      if (day.isFavorableForWork)
                        Icon(Icons.check_circle, size: 14, color: Colors.green),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildExamsTab() {
    return ListView(
      padding: EdgeInsets.all(12),
      children: [
        ElevatedButton.icon(
          onPressed: _showAddExamDialog,
          icon: Icon(Icons.add),
          label: Text('Add Exam Period'),
          style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1976D2)),
        ),
        SizedBox(height: 12),
        if (examPeriods.isEmpty)
          Center(
            child: Text('No exam periods added yet'),
          )
        else
          ...examPeriods.map((exam) {
            return Card(
              margin: EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                leading: Icon(Icons.school, color: Colors.deepOrange),
                title: Text(exam.title),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 4),
                    Text(
                      '${DateFormat('MMM dd, yyyy').format(exam.startDate)} - ${DateFormat('MMM dd, yyyy').format(exam.endDate)}',
                      style: TextStyle(fontSize: 12),
                    ),
                    if (exam.subject != null)
                      Text(
                        '📚 ${exam.subject}',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                  ],
                ),
                trailing: IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    setState(() => examPeriods.remove(exam));
                  },
                ),
                isThreeLine: true,
              ),
            );
          }).toList(),
      ],
    );
  }

  Widget _buildRescheduleTab() {
    final recommendations =
        _rescheduler.generateRecommendations(tasks, examPeriods);

    return ListView(
      padding: EdgeInsets.all(12),
      children: [
        if (recommendations.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ElevatedButton.icon(
              icon: Icon(Icons.auto_fix_high),
              label: Text('Auto apply all recommendations'),
              style:
                  ElevatedButton.styleFrom(backgroundColor: Color(0xFF1976D2)),
              onPressed: () async {
                for (var rec in recommendations) {
                  if (rec.shouldReschedule) {
                    _rescheduler.applyRecommendation(
                        rec.task, rec.recommendedDate);
                    try {
                      await NotificationService().showNotification(
                        (rec.task.id ?? 0) + 5000,
                        'Auto-Rescheduled',
                        '"${rec.task.title}" now scheduled by ${DateFormat('MMM dd').format(rec.recommendedDate)}',
                        payload: AppRoutes.tasks,
                      );
                    } catch (_) {
                      // ignore notification errors
                    }
                  }
                }

                setState(() {});

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text('Applied rescheduling recommendations.')),
                );
              },
            ),
          ),
        if (recommendations.isEmpty)
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 64, color: Colors.green[300]),
                SizedBox(height: 16),
                Text(
                  'All tasks are on track!',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ],
            ),
          )
        else
          ...recommendations.map((rec) {
            return Card(
              margin: EdgeInsets.symmetric(vertical: 8),
              elevation: 2,
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rec.task.title,
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              SizedBox(height: 4),
                              Text(rec.reason,
                                  style: TextStyle(fontSize: 12, height: 1.4)),
                            ],
                          ),
                        ),
                        Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${(rec.confidence * 100).toStringAsFixed(0)}%',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    if (rec.shouldReschedule)
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            _rescheduler.applyRecommendation(
                                rec.task, rec.recommendedDate);
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text(
                                    'Task rescheduled to ${DateFormat('MMM dd').format(rec.recommendedDate)}')),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF1976D2)),
                        child: Text('Apply Recommendation'),
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
      ],
    );
  }

  void _showAddTaskDialog() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final hoursController = TextEditingController(text: '1.0');
    var selectedPriority = TaskPriority.medium;
    var selectedDate = DateTime.now();
    var selectedDeadline = DateTime.now().add(Duration(days: 7));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Create New Task'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Task Title',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: descController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: hoursController,
                decoration: InputDecoration(
                  labelText: 'Estimated Hours',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 12),
              DropdownButton<TaskPriority>(
                value: selectedPriority,
                isExpanded: true,
                items: TaskPriority.values.map((priority) {
                  return DropdownMenuItem(
                    value: priority,
                    child:
                        Text(priority.toString().split('.').last.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) selectedPriority = value;
                },
              ),
              SizedBox(height: 12),
              Text(
                  'Scheduled Date: ${DateFormat('MMM dd, yyyy').format(selectedDate)}'),
              SizedBox(height: 8),
              ElevatedButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(Duration(days: 365)),
                  );
                  if (picked != null) {
                    selectedDate = picked;
                  }
                },
                child: Text('Pick Scheduled Date'),
              ),
              SizedBox(height: 12),
              Text(
                  'Deadline: ${DateFormat('MMM dd, yyyy').format(selectedDeadline)}'),
              SizedBox(height: 8),
              ElevatedButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDeadline,
                    firstDate: selectedDate,
                    lastDate: DateTime.now().add(Duration(days: 365)),
                  );
                  if (picked != null) {
                    selectedDeadline = picked;
                  }
                },
                child: Text('Pick Deadline'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                setState(() {
                  tasks.add(Task(
                    title: titleController.text,
                    description: descController.text,
                    scheduledDate: selectedDate,
                    deadline: selectedDeadline,
                    priority: selectedPriority,
                    estimatedHours:
                        double.tryParse(hoursController.text) ?? 1.0,
                  ));
                });
                Navigator.of(context).pop();
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1976D2)),
            child: Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showAddExamDialog() {
    final titleController = TextEditingController();
    final subjectController = TextEditingController();
    var startDate = DateTime.now();
    var endDate = DateTime.now().add(Duration(days: 1));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Add Exam Period'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  labelText: 'Exam Title',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: subjectController,
                decoration: InputDecoration(
                  labelText: 'Subject',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12),
              Text(
                  'Start Date: ${DateFormat('MMM dd, yyyy').format(startDate)}'),
              ElevatedButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: startDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(Duration(days: 365)),
                  );
                  if (picked != null) startDate = picked;
                },
                child: Text('Pick Start Date'),
              ),
              SizedBox(height: 12),
              Text('End Date: ${DateFormat('MMM dd, yyyy').format(endDate)}'),
              ElevatedButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: endDate,
                    firstDate: startDate,
                    lastDate: DateTime.now().add(Duration(days: 365)),
                  );
                  if (picked != null) endDate = picked;
                },
                child: Text('Pick End Date'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: Navigator.of(context).pop,
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                setState(() {
                  examPeriods.add(ExamPeriod(
                    title: titleController.text,
                    startDate: startDate,
                    endDate: endDate,
                    subject: subjectController.text,
                  ));
                });
                Navigator.of(context).pop();
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1976D2)),
            child: Text('Add'),
          ),
        ],
      ),
    );
  }
}
