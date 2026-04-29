import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task_models.dart';
import '../services/task_api_service.dart';
import '../widgets/three_home_scene.dart';
import 'login_pantalla.dart';

class _ColorChoice {
  const _ColorChoice({
    required this.id,
    required this.name,
    required this.label,
    required this.color,
  });

  final int id;
  final String name;
  final String label;
  final Color color;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TaskApiService _taskApiService = TaskApiService();
  static const List<_ColorChoice> _fallbackColorChoices = <_ColorChoice>[
    _ColorChoice(id: 1, name: "orange", label: "Naranja", color: Colors.orange),
    _ColorChoice(id: 2, name: "blue", label: "Azul", color: Colors.blue),
    _ColorChoice(id: 3, name: "red", label: "Rojo", color: Colors.red),
    _ColorChoice(id: 4, name: "green", label: "Verde", color: Colors.green),
    _ColorChoice(id: 5, name: "yellow", label: "Amarillo", color: Colors.amber),
    _ColorChoice(id: 6, name: "purple", label: "Morado", color: Colors.purple),
    _ColorChoice(id: 7, name: "teal", label: "Turquesa", color: Colors.teal),
    _ColorChoice(id: 8, name: "pink", label: "Rosa", color: Colors.pink),
    _ColorChoice(id: 9, name: "cyan", label: "Cian", color: Colors.cyan),
    _ColorChoice(id: 10, name: "lime", label: "Lima", color: Colors.lime),
    _ColorChoice(id: 11, name: "indigo", label: "Indigo", color: Colors.indigo),
    _ColorChoice(id: 12, name: "brown", label: "Marron", color: Colors.brown),
    _ColorChoice(id: 13, name: "gray", label: "Gris", color: Colors.blueGrey),
    _ColorChoice(id: 14, name: "black", label: "Negro", color: Colors.black),
  ];

  bool _isLoading = true;
  String? _errorMessage;
  List<TaskListItem> _taskLists = <TaskListItem>[];
  List<_ColorChoice> _availableColors = _fallbackColorChoices;
  int? _selectedTaskListId;
  bool _isInspectorInteractionActive = false;

  @override
  void initState() {
    super.initState();
    _loadColors();
    _loadTaskLists();
  }

  Future<void> _loadColors() async {
    try {
      final colors = await _taskApiService.fetchColors();
      if (!mounted || colors.isEmpty) return;

      setState(() {
        _availableColors = colors
            .map(
              (color) => _ColorChoice(
                id: color.id,
                name: color.name,
                label: _colorLabel(color.name),
                color: _materialColorFromName(color.name),
              ),
            )
            .toList();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _availableColors = _fallbackColorChoices;
      });
    }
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
        if (taskLists.isEmpty) {
          _selectedTaskListId = null;
        } else if (!taskLists.any((taskList) => taskList.id == _selectedTaskListId)) {
          _selectedTaskListId = null;
        }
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

  void _selectTaskList(int id) {
    if (_selectedTaskListId == id) return;
    setState(() {
      _selectedTaskListId = id;
    });
  }

  void _handleContainerSelection(int? id) {
    if (id == null) {
      if (_selectedTaskListId == null) return;
      setState(() {
        _selectedTaskListId = null;
      });
      return;
    }

    _selectTaskList(id);
  }

  void _setInspectorInteractionActive(bool value) {
    if (_isInspectorInteractionActive == value) return;
    setState(() {
      _isInspectorInteractionActive = value;
    });
  }

  List<TaskListItem> _orderedTaskLists() {
    final taskLists = List<TaskListItem>.from(_taskLists);
    taskLists.sort((a, b) {
      if (a.id == _selectedTaskListId) return -1;
      if (b.id == _selectedTaskListId) return 1;
      return a.id.compareTo(b.id);
    });
    return taskLists;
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

  String _colorLabel(String value) {
    switch (value.trim().toLowerCase()) {
      case "red":
        return "Rojo";
      case "green":
        return "Verde";
      case "yellow":
        return "Amarillo";
      case "purple":
        return "Morado";
      case "teal":
        return "Turquesa";
      case "orange":
        return "Naranja";
      case "pink":
        return "Rosa";
      case "cyan":
        return "Cian";
      case "lime":
        return "Lima";
      case "indigo":
        return "Indigo";
      case "brown":
        return "Marron";
      case "gray":
        return "Gris";
      case "black":
        return "Negro";
      case "blue":
      default:
        return "Azul";
    }
  }

  Color _materialColorFromName(String value) {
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
      case "cyan":
        return Colors.cyan;
      case "lime":
        return Colors.lime;
      case "indigo":
        return Colors.indigo;
      case "brown":
        return Colors.brown;
      case "gray":
        return Colors.blueGrey;
      case "black":
        return Colors.black;
      case "blue":
      default:
        return Colors.blue;
    }
  }

  _ColorChoice _colorChoiceById(int? colorId, {int fallbackId = 2}) {
    if (colorId != null) {
      for (final choice in _availableColors) {
        if (choice.id == colorId) {
          return choice;
        }
      }
    }

    for (final choice in _availableColors) {
      if (choice.id == fallbackId) {
        return choice;
      }
    }

    return _availableColors.first;
  }

  Color _colorFromId(int? colorId, {int fallbackId = 2}) {
    return _colorChoiceById(colorId, fallbackId: fallbackId).color;
  }

  String _hexFromColor(Color color) {
    final rgb = color.toARGB32() & 0x00FFFFFF;
    return "#${rgb.toRadixString(16).padLeft(6, "0")}";
  }

  Map<int, String> _sceneColorHexById() {
    return {
      for (final choice in _availableColors) choice.id: _hexFromColor(choice.color),
    };
  }

  Future<void> _showListDialog({TaskListItem? taskList}) async {
    final nameController = TextEditingController(text: taskList?.name ?? "");
    String selectedContainerType = taskList?.containerType ?? "task_list";
    int selectedColorId = _colorChoiceById(
      taskList?.colorId,
      fallbackId: 1,
    ).id;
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
                    description: "",
                    colorId: selectedColorId,
                    containerType: selectedContainerType,
                  );
                } else {
                  await _taskApiService.updateTaskList(
                    id: taskList.id,
                    name: nameController.text.trim(),
                    description: taskList.description,
                    colorId: selectedColorId,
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
                      value: selectedContainerType,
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
                    DropdownButtonFormField<int>(
                      value: selectedColorId,
                      decoration: const InputDecoration(
                        labelText: "Color del contenedor",
                      ),
                      items: _availableColors.map((choice) {
                        return DropdownMenuItem<int>(
                          value: choice.id,
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 8,
                                backgroundColor: choice.color,
                              ),
                              const SizedBox(width: 10),
                              Text(choice.label),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: isSaving
                          ? null
                          : (value) {
                              if (value == null) return;
                              setDialogState(() {
                                selectedColorId = value;
                              });
                            },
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
    final noteContentController = TextEditingController(text: task?.content ?? "");

    bool completed = task?.completed ?? false;
    int selectedTaskListId = task?.taskListId ?? initialTaskListId;
    int selectedColorId = _colorChoiceById(
      task?.colorId,
      fallbackId: 2,
    ).id;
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
                    colorId: selectedColorId,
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
                      colorId: selectedColorId,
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
                      value: selectedTaskListId,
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
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          selectedContainerType == "reminder"
                              ? "Color del recordatorio"
                              : "Color de la tarea",
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _colorChoiceById(
                            selectedColorId,
                            fallbackId: 2,
                          ).color.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _colorChoiceById(
                              selectedColorId,
                              fallbackId: 2,
                            ).color.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Builder(
                          builder: (context) {
                            final selectedChoice = _colorChoiceById(
                              selectedColorId,
                              fallbackId: 2,
                            );
                            return Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: selectedChoice.color,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  selectedChoice.label,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _availableColors.map((choice) {
                          final isSelected = choice.id == selectedColorId;
                          return ChoiceChip(
                            label: Text(choice.label),
                            selected: isSelected,
                            avatar: CircleAvatar(
                              radius: 10,
                              backgroundColor: choice.color,
                            ),
                            selectedColor: choice.color.withValues(alpha: 0.22),
                            side: BorderSide(
                              color: isSelected
                                  ? choice.color
                                  : choice.color.withValues(alpha: 0.35),
                            ),
                            onSelected: isSaving
                                ? null
                                : (_) {
                                    setDialogState(() {
                                      selectedColorId = choice.id;
                                    });
                                  },
                          );
                        }).toList(),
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
          colorId: task.colorId,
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
            Icon(Icons.alarm, color: _colorFromId(task.colorId, fallbackId: 2)),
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

  Future<void> _showContainerDetailsDialog(TaskListItem taskList) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 720, maxHeight: 760),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0E1830), Color(0xFF15233F)],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: _colorFromId(taskList.colorId, fallbackId: 1)
                    .withValues(alpha: 0.55),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x55000000),
                  blurRadius: 32,
                  offset: Offset(0, 24),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: _colorFromId(taskList.colorId, fallbackId: 1),
                      child: Icon(
                        _containerIcon(taskList.containerType),
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            taskList.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "${_containerTypeLabel(taskList.containerType)} | ${taskList.tasks.length} elementos",
                            style: const TextStyle(
                              color: Color(0xFF9FB0D0),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
                if (taskList.description.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    taskList.description,
                    style: const TextStyle(
                      color: Color(0xFFD8E2F6),
                      height: 1.5,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Expanded(
                  child: taskList.tasks.isEmpty
                      ? Center(
                          child: Text(
                            "Este contenedor aun no tiene contenido.",
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.72),
                              fontSize: 16,
                            ),
                          ),
                        )
                      : ListView.separated(
                          itemCount: taskList.tasks.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final task = taskList.tasks[index];
                            return _buildContainerDetailItem(taskList, task);
                          },
                        ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text(
                        "Cerrar",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        _showTaskDialog(initialTaskListId: taskList.id);
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: _colorFromId(taskList.colorId, fallbackId: 1),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text("Nuevo elemento"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showContainersOverviewDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final orderedTaskLists = _orderedTaskLists();

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 860, maxHeight: 760),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xF0141C31),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x66000000),
                  blurRadius: 36,
                  offset: Offset(0, 24),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Contenedores",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Pulsa un avatar en la escena o gestiona aqui tus contenedores.",
                            style: TextStyle(
                              color: Color(0xFF9FB0D0),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: orderedTaskLists.isEmpty
                      ? Center(
                          child: Text(
                            "Todavia no tienes contenedores.",
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.74),
                              fontSize: 16,
                            ),
                          ),
                        )
                      : ListView(
                          children: orderedTaskLists.map(_buildContainerCard).toList(),
                        ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text(
                        "Cerrar",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                    const Spacer(),
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        _showListDialog();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF4C8DFF),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text("Nuevo contenedor"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildContainerDetailItem(TaskListItem taskList, TaskItem task) {
    if (taskList.containerType == "notes") {
      final content = task.content.isEmpty ? task.title : task.content;
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Nota",
              style: TextStyle(
                color: Color(0xFF9FB0D0),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              content,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ],
        ),
      );
    }

    if (taskList.containerType == "reminder") {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              task.reminderAt == null
                  ? "Sin fecha"
                  : _formatDateTime(task.reminderAt!),
              style: const TextStyle(
                color: Color(0xFFFFB38A),
                fontWeight: FontWeight.w700,
              ),
            ),
            if (task.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                task.description,
                style: const TextStyle(
                  color: Color(0xFFD8E2F6),
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            task.completed ? Icons.check_circle : Icons.radio_button_unchecked,
            color: task.completed ? const Color(0xFF67F2AA) : Colors.white70,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    decoration: task.completed ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (task.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    task.description,
                    style: const TextStyle(
                      color: Color(0xFFD8E2F6),
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroPanel(int totalItems) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xCC13213B), Color(0xAA091223)],
        ),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 30,
            offset: Offset(0, 20),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              "THREE HOME",
              style: TextStyle(
                color: Color(0xFF9AC7FF),
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            "Tu espacio 3D para tareas, recordatorios y notas",
            style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            "El fondo usa una escena Three.js inspirada en la home demo y representa tus contenedores en orbita.",
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 15,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _buildMetricChip("Contenedores", _taskLists.length.toString()),
              _buildMetricChip("Elementos", totalItems.toString()),
              _buildMetricChip(
                "Estado",
                _isLoading ? "Cargando" : (_errorMessage == null ? "Activo" : "Error"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManagementPanel() {
    final orderedTaskLists = _orderedTaskLists();
    final selectedTaskList = _selectedTaskListId == null
        ? null
        : _findTaskListById(_selectedTaskListId!);
    final selectionSubtitle = selectedTaskList == null
        ? "Gestiona lo que ves flotando en la escena"
        : "Seleccionado: ${selectedTaskList.name}";

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xB0121729),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 26,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Panel de control",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        selectionSubtitle,
                        style: TextStyle(
                          color: Color(0xFF9AA8C7),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _loadTaskLists,
                  tooltip: "Actualizar datos",
                  icon: const Icon(Icons.sync_rounded, color: Colors.white),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0x26FFFFFF)),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadTaskLists,
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.only(top: 48),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_errorMessage != null)
                    _buildPanelMessage(
                      icon: Icons.error_outline,
                      title: "No se pudo cargar el entorno",
                      body: _errorMessage!,
                      actionLabel: "Reintentar",
                      onPressed: _loadTaskLists,
                    )
                  else if (_taskLists.isEmpty)
                    _buildPanelMessage(
                      icon: Icons.wb_twilight_outlined,
                      title: "Aun no hay elementos en orbita",
                      body: "Crea tu primer contenedor y lo veras aparecer en el entorno 3D.",
                      actionLabel: "Crear contenedor",
                      onPressed: _showListDialog,
                    )
                  else
                    ...orderedTaskLists.map(_buildContainerCard),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanelMessage({
    required IconData icon,
    required String title,
    required String body,
    required String actionLabel,
    required VoidCallback onPressed,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Icon(icon, size: 44, color: Colors.white70),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFB7C0D8), height: 1.5),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF4C8DFF),
              foregroundColor: Colors.white,
            ),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
  }

  Widget _buildContainerCard(TaskListItem taskList) {
    final isSelected = taskList.id == _selectedTaskListId;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: isSelected ? 0.12 : 0.06),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: _colorFromId(taskList.colorId, fallbackId: 1).withValues(
            alpha: isSelected ? 0.75 : 0.38,
          ),
        ),
      ),
      child: ExpansionTile(
        key: ValueKey('container-${taskList.id}-$isSelected'),
        initiallyExpanded: isSelected,
        tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        iconColor: Colors.white,
        collapsedIconColor: Colors.white70,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        onExpansionChanged: (isExpanded) {
          if (isExpanded) {
            _selectTaskList(taskList.id);
          }
        },
        leading: CircleAvatar(
          backgroundColor: _colorFromId(taskList.colorId, fallbackId: 1),
          child: Icon(_containerIcon(taskList.containerType), color: Colors.white),
        ),
        title: Text(
          taskList.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          "${_containerTypeLabel(taskList.containerType)} • ${taskList.tasks.length} items",
          style: const TextStyle(color: Color(0xFF9FB0D0)),
        ),
        trailing: Wrap(
          spacing: 2,
          children: [
            IconButton(
              tooltip: "Nuevo elemento",
              onPressed: () => _showTaskDialog(initialTaskListId: taskList.id),
              icon: const Icon(Icons.add_task, color: Colors.white),
            ),
            IconButton(
              tooltip: "Editar contenedor",
              onPressed: () => _showListDialog(taskList: taskList),
              icon: const Icon(Icons.edit_outlined, color: Colors.white),
            ),
            IconButton(
              tooltip: "Eliminar contenedor",
              onPressed: () => _deleteTaskList(taskList),
              icon: const Icon(Icons.delete_outline, color: Colors.white),
            ),
          ],
        ),
        children: [
          if (taskList.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  taskList.description,
                  style: const TextStyle(color: Color(0xFFB7C0D8)),
                ),
              ),
            ),
          if (taskList.tasks.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                "Este ${_containerTypeLabel(taskList.containerType).toLowerCase()} aun no tiene contenido.",
                style: const TextStyle(color: Color(0xFFD4DCF0)),
              ),
            )
          else
            ...taskList.tasks.map((task) => _buildTaskCard(taskList, task)),
        ],
      ),
    );
  }

  Widget _buildSelectedContainerPanel({required bool compact}) {
    final selectedTaskList = _selectedTaskListId == null
        ? null
        : _findTaskListById(_selectedTaskListId!);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xE6141C31),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55000000),
            blurRadius: 32,
            offset: Offset(0, 20),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_errorMessage != null)
            Expanded(
              child: _buildPanelMessage(
                icon: Icons.error_outline,
                title: "No se pudo cargar el contenedor",
                body: _errorMessage!,
                actionLabel: "Reintentar",
                onPressed: _loadTaskLists,
              ),
            )
          else if (_taskLists.isEmpty)
            Expanded(
              child: _buildPanelMessage(
                icon: Icons.inbox_outlined,
                title: "No hay contenedores",
                body: "Crea uno nuevo y aparecera en la escena para poder seleccionarlo.",
                actionLabel: "Crear contenedor",
                onPressed: _showListDialog,
              ),
            )
          else if (selectedTaskList == null)
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.touch_app_outlined,
                        size: 42,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        "Selecciona un avatar",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        compact
                            ? "Pulsa un avatar para ver su contenedor."
                            : "Haz clic en cualquier avatar de la escena para abrir aqui su contenedor y editar su contenido.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.74),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: _colorFromId(selectedTaskList.colorId, fallbackId: 1),
                  child: Icon(
                    _containerIcon(selectedTaskList.containerType),
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedTaskList.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${_containerTypeLabel(selectedTaskList.containerType)} | ${selectedTaskList.tasks.length} elementos",
                        style: const TextStyle(
                          color: Color(0xFF9FB0D0),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (selectedTaskList.description.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                selectedTaskList.description,
                style: const TextStyle(
                  color: Color(0xFFD8E2F6),
                  height: 1.5,
                ),
              ),
            ],
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: () => _showTaskDialog(initialTaskListId: selectedTaskList.id),
                  style: FilledButton.styleFrom(
                    backgroundColor: _colorFromId(selectedTaskList.colorId, fallbackId: 1),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text("Nuevo elemento"),
                ),
                OutlinedButton.icon(
                  onPressed: () => _showListDialog(taskList: selectedTaskList),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.28),
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text("Editar"),
                ),
                OutlinedButton.icon(
                  onPressed: () => _deleteTaskList(selectedTaskList),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFFB4B4),
                    side: const BorderSide(color: Color(0x55FF8A8A)),
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text("Eliminar"),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Divider(height: 1, color: Color(0x26FFFFFF)),
            const SizedBox(height: 18),
            Expanded(
              child: selectedTaskList.tasks.isEmpty
                  ? Center(
                      child: Text(
                        "Este contenedor aun no tiene contenido.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.74),
                          fontSize: 16,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: selectedTaskList.tasks.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final task = selectedTaskList.tasks[index];
                        return _buildTaskCard(selectedTaskList, task);
                      },
                    ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInteractiveSelectedContainerPanel({required bool compact}) {
    return MouseRegion(
      onEnter: (_) => _setInspectorInteractionActive(true),
      onExit: (_) => _setInspectorInteractionActive(false),
      child: Listener(
        onPointerDown: (_) => _setInspectorInteractionActive(true),
        onPointerCancel: (_) => _setInspectorInteractionActive(false),
        child: _buildSelectedContainerPanel(compact: compact),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalItems = _taskLists.fold<int>(
      0,
      (sum, taskList) => sum + taskList.tasks.length,
    );
    final selectedTaskList = _selectedTaskListId == null
        ? null
        : _findTaskListById(_selectedTaskListId!);

    return LayoutBuilder(
      builder: (context, constraints) {
        return Scaffold(
          backgroundColor: const Color(0xFF050816),
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: const Text("Orbit Home"),
            backgroundColor: Colors.black.withValues(alpha: 0.16),
            foregroundColor: Colors.white,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: "Cerrar sesion",
                onPressed: _cerrarSesion,
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showListDialog,
            backgroundColor: const Color(0xFF4C8DFF),
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_box_outlined),
            label: const Text("Nuevo contenedor"),
          ),
          body: Stack(
            children: [
              Positioned.fill(
                child: ThreeHomeScene(
                  taskLists: _taskLists,
                  colorHexById: _sceneColorHexById(),
                  selectedContainerId: _selectedTaskListId,
                  interactionBlocked: _isInspectorInteractionActive,
                  onContainerSelected: (id) {
                    _handleContainerSelection(id);
                  },
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF030712).withValues(alpha: 0.30),
                          const Color(0xFF06142C).withValues(alpha: 0.08),
                          const Color(0xFF02040A).withValues(alpha: 0.36),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
                  child: constraints.maxWidth >= 1100
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 14,
                                    runSpacing: 14,
                                    children: [
                                      Container(
                                        width: 420,
                                        padding: const EdgeInsets.all(18),
                                        decoration: BoxDecoration(
                                          color: const Color(0xAA091223),
                                          borderRadius: BorderRadius.circular(22),
                                          border: Border.all(
                                            color: Colors.white.withValues(alpha: 0.12),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              "Entorno 3D",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 20,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              "Haz clic en un avatar para mostrar su contenedor a la derecha. Arrastra para orbitar la camara y usa la rueda para zoom.",
                                              style: TextStyle(
                                                color: Colors.white.withValues(alpha: 0.76),
                                                height: 1.45,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 14,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xAA091223),
                                          borderRadius: BorderRadius.circular(22),
                                          border: Border.all(
                                            color: Colors.white.withValues(alpha: 0.12),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.account_tree_outlined,
                                              color: Color(0xFF9AC7FF),
                                            ),
                                            const SizedBox(width: 10),
                                            Text(
                                              "${_taskLists.length} contenedores",
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            Text(
                                              "$totalItems elementos",
                                              style: const TextStyle(
                                                color: Color(0xFF9FB0D0),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (selectedTaskList != null)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 14,
                                          ),
                                          decoration: BoxDecoration(
                                            color: _colorFromId(
                                              selectedTaskList.colorId,
                                              fallbackId: 1,
                                            ).withValues(alpha: 0.22),
                                            borderRadius: BorderRadius.circular(22),
                                            border: Border.all(
                                              color: _colorFromId(
                                                selectedTaskList.colorId,
                                                fallbackId: 1,
                                              ).withValues(alpha: 0.55),
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                _containerIcon(selectedTaskList.containerType),
                                                color: Colors.white,
                                              ),
                                              const SizedBox(width: 10),
                                              Text(
                                                selectedTaskList.name,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  ),
                                  const Spacer(),
                                  Align(
                                    alignment: Alignment.bottomLeft,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 14,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xB0091120),
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                          color: Colors.white.withValues(alpha: 0.10),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.auto_awesome,
                                            color: Color(0xFFFFB38A),
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            _errorMessage == null
                                                ? "Selecciona un avatar para abrir su contenedor"
                                                : _errorMessage!,
                                            style: TextStyle(
                                              color: Colors.white.withValues(alpha: 0.86),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (selectedTaskList != null) ...[
                              const SizedBox(width: 24),
                              SizedBox(
                                width: constraints.maxWidth >= 1400 ? 430 : 380,
                                child: _buildInteractiveSelectedContainerPanel(
                                  compact: false,
                                ),
                              ),
                            ],
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 14,
                              runSpacing: 14,
                              children: [
                                Container(
                                  width: constraints.maxWidth > 720 ? 420 : null,
                                  padding: const EdgeInsets.all(18),
                                  decoration: BoxDecoration(
                                    color: const Color(0xAA091223),
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.12),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Entorno 3D",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        "Pulsa un avatar para ver su contenedor y editarlo desde el panel inferior.",
                                        style: TextStyle(
                                          color: Colors.white.withValues(alpha: 0.76),
                                          height: 1.45,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xAA091223),
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.12),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.account_tree_outlined,
                                        color: Color(0xFF9AC7FF),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        "${_taskLists.length} contenedores",
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Text(
                                        "$totalItems elementos",
                                        style: const TextStyle(color: Color(0xFF9FB0D0)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Spacer(),
                            if (selectedTaskList != null)
                              SizedBox(
                                height: constraints.maxHeight * 0.48,
                                width: double.infinity,
                                child: _buildInteractiveSelectedContainerPanel(
                                  compact: true,
                                ),
                              ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
