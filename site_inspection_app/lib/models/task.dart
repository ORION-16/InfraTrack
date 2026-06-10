class Task {
  final String id;
  final String title;
  final String description;
  final String priority;
  final DateTime? dueDate;
  final String imagePath;
  final bool completed;
  

  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.dueDate,
    required this.imagePath,
    this.completed = false,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      priority: (json['priority'] ?? 'Medium').toString(),
      dueDate: json['dueDate'] != null
              ? DateTime.parse(
                  json['dueDate'],
                )
                : null,
      imagePath:(json['imagePath'] ?? '').toString(),
      completed: json['completed'] ?? false,
    );
  }
}
