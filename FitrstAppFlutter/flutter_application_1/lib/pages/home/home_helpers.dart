part of '../home_pantalla.dart';

extension _HomeHelpers on _HomePageState {
  String _err(Object e) => e.toString().replaceFirst('Exception: ', '');

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String _typeLabel(String type) => _typeLabels[type] ?? _typeLabels['task_list']!;

  String _itemLabel(String type) => _itemLabels[type] ?? _itemLabels['task_list']!;

  IconData _typeIcon(String type) => _typeIcons[type] ?? _typeIcons['task_list']!;

  TaskListItem? _findListById(int id) {
    for (final list in _lists) {
      if (list.id == id) {
        return list;
      }
    }
    return null;
  }

  Color _colorFromName(String value) {
    switch (value.trim().toLowerCase()) {
      case 'red':
        return Colors.red;
      case 'green':
        return Colors.green;
      case 'yellow':
        return Colors.amber;
      case 'purple':
        return Colors.purple;
      case 'teal':
        return Colors.teal;
      case 'orange':
        return Colors.orange;
      case 'pink':
        return Colors.pink;
      case 'cyan':
        return Colors.cyan;
      case 'lime':
        return Colors.lime;
      case 'indigo':
        return Colors.indigo;
      case 'brown':
        return Colors.brown;
      case 'gray':
        return Colors.blueGrey;
      case 'black':
        return Colors.black;
      default:
        return Colors.blue;
    }
  }

  String _colorLabel(String value) {
    switch (value.trim().toLowerCase()) {
      case 'red':
        return 'Rojo';
      case 'green':
        return 'Verde';
      case 'yellow':
        return 'Amarillo';
      case 'purple':
        return 'Morado';
      case 'teal':
        return 'Turquesa';
      case 'orange':
        return 'Naranja';
      case 'pink':
        return 'Rosa';
      case 'cyan':
        return 'Cian';
      case 'lime':
        return 'Lima';
      case 'indigo':
        return 'Indigo';
      case 'brown':
        return 'Marron';
      case 'gray':
        return 'Gris';
      case 'black':
        return 'Negro';
      default:
        return 'Azul';
    }
  }

  _ColorChoice _choice(int? id, {int fallback = 2}) {
    for (final color in _colors) {
      if (color.id == id) {
        return color;
      }
    }

    for (final color in _colors) {
      if (color.id == fallback) {
        return color;
      }
    }

    return _colors.first;
  }

  Color _colorById(int? id, {int fallback = 2}) {
    return _choice(id, fallback: fallback).color;
  }

  String _hex(Color color) {
    final value = color.value & 0x00FFFFFF;
    return '#${value.toRadixString(16).padLeft(6, '0')}';
  }

  Map<int, String> _sceneColors() {
    return {for (final color in _colors) color.id: _hex(color.color)};
  }

  TaskItem _copyTaskForList(TaskItem task, TaskListItem list, {bool? completed}) {
    return TaskItem(
      id: task.id,
      title: task.title,
      colorId: list.colorId,
      completed: completed ?? task.completed,
      content: task.content,
      reminderAt: task.reminderAt,
      taskListId: list.id,
    );
  }

  TaskItem? _findTask(int listId, int taskId) {
    final list = _findListById(listId);
    if (list == null) return null;

    for (final task in list.tasks) {
      if (task.id == taskId) {
        return task;
      }
    }

    return null;
  }

  void _replaceTaskInState(int listId, TaskItem updatedTask) {
    setState(() {
      _lists = _lists.map((list) {
        if (list.id != listId) return list;

        return TaskListItem(
          id: list.id,
          name: list.name,
          colorId: list.colorId,
          containerType: list.containerType,
          tasks: list.tasks
              .map((task) => task.id == updatedTask.id ? updatedTask : task)
              .toList(),
        );
      }).toList();
    });
  }

  String _date(DateTime value) {
    final localValue = value.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');

    return '${two(localValue.day)}/${two(localValue.month)}/${localValue.year} '
        '${two(localValue.hour)}:${two(localValue.minute)}';
  }

  Future<DateTime?> _pickDateTime(DateTime? initialValue) async {
    final now = DateTime.now();
    final initial = initialValue ?? now.add(const Duration(hours: 1));

    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );

    if (date == null || !mounted) return null;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );

    if (time == null) return null;

    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<T?> _dialog<T>(WidgetBuilder builder) async {
    setState(() => _dialogBlocks += 1);

    try {
      return await showDialog<T>(context: context, builder: builder);
    } finally {
      if (mounted) {
        setState(() {
          _dialogBlocks = _dialogBlocks > 0 ? _dialogBlocks - 1 : 0;
        });
      }
    }
  }
}
