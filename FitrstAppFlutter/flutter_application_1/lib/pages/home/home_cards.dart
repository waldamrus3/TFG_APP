part of '../home_pantalla.dart';

extension _HomeCards on _HomePageState {
  Widget _taskMenu(TaskListItem list, TaskItem task) {
    return PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'edit') {
          _showTaskDialog(initialTaskListId: list.id, task: task);
        } else {
          _deleteTask(task, list.containerType);
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'edit', child: Text('Editar')),
        PopupMenuItem(value: 'delete', child: Text('Eliminar')),
      ],
    );
  }

  Widget _taskCard(TaskListItem list, TaskItem task) {
    final type = list.containerType;

    if (type == 'notes') {
      return _card(
        color: _noteCard,
        icon: Icons.notes_rounded,
        iconColor: Colors.orange,
        child: Text(
          task.content.isEmpty ? task.title : task.content,
          style: TextStyle(color: _text, height: 1.4),
        ),
        menu: _taskMenu(list, task),
      );
    }

    if (type == 'reminder') {
      return _card(
        color: _reminderCard,
        icon: Icons.alarm,
        iconColor: _colorById(list.colorId),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.title,
              style: TextStyle(color: _text, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              task.reminderAt == null ? 'Sin fecha' : _date(task.reminderAt!),
              style: const TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        menu: _taskMenu(list, task),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: task.completed ? _taskCardCompleted : _taskCardPending,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Checkbox(
            value: task.completed,
            onChanged: (value) {
              if (value != null) {
                _toggleTask(task, list, value);
              }
            },
          ),
          Expanded(
            child: Text(
              task.title,
              style: TextStyle(
                color: _text,
                fontWeight: FontWeight.w700,
                decoration: task.completed ? TextDecoration.lineThrough : null,
              ),
            ),
          ),
          _taskMenu(list, task),
        ],
      ),
    );
  }

  Widget _card({
    required Color color,
    required IconData icon,
    required Color iconColor,
    required Widget child,
    required Widget menu,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(width: 12),
          Expanded(child: child),
          menu,
        ],
      ),
    );
  }
}
