
import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/task_service.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final title = TextEditingController();
  final description = TextEditingController();
  final service = TaskService();

  String priority = 'MEDIUM';
  DateTime dueDate = DateTime.now().add(
    const Duration(days: 1),
  );

  bool loading = false;

  Future<void> selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: dueDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (selected != null) {
      setState(() => dueDate = selected);
    }
  }

  Future<void> saveTask() async {
    if (title.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Titre obligatoire')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final task = Task(
        title: title.text.trim(),
        description: description.text.trim(),
        priority: priority,
        status: 'TODO',
        dueDate:
        '${dueDate.year}-${dueDate.month.toString().padLeft(2, '0')}-${dueDate.day.toString().padLeft(2, '0')}',
      );

      final success = await service.addTask(task);

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tâche ajoutée avec succès')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur lors de l ajout')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e')),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    title.dispose();
    description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle tâche')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(
                labelText: 'Titre',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: description,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: priority,
              decoration: const InputDecoration(
                labelText: 'Priorité',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'LOW',
                  child: Text('Basse'),
                ),
                DropdownMenuItem(
                  value: 'MEDIUM',
                  child: Text('Moyenne'),
                ),
                DropdownMenuItem(
                  value: 'HIGH',
                  child: Text('Haute'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => priority = value);
                }
              },
            ),
            const SizedBox(height: 15),
            ListTile(
              leading: const Icon(Icons.calendar_month),
              title: const Text('Date d échéance'),
              subtitle: Text(
                '${dueDate.day}/${dueDate.month}/${dueDate.year}',
              ),
              trailing: IconButton(
                onPressed: selectDate,
                icon: const Icon(Icons.edit_calendar),
              ),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: loading ? null : saveTask,
                child: loading
                    ? const CircularProgressIndicator()
                    : const Text('ENREGISTRER'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
