
import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/task_service.dart';
import '../services/soap_service.dart';

class TaskDetailsScreen extends StatefulWidget {
  final Task task;

  const TaskDetailsScreen({
    super.key,
    required this.task,
  });

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  final TaskService _taskService = TaskService();
  final SoapService _soapService = SoapService();

  bool isLoading = false;
  bool isSoapLoading = true;

  String? joursRestants;
  String? niveauUrgence;
  String? soapError;

  bool get isCompleted {
    final status = widget.task.status.toLowerCase().trim();

    return status == 'completed' ||
        status == 'terminée' ||
        status == 'terminee';
  }

  @override
  void initState() {
    super.initState();
    loadSoapData();
  }

  // CHARGEMENT SOAP
  Future<void> loadSoapData() async {
    if (!mounted) return;

    setState(() {
      isSoapLoading = true;
      soapError = null;
      joursRestants = null;
      niveauUrgence = null;
    });

    try {
      final date = widget.task.dueDate?.split(' ').first ?? '';

      if (date.isEmpty || date == 'null') {
        throw Exception('La tâche ne possède pas de date d’échéance.');
      }

      final results = await Future.wait<String>([
        _soapService.getJoursRestants(date),
        _soapService.getNiveauUrgence(widget.task.priority, date),
      ]);

      if (!mounted) return;

      setState(() {
        joursRestants = results[0];
        niveauUrgence = results[1];
        isSoapLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        soapError = e.toString();
        isSoapLoading = false;
      });

      debugPrint('ERREUR SOAP : $e');
    }
  }

  // OUVRIR LA PAGE DE MODIFICATION
  Future<void> editTask() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EditTaskScreen(task: widget.task),
      ),
    );

    if (result == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  // TERMINER UNE TACHE
  Future<void> completeTask() async {
    if (widget.task.id == null || isLoading) return;

    setState(() {
      isLoading = true;
    });

    try {
      await _taskService.completeTask(widget.task.id!);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tâche marquée comme terminée !'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // INFORMATIONS DE LA TACHE
  Widget buildInfo(String label, String value, IconData icon) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: Icon(icon, color: Colors.blue),
        title: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          value.isEmpty || value == 'null' ? 'Non renseigné' : value,
        ),
      ),
    );
  }

  // ANALYSE SOAP
  Widget buildSoapSection() {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.cloud_sync, color: Colors.deepPurple),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Analyse SOAP (Java)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),

            if (isSoapLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (soapError != null) ...[
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 30,
              ),
              const SizedBox(height: 8),
              const Text(
                'Impossible de récupérer les données SOAP.',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                soapError!,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: loadSoapData,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ] else ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.calendar_month,
                  color: Colors.blue,
                ),
                title: const Text('Jours restants'),
                subtitle: Text(
                  joursRestants ?? 'Non disponible',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.warning_amber,
                  color: Colors.orange,
                ),
                title: const Text('Niveau d’urgence'),
                subtitle: Text(
                  niveauUrgence ?? 'Non disponible',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: loadSoapData,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Actualiser'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // INTERFACE PRINCIPALE
  @override
  Widget build(BuildContext context) {
    final task = widget.task;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails de la tâche'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Modifier',
            icon: const Icon(Icons.edit),
            onPressed: editTask,
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            buildInfo('Description', task.description, Icons.description),
            buildInfo('Priorité', task.priority, Icons.flag),
            buildInfo('Statut', task.status, Icons.check_circle),
            buildInfo(
              'Date d’échéance',
              task.dueDate ?? '',
              Icons.calendar_today,
            ),

            const SizedBox(height: 12),

            buildSoapSection(),

            const SizedBox(height: 20),

            if (!isCompleted)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : completeTask,
                  icon: isLoading
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.check),
                  label: Text(
                    isLoading
                        ? 'Chargement...'
                        : 'Marquer comme terminée',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(14),
                  ),
                ),
              )
            else
              const Center(
                child: Chip(
                  avatar: Icon(
                    Icons.check_circle,
                    color: Colors.white,
                  ),
                  label: Text('Tâche terminée'),
                  backgroundColor: Colors.green,
                  labelStyle: TextStyle(color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// PAGE MODIFICATION D'UNE TACHE
// ==========================================

class EditTaskScreen extends StatefulWidget {
  final Task task;

  const EditTaskScreen({
    super.key,
    required this.task,
  });

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  final TaskService _taskService = TaskService();

  final _formKey = GlobalKey<FormState>();

  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TextEditingController dateController;

  late String priority;
  late String status;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(
      text: widget.task.title,
    );

    descriptionController = TextEditingController(
      text: widget.task.description,
    );

    dateController = TextEditingController(
      text: widget.task.dueDate ?? '',
    );

    priority = widget.task.priority;
    status = widget.task.status;
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    dateController.dispose();
    super.dispose();
  }

  // ENREGISTRER LES MODIFICATIONS
  Future<void> saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    if (widget.task.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ID de tâche manquant.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final updatedTask = widget.task.copyWith(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        priority: priority,
        status: status,
        dueDate: dateController.text.trim(),
      );

      await _taskService.updateTask(updatedTask);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tâche modifiée avec succès !'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de modification : $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier la tâche'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Titre',
                  prefixIcon: Icon(Icons.title),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez saisir un titre.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: priority,
                decoration: const InputDecoration(
                  labelText: 'Priorité',
                  prefixIcon: Icon(Icons.flag),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'LOW',
                    child: Text('LOW'),
                  ),
                  DropdownMenuItem(
                    value: 'MEDIUM',
                    child: Text('MEDIUM'),
                  ),
                  DropdownMenuItem(
                    value: 'HIGH',
                    child: Text('HIGH'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      priority = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: status,
                decoration: const InputDecoration(
                  labelText: 'Statut',
                  prefixIcon: Icon(Icons.check_circle),
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'TODO',
                    child: Text('TODO'),
                  ),
                  DropdownMenuItem(
                    value: 'IN_PROGRESS',
                    child: Text('IN_PROGRESS'),
                  ),
                  DropdownMenuItem(
                    value: 'COMPLETED',
                    child: Text('COMPLETED'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      status = value;
                    });
                  }
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: dateController,
                decoration: const InputDecoration(
                  labelText: 'Date d’échéance',
                  hintText: 'YYYY-MM-DD',
                  prefixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : saveChanges,
                  icon: isSaving
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Icon(Icons.save),
                  label: Text(
                    isSaving ? 'Enregistrement...' : 'Enregistrer',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
