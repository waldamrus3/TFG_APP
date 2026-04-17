class ColorOption {
  ColorOption({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  factory ColorOption.fromJson(Map<String, dynamic> json) {
    return ColorOption(
      id: json["id"] as int,
      name: (json["name"] ?? "") as String,
    );
  }
}

class TaskItem {
  TaskItem({
    required this.id,
    required this.title,
    required this.description,
    required this.colorId,
    required this.completed,
    required this.content,
    required this.reminderAt,
    required this.posX,
    required this.posY,
    required this.posZ,
    required this.taskListId,
  });

  final int id;
  final String title;
  final String description;
  final int colorId;
  final bool completed;
  final String content;
  final DateTime? reminderAt;
  final double posX;
  final double posY;
  final double posZ;
  final int taskListId;

  factory TaskItem.fromJson(Map<String, dynamic> json) {
    return TaskItem(
      id: json["id"] as int,
      title: (json["title"] ?? "") as String,
      description: (json["description"] ?? "") as String,
      colorId: json["color_id"] as int? ?? 0,
      completed: (json["completed"] ?? false) as bool,
      content: (json["content"] ?? "") as String,
      reminderAt: json["reminder_at"] == null
          ? null
          : DateTime.tryParse(json["reminder_at"] as String),
      posX: (json["pos_x"] ?? 0).toDouble(),
      posY: (json["pos_y"] ?? 0).toDouble(),
      posZ: (json["pos_z"] ?? 0).toDouble(),
      taskListId: json["task_list_id"] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "title": title,
      "description": description,
      "pos_x": posX,
      "pos_y": posY,
      "pos_z": posZ,
      "color_id": colorId,
      "completed": completed,
      "content": content,
      "reminder_at": reminderAt?.toIso8601String(),
      "task_list_id": taskListId,
    };
  }
}

class TaskListItem {
  TaskListItem({
    required this.id,
    required this.name,
    required this.description,
    required this.colorId,
    required this.containerType,
    required this.tasks,
  });

  final int id;
  final String name;
  final String description;
  final int colorId;
  final String containerType;
  final List<TaskItem> tasks;

  factory TaskListItem.fromJson(Map<String, dynamic> json) {
    final tasksJson = (json["tasks"] as List<dynamic>? ?? <dynamic>[]);
    final tasks = tasksJson
        .map((task) => TaskItem.fromJson(task as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));

    return TaskListItem(
      id: json["id"] as int,
      name: (json["name"] ?? "") as String,
      description: (json["description"] ?? "") as String,
      colorId: json["color_id"] as int? ?? 0,
      containerType: (json["container_type"] ?? "task_list") as String,
      tasks: tasks,
    );
  }
}
