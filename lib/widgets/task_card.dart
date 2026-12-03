
import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onComplete;

  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onComplete,
  });

  Color get priorityColor {
    switch (task.priority) {
      case 'HIGH':
        return Colors.red;
      case 'MEDIUM':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
          horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: priorityColor,
          child: const Icon(
            Icons.task,
            color: Colors.white,
          ),
        ),
        title: Text(
          task.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '${task.priority} • ${task.status}\n'
              'Due: ${task.dueDate}',
        ),
        isThreeLine: true,
        trailing: task.status == 'COMPLETED'
            ? const Icon(
          Icons.check_circle,
          color: Colors.green,
        )
            : IconButton(
          icon: const Icon(
            Icons.check_circle_outline,
            color: Colors.green,
          ),
          onPressed: onComplete,
        ),
      ),
    );
  }
}
