import 'package:flutter_test/flutter_test.dart';
import 'package:lifesync/task_model.dart';
import 'package:lifesync/services/task_rescheduler.dart';

void main() {
  group('TaskRescheduler', () {
    test('recommends rescheduling for tasks during exam period', () {
      final now = DateTime.now();
      final scheduledDate = now.add(Duration(days: 1));

      final task = Task(
        id: 1,
        title: 'Study for exam',
        description: 'Prepare chapter 1-3',
        scheduledDate: scheduledDate,
        deadline: now.add(Duration(days: 5)),
        status: 0,
        priority: TaskPriority.medium,
        estimatedHours: 2.0,
      );

      final exam = ExamPeriod(
        title: 'Midterm exam',
        startDate: scheduledDate,
        endDate: scheduledDate.add(Duration(days: 1)),
      );

      final rescheduler = TaskRescheduler();
      final isConflict = exam.overlapsWithDate(task.scheduledDate);
      expect(isConflict, isTrue);

      final recs = rescheduler.generateRecommendations([task], [exam]);
      expect(recs, isNotEmpty);
      expect(recs.first.shouldReschedule, isTrue);
      expect(recs.first.recommendedDate.isAfter(task.scheduledDate), isTrue);
    });
  });
}
