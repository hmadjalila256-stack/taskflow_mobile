
class Task {
  final int? id;
  final String title;
  final String description;
  final String priority;
  final String status;
  final String? dueDate;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.status,
    this.dueDate,
  });

  // JSON vers Task
  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] == null
          ? null
          : int.tryParse(json['id'].toString()),

      title: json['title']?.toString() ?? '',

      description: json['description']?.toString() ?? '',

      priority: json['priority']?.toString() ?? 'MEDIUM',

      status: json['status']?.toString() ?? 'TODO',

      dueDate: json['due_date']?.toString() ??
          json['dueDate']?.toString(),
    );
  }

  // Task vers JSON
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'priority': priority,
      'status': status,
      'due_date': dueDate,
    };
  }

  // Copier une tâche avec des modifications
  Task copyWith({
    int? id,
    String? title,
    String? description,
    String? priority,
    String? status,
    String? dueDate,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
    );
  }
}
