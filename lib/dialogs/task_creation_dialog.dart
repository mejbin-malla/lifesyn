import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../task_model.dart';

class TaskCreationDialog extends StatefulWidget {
  final Task? existingTask;
  final Function(Task) onTaskCreated;

  const TaskCreationDialog({
    Key? key,
    this.existingTask,
    required this.onTaskCreated,
  }) : super(key: key);

  @override
  State<TaskCreationDialog> createState() => _TaskCreationDialogState();
}

class _TaskCreationDialogState extends State<TaskCreationDialog> {
  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TextEditingController hoursController;
  DateTime? selectedDate;
  TaskPriority selectedPriority = TaskPriority.medium;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    titleController =
        TextEditingController(text: widget.existingTask?.title ?? '');
    descriptionController =
        TextEditingController(text: widget.existingTask?.description ?? '');
    hoursController = TextEditingController(
        text: widget.existingTask?.estimatedHours.toString() ?? '1');
    selectedDate = widget.existingTask?.deadline ?? DateTime.now();
    selectedPriority = widget.existingTask?.priority ?? TaskPriority.medium;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title:
          Text(widget.existingTask == null ? 'Create New Task' : 'Edit Task'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title Field
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: 'Task Title',
                hintText: "e.g., Complete project assignment",
                prefixIcon: Icon(Icons.task, color: Color(0xFF1976D2)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Color(0xFF1976D2), width: 2),
                ),
              ),
            ),
            SizedBox(height: 16),

            // Description Field
            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Description',
                hintText: "Add task details...",
                prefixIcon: Icon(Icons.description, color: Color(0xFF1976D2)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Color(0xFF1976D2), width: 2),
                ),
              ),
            ),
            SizedBox(height: 16),

            // Estimated Hours
            TextField(
              controller: hoursController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Estimated Hours',
                hintText: "e.g., 2",
                prefixIcon: Icon(Icons.schedule, color: Color(0xFF1976D2)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Color(0xFF1976D2), width: 2),
                ),
              ),
            ),
            SizedBox(height: 16),

            // Deadline Date Picker
            GestureDetector(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate ?? DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(Duration(days: 365)),
                );
                if (picked != null) {
                  setState(() => selectedDate = picked);
                }
              },
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: Color(0xFF1976D2)),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        selectedDate != null
                            ? DateFormat('MMM dd, yyyy').format(selectedDate!)
                            : 'Select Deadline',
                        style: TextStyle(
                          fontSize: 16,
                          color: selectedDate != null
                              ? Colors.black87
                              : Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),

            // Priority Dropdown
            DropdownButtonFormField<TaskPriority>(
              value: selectedPriority,
              decoration: InputDecoration(
                labelText: 'Priority',
                prefixIcon: Icon(Icons.flag, color: Color(0xFF1976D2)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Color(0xFF1976D2), width: 2),
                ),
              ),
              items: TaskPriority.values.map((priority) {
                return DropdownMenuItem(
                  value: priority,
                  child: Text(
                    priority.toString().split('.').last.toUpperCase(),
                    style: TextStyle(
                      color: _getPriorityColor(priority),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) setState(() => selectedPriority = value);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: isLoading ? null : () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: isLoading ? null : _submitTask,
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xFF1976D2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: isLoading
              ? SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                )
              : Text(
                  widget.existingTask == null ? 'Create' : 'Update',
                  style: TextStyle(color: Colors.white),
                ),
        ),
      ],
    );
  }

  void _submitTask() async {
    if (titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a task title')),
      );
      return;
    }

    setState(() => isLoading = true);

    final estimatedHours = double.tryParse(hoursController.text) ?? 1.0;

    final task = Task(
      id: widget.existingTask?.id,
      title: titleController.text,
      description: descriptionController.text,
      scheduledDate: DateTime.now(),
      deadline: selectedDate ?? DateTime.now(),
      priority: selectedPriority,
      status: widget.existingTask?.status ?? 0,
      estimatedHours: estimatedHours,
      completionPercentage: widget.existingTask?.completionPercentage ?? 0.0,
      wasRescheduled: widget.existingTask?.wasRescheduled ?? false,
      originalScheduledDate: widget.existingTask?.originalScheduledDate,
    );

    widget.onTaskCreated(task);
    Navigator.pop(context, task);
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

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    hoursController.dispose();
    super.dispose();
  }
}
