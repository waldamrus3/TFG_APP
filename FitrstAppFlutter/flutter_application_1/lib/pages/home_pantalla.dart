import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task_models.dart';
import '../services/task_api_service.dart';
import 'login_pantalla.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TaskApiService _taskApiService = TaskApiService();

  bool _isLoading = true;
  String? _errorMessage;
  List<TaskListItem> _taskLists = <TaskListItem>[];

  @override
  void initState() {
    super.initState();
    _loadTaskLists();
  }

  Future<void> _loadTaskLists() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final taskLists = await _taskApiService.fetchTaskLists();
      if (!mounted) return;

      setState(() {
        _taskLists = taskLists;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = error.toString().replaceFirst("Exception: ", "");
        _isLoading = false;
      });
    }
  }

  Future<void> _cerrarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("token");

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginPage()),
    );
  }

  TaskListItem? _findTaskListById(int id) {
    for (final taskList in _taskLists) {
      if (taskList.id == id) {
        return taskList;
      }
    }
    return null;
  }

  String _containerTypeLabel(String containerType) {
    switch (containerType) {
      case "reminder":
        return "Recordatorios";
      case "notes":
        return "Bloc de notas";
      case "task_list":
      default:
        return "Lista de tareas";
    }
  }

  String _itemLabel(String containerType) {
    switch (containerType) {
      case "reminder":
        return "recordatorio";
      case "notes":
        return "nota";
      case "task_list":
      default:
        return "tarea";
    }
  }

  IconData _containerIcon(String containerType) {
    switch (containerType) {
      case "reminder":
        return Icons.alarm;
      case "notes":
        return Icons.sticky_note_2_outlined;
      case "task_list":
      default:
        return Icons.checklist_rounded;
    }
  }

  String _formatDateTime(DateTime value) {
    final local = value.toLocal();
    final day = local.day.toString().padLeft(2, "0");
    final month = local.month.toString().padLeft(2, "0");
    final year = local.year.toString();
    final hour = local.hour.toString().padLeft(2, "0");
    final minute = local.minute.toString().padLeft(2, "0");
    return "$day/$month/$year $hour:$minute";
  }

  Future<DateTime?> _pickReminderDateTime(DateTime? initialValue) async {
    final now = DateTime.now();
    final initial = initialValue ?? now.add(const Duration(hours: 1));

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (selectedDate == null) return null;

    if (!mounted) return null;

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (selectedTime == null) return null;

    return DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );
  }

  Future<void> _showListDialog({TaskListItem? taskList}) async {
    final nameController = TextEditingController(text: taskList?.name ?? "");
    final descriptionController = TextEditingController(
      text: taskList?.description ?? "",
    );
    final colorController = TextEditingController(text: taskList?.color ?? "orange");
    String selectedContainerType = taskList?.containerType ?? "task_list";
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> save() async {
              if (nameController.text.trim().isEmpty) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text("El nombre del contenedor es obligatorio"),
                  ),
                );
                return;
              }

              setDialogState(() {
                isSaving = true;
              });

              try {
                if (taskList == null) {
                  await _taskApiService.createTaskList(
                    name: nameController.text.trim(),
                    description: descriptionController.text.trim(),
                    color: colorController.text.trim().isEmpty
                        ? "orange"
                        : colorController.text.trim(),
                    containerType: selectedContainerType,
                  );
                } else {
                  await _taskApiService.updateTaskList(
                    id: taskList.id,
                    name: nameController.text.trim(),
                    description: descriptionController.text.trim(),
                    color: colorController.text.trim().isEmpty
                        ? "orange"
                        : colorController.text.trim(),
                    containerType: selectedContainerType,
                  );
                }

                if (!mounted) return;
                Navigator.of(dialogContext).pop();
                await _loadTaskLists();
              } catch (error) {
                if (!mounted) return;
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(error.toString().replaceFirst("Exception: ", "")),
                  ),
                );
                setDialogState(() {
                  isSaving = false;
                });
              }
            }

            return AlertDialog(
              title: Text(taskList == null ? "Nuevo contenedor" : "Editar contenedor"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: "Nombre"),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedContainerType,
                      decoration: const InputDecoration(labelText: "Tipo"),
                      items: const [
                        DropdownMenuItem<String>(
                          value: "task_list",
                          child: Text("Lista de tareas"),
                        ),
                        DropdownMenuItem<String>(
                          value: "reminder",
                          child: Text("Recordatorios"),
                        ),
                        DropdownMenuItem<String>(
                          value: "notes",
                          child: Text("Bloc de notas"),
                        ),
                      ],
                      onChanged: isSaving
                          ? null
                          : (value) {
                              if (value == null) return;
                              setDialogState(() {
                                selectedContainerType = value;
                              });
                            },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: "Descripcion"),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: colorController,
                      decoration: const InputDecoration(
                        labelText: "Color",
                        hintText: "orange, blue, red...",
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.of(dialogContext).pop(),
                  child: const Text("Cancelar"),
                ),
                FilledButton(
                  onPressed: isSaving ? null : save,
                  child: Text(isSaving ? "Guardando..." : "Guardar"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showTaskDialog({
    required int initialTaskListId,
    TaskItem? task,
  }) async {
    final titleController = TextEditingController(text: task?.title ?? "");
    final descriptionController = TextEditingController(text: task?.description ?? "");
    final colorController = TextEditingController(text: task?.color ?? "blue");
    final noteContentController = TextEditingController(text: task?.content ?? "");

    bool completed = task?.completed ?? false;
    int selectedTaskListId = task?.taskListId ?? initialTaskListId;
    DateTime? reminderAt = task?.reminderAt;
    bool isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final selectedTaskList = _findTaskListById(selectedTaskListId);
            final selectedContainerType =
                selectedTaskList?.containerType ?? "task_list";

            Future<void> save() async {
              if (selectedContainerType == "task_list" &&
                  titleController.text.trim().isEmpty) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(content: Text("El nombre de la tarea es obligatorio")),
                );
                return;
              }

              if (selectedContainerType == "reminder") {
                if (titleController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(
                      content: Text("El nombre del recordatorio es obligatorio"),
                    ),
                  );
                  return;
                }
                if (reminderAt == null) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(
                      content: Text("Selecciona una fecha y hora para el recordatorio"),
                    ),
                  );
                  return;
                }
              }

              if (selectedContainerType == "notes" &&
                  noteContentController.text.trim().isEmpty) {
                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(content: Text("La nota no puede estar vacia")),
                );
                return;
              }

              setDialogState(() {
                isSaving = true;
              });

              try {
                if (task == null) {
                  await _taskApiService.createTask(
                    taskListId: selectedTaskListId,
                    title: titleController.text.trim(),
                    description: descriptionController.text.trim(),
                    color: colorController.text.trim().isEmpty
                        ? "blue"
                        : colorController.text.trim(),
                    completed: completed,
                    content: noteContentController.text.trim(),
                    reminderAt: reminderAt,
                  );
                } else {
                  await _taskApiService.updateTask(
                    task: TaskItem(
                      id: task.id,
                      title: titleController.text.trim(),
                      description: descriptionController.text.trim(),
                      color: colorController.text.trim().isEmpty
                          ? "blue"
                          : colorController.text.trim(),
                      completed: completed,
                      content: noteContentController.text.trim(),
                      reminderAt: reminderAt,
                      posX: task.posX,
                      posY: task.posY,
                      posZ: task.posZ,
                      taskListId: selectedTaskListId,
                    ),
                    taskListId: selectedTaskListId,
                  );
                }

                if (!mounted) return;
                Navigator.of(dialogContext).pop();
                await _loadTaskLists();
              } catch (error) {
                if (!mounted) return;
                ScaffoldMessenger.of(this.context).showSnackBar(
                  SnackBar(
                    content: Text(error.toString().replaceFirst("Exception: ", "")),
                  ),
                );
                setDialogState(() {
                  isSaving = false;
                });
              }
            }

            return AlertDialog(
              title: Text(
                task == null
                    ? "Nuevo ${_itemLabel(selectedContainerType)}"
                    : "Editar ${_itemLabel(selectedContainerType)}",
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      initialValue: selectedTaskListId,
                      decoration: const InputDecoration(labelText: "Contenedor"),
                      items: _taskLists
                          .map(
                            (taskList) => DropdownMenuItem<int>(
                              value: taskList.id,
                              child: Text(
                                "${taskList.name} (${_containerTypeLabel(taskList.containerType)})",
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: isSaving
                          ? null
                          : (value) {
                              if (value == null) return;
                              setDialogState(() {
                                selectedTaskListId = value;
                              });
                            },
                    ),
                    const SizedBox(height: 12),
                    if (selectedContainerType != "notes") ...[
                      TextField(
                        controller: titleController,
                        decoration: InputDecoration(
                          labelText: selectedContainerType == "reminder"
                              ? "Titulo del recordatorio"
                              : "Titulo",
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (selectedContainerType == "notes") ...[
                      TextField(
                        controller: noteContentController,
                        maxLines: 8,
                        decoration: const InputDecoration(
                          labelText: "Texto",
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ] else ...[
                      TextField(
                        controller: descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(labelText: "Descripcion"),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (selectedContainerType == "reminder") ...[
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text("Fecha y hora"),
                        subtitle: Text(
                          reminderAt == null
                              ? "Sin fecha seleccionada"
                              : _formatDateTime(reminderAt!),
                        ),
                        trailing: IconButton(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  final selectedDate = await _pickReminderDateTime(
                                    reminderAt,
                                  );
                                  if (selectedDate == null) return;
                                  setDialogState(() {
                                    reminderAt = selectedDate;
                                  });
                                },
                          icon: const Icon(Icons.edit_calendar_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (selectedContainerType != "notes") ...[
                      TextField(
                        controller: colorController,
                        decoration: const InputDecoration(
                          labelText: "Color",
                          hintText: "blue, green, red...",
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (selectedContainerType == "task_list")
                      SwitchListTile(
                        value: completed,
                        onChanged: isSaving
                            ? null
                            : (value) {
                                setDialogState(() {
                                  completed = value;
                                });
                              },
                        title: const Text("Realizado"),
                        contentPadding: EdgeInsets.zero,
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving ? null : () => Navigator.of(dialogContext).pop(),
                  child: const Text("Cancelar"),
                ),
                FilledButton(
                  onPressed: isSaving ? null : save,
                  child: Text(isSaving ? "Guardando..." : "Guardar"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _deleteTaskList(TaskListItem taskList) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Eliminar contenedor"),
        content: Text(
          "Se eliminara '${taskList.name}' con todo su contenido. Esta accion no se puede deshacer.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _taskApiService.deleteTaskList(taskList.id);
      await _loadTaskLists();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst("Exception: ", ""))),
      );
    }
  }

  Future<void> _deleteTask(TaskItem task, String containerType) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Eliminar ${_itemLabel(containerType)}"),
        content: Text("Se eliminara '${task.title}'."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _taskApiService.deleteTask(task.id);
      await _loadTaskLists();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst("Exception: ", ""))),
      );
    }
  }

  Future<void> _toggleTaskCompleted(TaskItem task, int taskListId, bool value) async {
    try {
      await _taskApiService.updateTask(
        task: TaskItem(
          id: task.id,
          title: task.title,
          description: task.description,
          color: task.color,
          completed: value,
          content: task.content,
          reminderAt: task.reminderAt,
          posX: task.posX,
          posY: task.posY,
          posZ: task.posZ,
          taskListId: taskListId,
        ),
        taskListId: taskListId,
      );
      await _loadTaskLists();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst("Exception: ", ""))),
      );
    }
  }

  Color _colorFromName(String value) {
    switch (value.trim().toLowerCase()) {
      case "red":
        return Colors.red;
      case "green":
        return Colors.green;
      case "yellow":
        return Colors.amber;
      case "purple":
        return Colors.purple;
      case "teal":
        return Colors.teal;
      case "orange":
        return Colors.orange;
      case "pink":
        return Colors.pink;
      case "blue":
      default:
        return Colors.blue;
    }
  }

  Widget _buildTaskCard(TaskListItem taskList, TaskItem task) {
    if (taskList.containerType == "notes") {
      final noteText = task.content.isEmpty ? task.title : task.content;
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.notes_rounded, color: Colors.brown),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                noteText,
                style: const TextStyle(fontSize: 15, height: 1.4),
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == "edit") {
                  _showTaskDialog(initialTaskListId: taskList.id, task: task);
                } else if (value == "delete") {
                  _deleteTask(task, taskList.containerType);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem<String>(value: "edit", child: Text("Editar")),
                PopupMenuItem<String>(value: "delete", child: Text("Eliminar")),
              ],
            ),
          ],
        ),
      );
    }

    if (taskList.containerType == "reminder") {
      return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3E0),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.alarm, color: _colorFromName(task.color)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    task.reminderAt == null
                        ? "Sin fecha"
                        : _formatDateTime(task.reminderAt!),
                    style: const TextStyle(
                      color: Colors.deepOrange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (task.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(task.description),
                  ],
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == "edit") {
                  _showTaskDialog(initialTaskListId: taskList.id, task: task);
                } else if (value == "delete") {
                  _deleteTask(task, taskList.containerType);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem<String>(value: "edit", child: Text("Editar")),
                PopupMenuItem<String>(value: "delete", child: Text("Eliminar")),
              ],
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: task.completed ? const Color(0xFFE8F5E9) : const Color(0xFFF8FAFD),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: task.completed,
            onChanged: (value) {
              if (value == null) return;
              _toggleTaskCompleted(task, taskList.id, value);
            },
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    decoration: task.completed ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  task.description.isEmpty ? "Sin descripcion" : task.description,
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == "edit") {
                _showTaskDialog(initialTaskListId: taskList.id, task: task);
              } else if (value == "delete") {
                _deleteTask(task, taskList.containerType);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(value: "edit", child: Text("Editar")),
              PopupMenuItem<String>(value: "delete", child: Text("Eliminar")),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalItems = _taskLists.fold<int>(
      0,
      (sum, taskList) => sum + taskList.tasks.length,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Mis contenedores"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Actualizar",
            onPressed: _loadTaskLists,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Cerrar sesion",
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showListDialog,
        icon: const Icon(Icons.add_box_outlined),
        label: const Text("Nuevo contenedor"),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF7F1E8), Color(0xFFE4F2FF)],
          ),
        ),
        child: RefreshIndicator(
          onRefresh: _loadTaskLists,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Organiza tareas, recordatorios y notas",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Ahora tienes ${_taskLists.length} contenedores y $totalItems elementos en total.",
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.only(top: 48),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _loadTaskLists,
                        child: const Text("Reintentar"),
                      ),
                    ],
                  ),
                )
              else if (_taskLists.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 60,
                        color: Colors.blueGrey,
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        "Todavia no tienes contenedores",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Empieza creando una lista de tareas, un contenedor de recordatorios o un bloc de notas.",
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: _showListDialog,
                        icon: const Icon(Icons.add),
                        label: const Text("Crear primer contenedor"),
                      ),
                    ],
                  ),
                )
              else
                ..._taskLists.map(
                  (taskList) => Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: _colorFromName(taskList.color).withValues(alpha: 0.35),
                        width: 1.5,
                      ),
                    ),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      collapsedShape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      leading: CircleAvatar(
                        backgroundColor: _colorFromName(taskList.color),
                        child: Icon(
                          _containerIcon(taskList.containerType),
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        taskList.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        "${_containerTypeLabel(taskList.containerType)}${taskList.description.isEmpty ? "" : " • ${taskList.description}"}",
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: "Nuevo elemento",
                            onPressed: () => _showTaskDialog(
                              initialTaskListId: taskList.id,
                            ),
                            icon: const Icon(Icons.add_task),
                          ),
                          IconButton(
                            tooltip: "Editar contenedor",
                            onPressed: () => _showListDialog(taskList: taskList),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          IconButton(
                            tooltip: "Eliminar contenedor",
                            onPressed: () => _deleteTaskList(taskList),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                      children: [
                        if (taskList.tasks.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7F7F7),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              "Este ${_containerTypeLabel(taskList.containerType).toLowerCase()} aun no tiene contenido.",
                            ),
                          )
                        else
                          ...taskList.tasks.map(
                            (task) => _buildTaskCard(taskList, task),
                          ),
                      ],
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
