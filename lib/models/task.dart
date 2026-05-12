class Task {
  final int? id;
  final String title;
  final String description;
  final String dueDate;
  final String category;
  final int isDone;
  final String? completedDate;

  Task({
    this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.category,
    this.isDone = 0,
    this.completedDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'dueDate': dueDate,
      'category': category,
      'isDone': isDone,
      'completedDate': completedDate,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      dueDate: map['dueDate'],
      category: map['category'],
      isDone: map['isDone'],
      completedDate: map['completedDate'],
    );
  }
}