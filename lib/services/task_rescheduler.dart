import '../task_model.dart';
import 'weather_service.dart';

class ReschedulingRecommendation {
  final Task task;
  final DateTime recommendedDate;
  final String reason;
  final double confidence; // 0.0 to 1.0
  final bool shouldReschedule;

  ReschedulingRecommendation({
    required this.task,
    required this.recommendedDate,
    required this.reason,
    required this.confidence,
    required this.shouldReschedule,
  });
}

class TaskRescheduler {
  static final TaskRescheduler _instance = TaskRescheduler._internal();
  final WeatherService _weatherService = WeatherService();

  factory TaskRescheduler() {
    return _instance;
  }

  TaskRescheduler._internal();

  /// Generate rescheduling recommendations for incomplete tasks
  List<ReschedulingRecommendation> generateRecommendations(
    List<Task> allTasks,
    List<ExamPeriod> examPeriods,
  ) {
    final recommendations = <ReschedulingRecommendation>[];

    // Filter incomplete and overdue tasks
    final incompleteTasks =
        allTasks.where((task) => task.isIncomplete).toList();

    for (var task in incompleteTasks) {
      final isExamConflict =
          examPeriods.any((exam) => exam.overlapsWithDate(task.scheduledDate));
      final weather = _weatherService.getWeatherForDate(task.scheduledDate);
      final isWeatherConflict = weather.isUnfavorableForWork;

      if (task.needsRescheduling || isExamConflict || isWeatherConflict) {
        final recommendation = _findBestRescheduleDate(
          task,
          allTasks,
          examPeriods,
        );
        if (recommendation != null) {
          recommendations.add(recommendation);
        }
      }
    }

    // Sort by confidence and priority
    recommendations.sort((a, b) {
      if (b.confidence != a.confidence) {
        return b.confidence.compareTo(a.confidence);
      }
      return a.task.priority.index.compareTo(b.task.priority.index);
    });

    return recommendations;
  }

  /// Find the best date to reschedule a task
  ReschedulingRecommendation? _findBestRescheduleDate(
    Task task,
    List<Task> allTasks,
    List<ExamPeriod> examPeriods,
  ) {
    final now = DateTime.now();
    final maxDaysToSearch = 30;
    final endDate = now.add(Duration(days: maxDaysToSearch));

    // Get available time slots
    final availableSlots = _findAvailableSlots(
      allTasks,
      task,
      now,
      endDate,
      examPeriods,
    );

    if (availableSlots.isEmpty) {
      return ReschedulingRecommendation(
        task: task,
        recommendedDate: task.deadline,
        reason: '⚠️ No suitable slot found. Consider breaking down the task.',
        confidence: 0.3,
        shouldReschedule: false,
      );
    }

    // Select best slot based on multiple criteria
    final bestSlot = _selectBestSlot(availableSlots, task, examPeriods);

    final reason = _generateReason(task, bestSlot);
    final confidence = _calculateConfidence(task, bestSlot, examPeriods);

    return ReschedulingRecommendation(
      task: task,
      recommendedDate: bestSlot,
      reason: reason,
      confidence: confidence,
      shouldReschedule: true,
    );
  }

  /// Find available time slots for task execution
  List<DateTime> _findAvailableSlots(
    List<Task> allTasks,
    Task targetTask,
    DateTime startDate,
    DateTime endDate,
    List<ExamPeriod> examPeriods,
  ) {
    final slots = <DateTime>[];
    var current = startDate;

    while (current.isBefore(endDate)) {
      // Check if date is before deadline
      if (current.isBefore(targetTask.deadline) && current.isAfter(startDate)) {
        // Check if not an exam period
        final isExamDay =
            examPeriods.any((exam) => exam.overlapsWithDate(current));

        if (!isExamDay) {
          // Check workload for this day
          final dailyWorkload = _calculateDailyWorkload(allTasks, current);
          final maxDailyCapacity = 8.0; // 8 hours per day

          // Task should have enough space
          if (dailyWorkload + targetTask.estimatedHours <= maxDailyCapacity) {
            slots.add(current);
          }
        }
      }

      current = current.add(Duration(days: 1));
    }

    return slots;
  }

  /// Select the best slot considering multiple factors
  DateTime _selectBestSlot(
    List<DateTime> slots,
    Task task,
    List<ExamPeriod> examPeriods,
  ) {
    if (slots.isEmpty) return task.deadline;

    // Score each slot
    final scoredSlots = slots.map((slot) {
      var score = 0.0;

      // Prefer earlier slots
      final daysFromNow = slot.difference(DateTime.now()).inDays;
      score += (30 - daysFromNow) * 2; // More points for sooner dates

      // Prefer days before deadline with buffer
      final daysBeforeDeadline = task.deadline.difference(slot).inDays;
      if (daysBeforeDeadline >= 3) {
        score += 10;
      } else if (daysBeforeDeadline >= 1) {
        score += 5;
      }

      // Weather preference (if task allows outdoor work)
      final weather = _weatherService.getWeatherForDate(slot);
      if (weather.isFavorableForWork) {
        score += 8;
      } else if (!weather.isUnfavorableForWork) {
        score += 4;
      }

      // Avoid weekends for most tasks (unless specified)
      if (slot.weekday != DateTime.saturday &&
          slot.weekday != DateTime.sunday) {
        score += 6;
      }

      return MapEntry(slot, score);
    }).toList();

    scoredSlots.sort((a, b) => b.value.compareTo(a.value));
    return scoredSlots.first.key;
  }

  /// Calculate daily workload for a specific day
  double _calculateDailyWorkload(List<Task> allTasks, DateTime date) {
    double totalHours = 0.0;

    for (var task in allTasks) {
      if (task.status != 2) {
        // Not completed
        final isScheduledForDay = task.scheduledDate.year == date.year &&
            task.scheduledDate.month == date.month &&
            task.scheduledDate.day == date.day;

        if (isScheduledForDay) {
          totalHours += task.estimatedHours;
        }
      }
    }

    return totalHours;
  }

  /// Generate human-readable reason for rescheduling
  String _generateReason(Task task, DateTime newDate) {
    final daysFromNow = newDate.difference(DateTime.now()).inDays;
    final dayName = _getDayName(newDate);

    final reasons = <String>[];

    // Add completion status reason
    if (task.completionPercentage > 0) {
      reasons.add(
          '📊 Task is ${(task.completionPercentage * 100).toStringAsFixed(0)}% complete');
    }

    // Add scheduling reason
    if (task.isOverdue) {
      reasons.add('⏰ Original date has passed');
    }

    // Add recommendation
    reasons.add('✅ Recommended: $dayName (${daysFromNow} days from now)');

    // Add deadline buffer
    final daysBeforeDeadline = task.deadline.difference(newDate).inDays;
    if (daysBeforeDeadline > 2) {
      reasons.add('⏳ Completion ${daysBeforeDeadline} days before deadline');
    }

    return reasons.join(' • ');
  }

  /// Calculate confidence score for recommendation
  double _calculateConfidence(
    Task task,
    DateTime recommendedDate,
    List<ExamPeriod> examPeriods,
  ) {
    var confidence = 0.8; // Start with 80%

    // Reduce confidence if very close to deadline
    final daysBeforeDeadline = task.deadline.difference(recommendedDate).inDays;
    if (daysBeforeDeadline < 2) {
      confidence -= 0.2;
    } else if (daysBeforeDeadline < 5) {
      confidence -= 0.1;
    }

    // Increase confidence if high priority
    if (task.priority == TaskPriority.high) {
      confidence += 0.1;
    }

    // Check weather impact
    final weather = _weatherService.getWeatherForDate(recommendedDate);
    if (weather.isFavorableForWork) {
      confidence += 0.05;
    } else if (weather.isUnfavorableForWork) {
      confidence -= 0.1;
    }

    return confidence.clamp(0.3, 1.0);
  }

  /// Get day name from date
  String _getDayName(DateTime date) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    return days[date.weekday - 1];
  }

  /// Apply a rescheduling recommendation
  void applyRecommendation(Task task, DateTime newDate) {
    final previousDateString = task.scheduledDate.toIso8601String();

    if (task.originalScheduledDate == null) {
      task.originalScheduledDate = previousDateString;
    }

    task.rescheduleHistory = [
      ...task.rescheduleHistory,
      'Moved from $previousDateString to ${newDate.toIso8601String()}',
    ];

    task.scheduledDate = newDate;
    task.wasRescheduled = true;
  }

  /// Get stress metrics for the user
  Map<String, dynamic> calculateStressMetrics(List<Task> allTasks) {
    final incompleteTasks =
        allTasks.where((task) => task.isIncomplete).toList();
    final overdueTasks =
        incompleteTasks.where((task) => task.isOverdue).toList();

    // Calculate total upcoming workload
    double totalWorkload = 0.0;
    for (var task in incompleteTasks) {
      totalWorkload += task.estimatedHours;
    }

    // Calculate stress level (0.0 to 1.0)
    final stressLevel = _calculateStressLevel(allTasks);

    return {
      'stressLevel': stressLevel,
      'totalPendingTasks': incompleteTasks.length,
      'overdueTasks': overdueTasks.length,
      'totalWorkloadHours': totalWorkload,
      'recommendation':
          _getStressRecommendation(stressLevel, incompleteTasks.length),
    };
  }

  /// Calculate stress level based on various factors
  double _calculateStressLevel(List<Task> allTasks) {
    var stress = 0.0;
    final now = DateTime.now();

    for (var task in allTasks.where((t) => t.isIncomplete)) {
      // Overdue = high stress
      if (task.isOverdue) {
        stress += 0.3;
      } else {
        // Days until deadline
        final daysUntilDeadline = task.deadline.difference(now).inDays;
        if (daysUntilDeadline < 1) {
          stress += 0.25;
        } else if (daysUntilDeadline < 3) {
          stress += 0.15;
        } else if (daysUntilDeadline < 7) {
          stress += 0.08;
        }
      }

      // High priority = more stress
      if (task.priority == TaskPriority.high) {
        stress += 0.1;
      }

      // Incomplete with high estimated hours = stress
      if (task.estimatedHours > 4) {
        stress += 0.05;
      }
    }

    return stress.clamp(0.0, 1.0);
  }

  /// Get recommendation based on stress level
  String _getStressRecommendation(double stressLevel, int taskCount) {
    if (stressLevel > 0.8) {
      return '🚨 High stress! Break down tasks into smaller chunks and reschedule non-urgent items.';
    } else if (stressLevel > 0.6) {
      return '⚠️ Moderate stress. Consider rescheduling low-priority tasks.';
    } else if (stressLevel > 0.3) {
      return '✅ Manageable workload. You\'re doing well!';
    } else {
      return '🎉 Great! You have plenty of capacity. Consider taking on new tasks.';
    }
  }
}
