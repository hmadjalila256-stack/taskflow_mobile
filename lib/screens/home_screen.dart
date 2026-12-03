
import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/auth_service.dart';
import '../services/task_service.dart';
import 'add_task_screen.dart';
import 'task_details_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TaskService _taskService = TaskService();
  final AuthService _authService = AuthService();

  // Contrôleur de recherche
  final TextEditingController _searchController = TextEditingController();

  String searchQuery = '';

  List<Task> tasks = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadTasks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Récupérer les tâches depuis le backend PHP
  Future<void> loadTasks() async {
    try {
      final result = await _taskService.getTasks();

      if (!mounted) return;

      setState(() {
        tasks = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur de chargement : $e')),
      );
    }
  }

  // Recherche des tâches par titre ou description
  List<Task> get filteredTasks {
    if (searchQuery.trim().isEmpty) {
      return tasks;
    }

    final query = searchQuery.toLowerCase().trim();

    return tasks.where((task) {
      return task.title.toLowerCase().contains(query) ||
          task.description.toLowerCase().contains(query);
    }).toList();
  }

  // Déconnexion
  Future<void> logout() async {
    try {
      await _authService.logout();
    } catch (e) {
      debugPrint('Erreur logout : $e');
    }

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
          (route) => false,
    );
  }

  // Terminer une tâche
  Future<void> completeTask(int id) async {
    try {
      await _taskService.completeTask(id);
      await loadTasks();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tâche terminée avec succès !'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  // Supprimer une tâche
  Future<void> deleteTask(int id) async {
    try {
      await _taskService.deleteTask(id);
      await loadTasks();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tâche supprimée !'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e')),
      );
    }
  }

  // Ouvrir l'écran d'ajout
  Future<void> openAddTaskScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTaskScreen(),
      ),
    );

    if (result == true) {
      loadTasks();
    }
  }

  // Ouvrir les détails d'une tâche
  Future<void> openTaskDetails(Task task) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaskDetailsScreen(
          task: task,
        ),
      ),
    );

    if (result == true) {
      loadTasks();
    }
  }

  Color getPriorityColor(String priority) {
    switch (priority.toUpperCase()) {
      case 'HIGH':
        return Colors.red;
      case 'MEDIUM':
        return Colors.orange;
      case 'LOW':
        return Colors.green;
      default:
        return Colors.blueGrey;
    }
  }

  bool isTaskCompleted(Task task) {
    return task.status.toUpperCase() == 'DONE' ||
        task.status.toUpperCase() == 'COMPLETED';
  }

  @override
  Widget build(BuildContext context) {
    final completedTasks = tasks.where(isTaskCompleted).length;
    final pendingTasks = tasks.length - completedTasks;

    // Liste filtrée selon la recherche
    final displayedTasks = filteredTasks;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      appBar: AppBar(
        title: const Text(
          'TaskFlow',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF3157D5),
        actions: [
          IconButton(
            onPressed: loadTasks,
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Déconnexion',
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: loadTasks,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Bienvenue dans TaskFlow 👋',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Organisez vos tâches et suivez votre progression.',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 20),

            // Statistiques
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total',
                    tasks.length.toString(),
                    Icons.assignment,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildStatCard(
                    'En attente',
                    pendingTasks.toString(),
                    Icons.pending_actions,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildStatCard(
                    'Terminées',
                    completedTasks.toString(),
                    Icons.check_circle,
                    Colors.green,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // Titre Mes tâches
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Mes tâches',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${displayedTasks.length} / ${tasks.length} tâche(s)',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // Barre de recherche
            TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Rechercher une tâche...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: Color(0xFF3157D5),
                ),
                suffixIcon: searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      searchQuery = '';
                    });
                  },
                )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 16,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.grey.shade300,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF3157D5),
                    width: 1.5,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Aucune tâche dans la base
            if (tasks.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: Column(
                  children: [
                    Icon(
                      Icons.task_alt,
                      size: 75,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 15),
                    Text(
                      'Aucune tâche pour le moment',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Cliquez sur + pour ajouter une tâche.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )

            // Aucun résultat de recherche
            else if (displayedTasks.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: Column(
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 70,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 15),
                    Text(
                      'Aucun résultat trouvé',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Essayez avec un autre mot-clé.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              )

            // Affichage des tâches filtrées
            else
              ...displayedTasks.map((task) {
                final completed = isTaskCompleted(task);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),

                    leading: Checkbox(
                      value: completed,
                      activeColor: Colors.green,
                      onChanged: completed || task.id == null
                          ? null
                          : (value) {
                        if (value == true && task.id != null) {
                          completeTask(task.id!);
                        }
                      },
                    ),

                    title: Text(
                      task.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        decoration: completed
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: completed
                            ? Colors.grey
                            : Colors.black,
                      ),
                    ),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 6),

                        Text(
                          task.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: getPriorityColor(task.priority)
                                    .withOpacity(0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                task.priority,
                                style: TextStyle(
                                  color: getPriorityColor(task.priority),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            const SizedBox(width: 8),

                            Text(
                              task.status,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),
                      onPressed: task.id == null
                          ? null
                          : () => deleteTask(task.id!),
                    ),

                    onTap: () => openTaskDetails(task),
                  ),
                );
              }),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: openAddTaskScreen,
        backgroundColor: const Color(0xFF3157D5),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildStatCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 25),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
