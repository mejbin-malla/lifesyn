import 'dart:convert';

enum TaskPriority { high, medium, low }

enum TaskStatus { pending, inProgress, completed, rescheduled }

class Task {
  int? id;
  String title;
  String description;
  DateTime scheduledDate;
  DateTime deadline;
  int status; // 0 = pending, 1 = in progress, 2 = completed
  TaskPriority priority;
  double estimatedHours;
  double completionPercentage; // 0.0 to 1.0
  bool wasRescheduled;
  String? originalScheduledDate;
  List<String> rescheduleHistory;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.scheduledDate,
    required this.deadline,
    this.status = 0,
    this.priority = TaskPriority.medium,
    this.estimatedHours = 1.0,
    this.completionPercentage = 0.0,
    this.wasRescheduled = false,
    this.originalScheduledDate,
    this.rescheduleHistory = const [],
  });

  bool get isIncomplete => completionPercentage < 1.0 && status != 2;
  bool get isOverdue => DateTime.now().isAfter(deadline) && status != 2;
  bool get needsRescheduling =>
      isIncomplete && (isOverdue || DateTime.now().isAfter(scheduledDate));

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'scheduledDate': scheduledDate.toIso8601String(),
      'deadline': deadline.toIso8601String(),
      'status': status,
      'priority': priority.index,
      'estimatedHours': estimatedHours,
      'completionPercentage': completionPercentage,
      'wasRescheduled': wasRescheduled,
      'originalScheduledDate': originalScheduledDate,
      'rescheduleHistory': rescheduleHistory,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      scheduledDate: DateTime.parse(map['scheduledDate']),
      deadline: DateTime.parse(map['deadline']),
      status: map['status'] ?? 0,
      priority: TaskPriority.values[map['priority'] ?? 1],
      estimatedHours: map['estimatedHours'] ?? 1.0,
      completionPercentage: map['completionPercentage'] ?? 0.0,
      wasRescheduled: map['wasRescheduled'] ?? false,
      originalScheduledDate: map['originalScheduledDate'],
      rescheduleHistory: List<String>.from(map['rescheduleHistory'] ?? []),
    );
  }
}

class ExamPeriod {
  int? id;
  String title;
  DateTime startDate;
  DateTime endDate;
  String? subject;
  String? location;

  ExamPeriod({
    this.id,
    required this.title,
    required this.startDate,
    required this.endDate,
    this.subject,
    this.location,
  });

  bool overlapsWithDate(DateTime date) {
    return !date.isBefore(startDate) && !date.isAfter(endDate);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'subject': subject,
      'location': location,
    };
  }

  factory ExamPeriod.fromMap(Map<String, dynamic> map) {
    return ExamPeriod(
      id: map['id'],
      title: map['title'],
      startDate: DateTime.parse(map['startDate']),
      endDate: DateTime.parse(map['endDate']),
      subject: map['subject'],
      location: map['location'],
    );
  }
}

extension TaskDb on Task {
  Map<String, dynamic> toMapForDb() {
    return {
      'title': title,
      'description': description,
      'scheduled_date': scheduledDate.toIso8601String(),
      'deadline': deadline.toIso8601String(),
      'status': status,
      'priority': priority.index,
      'estimated_hours': estimatedHours,
      'completion_percentage': completionPercentage,
      'was_rescheduled': wasRescheduled ? 1 : 0,
      'original_scheduled_date': originalScheduledDate,
      'reschedule_history': json.encode(rescheduleHistory),
    }..['id'] = id;
  }

  static Task fromDbMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      scheduledDate: DateTime.parse(map['scheduled_date']),
      deadline: DateTime.parse(map['deadline']),
      status: map['status'],
      priority: TaskPriority.values[map['priority'] ?? 1],
      estimatedHours: map['estimated_hours'] ?? 1.0,
      completionPercentage: map['completion_percentage'] ?? 0.0,
      wasRescheduled: map['was_rescheduled'] == 1,
      originalScheduledDate: map['original_scheduled_date'],
      rescheduleHistory: List<String>.from(
        json.decode(map['reschedule_history'] ?? '[]'),
      ),
    );
  }
}
