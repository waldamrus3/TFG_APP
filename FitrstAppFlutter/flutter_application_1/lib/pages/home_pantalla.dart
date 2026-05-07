import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth_theme_controller.dart';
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

class _EditorDialogColors {
  const _EditorDialogColors({
    required this.background,
    required this.surface,
    required this.surface2,
    required this.card,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.textInverse,
    required this.primary,
  });

  final Color background;
  final Color surface;
  final Color surface2;
  final Color card;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color textInverse;
  final Color primary;
}

const _editorLightColors = _EditorDialogColors(
  background: Color(0xFFF7F6F2),
  surface: Color(0xFFF9F8F5),
  surface2: Color(0xFFFBFBF9),
  card: Color(0xF2FBFBF9),
  border: Color(0xFFD4D1CA),
  text: Color(0xFF28251D),
  textMuted: Color(0xFF6E6B64),
  textInverse: Color(0xFFF9F8F4),
  primary: Color(0xFF01696F),
);

const _editorDarkColors = _EditorDialogColors(
  background: Color(0xFF171614),
  surface: Color(0xFF1C1B19),
  surface2: Color(0xFF201F1D),
  card: Color(0xF21C1B19),
  border: Color(0xFF393836),
  text: Color(0xFFE2E0DC),
  textMuted: Color(0xFFA7A39C),
  textInverse: Color(0xFF171614),
  primary: Color(0xFF4F98A3),
);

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
  int _sceneInteractionBlockCount = 0;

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

  bool get _isSceneInteractionBlocked =>
      _isInspectorInteractionActive || _sceneInteractionBlockCount > 0;

  Future<T?> _showSceneBlockingDialog<T>({
    required WidgetBuilder builder,
    bool barrierDismissible = true,
  }) async {
    if (mounted) {
      setState(() {
        _sceneInteractionBlockCount += 1;
      });
    }

    try {
      return await showDialog<T>(
        context: context,
        barrierDismissible: barrierDismissible,
        builder: builder,
      );
    } finally {
      if (mounted) {
        setState(() {
          _sceneInteractionBlockCount =
              (_sceneInteractionBlockCount - 1).clamp(0, 9999);
        });
      }
    }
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

  _EditorDialogColors _editorDialogColors(BuildContext context) {
    final isDarkMode = AuthThemeScope.of(context).isDarkMode;
    return isDarkMode ? _editorDarkColors : _editorLightColors;
  }

  Widget _buildDialogLabel(String label, _EditorDialogColors colors) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: colors.text,
      ),
    );
  }

  InputDecoration _dialogInputDecoration({
    required String hint,
    required IconData icon,
    required _EditorDialogColors colors,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: colors.textMuted.withValues(alpha: 0.75)),
      prefixIcon: Icon(icon, color: colors.textMuted),
      filled: true,
      fillColor: colors.surface2,
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.primary.withValues(alpha: 0.70), width: 1.4),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: colors.border),
      ),
    );
  }

  Widget _buildEditorDialog({
    required BuildContext context,
    required _EditorDialogColors colors,
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Widget> children,
    required bool isSaving,
    required VoidCallback onCancel,
    required VoidCallback onSubmit,
    String submitLabel = "Guardar",
  }) {
    final isDarkMode = AuthThemeScope.of(context).isDarkMode;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: colors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDarkMode ? 0.28 : 0.10),
                blurRadius: 32,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [colors.primary.withValues(alpha: 0.16), colors.surface2],
                        ),
                        border: Border.all(
                          color: colors.primary.withValues(alpha: 0.18),
                        ),
                      ),
                      child: Icon(icon, color: colors.primary, size: 28),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: isSaving ? null : onCancel,
                      borderRadius: BorderRadius.circular(100),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: colors.surface2,
                          shape: BoxShape.circle,
                          border: Border.all(color: colors.border),
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          color: colors.text,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: colors.text,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.4,
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: 28),
                ...children,
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : onSubmit,
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: colors.primary,
                      foregroundColor: colors.textInverse,
                      disabledBackgroundColor: colors.primary.withValues(alpha: 0.60),
                      padding: const EdgeInsets.symmetric(vertical: 17),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: isSaving
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: colors.textInverse,
                            ),
                          )
                        : Text(
                            submitLabel,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: isSaving ? null : onCancel,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.primary,
                      side: BorderSide(color: colors.border),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      "Cancelar",
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showListDialog({TaskListItem? taskList}) async {
    final nameController = TextEditingController(text: taskList?.name ?? "");
    String selectedContainerType = taskList?.containerType ?? "task_list";
    int selectedColorId = _colorChoiceById(
      taskList?.colorId,
      fallbackId: 1,
    ).id;
    bool isSaving = false;

    try {
      await _showSceneBlockingDialog<void>(
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              final colors = _editorDialogColors(context);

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
                      colorId: selectedColorId,
                      containerType: selectedContainerType,
                    );
                  } else {
                    await _taskApiService.updateTaskList(
                      id: taskList.id,
                      name: nameController.text.trim(),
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

              return Theme(
                data: Theme.of(context).copyWith(
                  canvasColor: colors.card,
                ),
                child: _buildEditorDialog(
                  context: context,
                  colors: colors,
                  icon: taskList == null ? Icons.add_box_outlined : Icons.edit_outlined,
                  title: taskList == null ? "Nuevo contenedor" : "Editar contenedor",
                  subtitle:
                      "Define el nombre, el tipo y el color para mantener tu espacio organizado.",
                  isSaving: isSaving,
                  onCancel: () => Navigator.of(dialogContext).pop(),
                  onSubmit: save,
                  children: [
                    _buildDialogLabel("Nombre del contenedor", colors),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nameController,
                      enabled: !isSaving,
                      style: TextStyle(color: colors.text, fontSize: 16),
                      decoration: _dialogInputDecoration(
                        hint: "Escribe un nombre",
                        icon: Icons.label_outline,
                        colors: colors,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _buildDialogLabel("Tipo de contenedor", colors),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: selectedContainerType,
                      dropdownColor: colors.card,
                      style: TextStyle(color: colors.text, fontSize: 16),
                      decoration: _dialogInputDecoration(
                        hint: "Selecciona un tipo",
                        icon: Icons.widgets_outlined,
                        colors: colors,
                      ),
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
                    const SizedBox(height: 18),
                    _buildDialogLabel("Color del contenedor", colors),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      value: selectedColorId,
                      dropdownColor: colors.card,
                      style: TextStyle(color: colors.text, fontSize: 16),
                      decoration: _dialogInputDecoration(
                        hint: "Elige un color",
                        icon: Icons.palette_outlined,
                        colors: colors,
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
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
    }
  }

  Future<void> _showTaskDialog({
    required int initialTaskListId,
    TaskItem? task,
  }) async {
    final titleController = TextEditingController(text: task?.title ?? "");
    final noteContentController = TextEditingController(text: task?.content ?? "");

    bool completed = task?.completed ?? false;
    final selectedTaskListId = task?.taskListId ?? initialTaskListId;
    DateTime? reminderAt = task?.reminderAt;
    bool isSaving = false;

    try {
      await _showSceneBlockingDialog<void>(
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              final colors = _editorDialogColors(context);
              final selectedTaskList = _findTaskListById(selectedTaskListId);
              final selectedColorId = selectedTaskList?.colorId ?? task?.colorId ?? 2;
              final selectedContainerType =
                  selectedTaskList?.containerType ?? "task_list";
              final selectedContainerName = selectedTaskList?.name ?? "contenedor";
              final accentColor = _colorFromId(selectedColorId, fallbackId: 2);

              Future<void> save() async {
                if (selectedTaskList == null) {
                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(
                      content: Text("No se pudo identificar el contenedor de la tarea"),
                    ),
                  );
                  return;
                }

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

              return Theme(
                data: Theme.of(context).copyWith(
                  canvasColor: colors.card,
                  switchTheme: SwitchThemeData(
                    thumbColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return colors.primary;
                      }
                      return colors.textMuted.withValues(alpha: 0.85);
                    }),
                    trackColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.selected)) {
                        return colors.primary.withValues(alpha: 0.35);
                      }
                      return colors.border;
                    }),
                  ),
                ),
                child: _buildEditorDialog(
                  context: context,
                  colors: colors,
                  icon: task == null ? _containerIcon(selectedContainerType) : Icons.edit_note_rounded,
                  title: task == null
                      ? "Nuevo ${_itemLabel(selectedContainerType)}"
                      : "Editar ${_itemLabel(selectedContainerType)}",
                  subtitle:
                      "Mantén el contenido de '$selectedContainerName' con el mismo estilo que tu acceso a la app.",
                  isSaving: isSaving,
                  onCancel: () => Navigator.of(dialogContext).pop(),
                  onSubmit: save,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.30),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: accentColor,
                            child: Icon(
                              _containerIcon(selectedContainerType),
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Contenedor",
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  selectedContainerName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: colors.text,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (selectedContainerType != "notes") ...[
                      _buildDialogLabel(
                        selectedContainerType == "reminder"
                            ? "Titulo del recordatorio"
                            : "Titulo",
                        colors,
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: titleController,
                        enabled: !isSaving,
                        style: TextStyle(color: colors.text, fontSize: 16),
                        decoration: _dialogInputDecoration(
                          hint: selectedContainerType == "reminder"
                              ? "Nombre del recordatorio"
                              : "Nombre de la tarea",
                          icon: selectedContainerType == "reminder"
                              ? Icons.alarm_outlined
                              : Icons.check_circle_outline,
                          colors: colors,
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                    if (selectedContainerType == "notes") ...[
                      _buildDialogLabel("Texto", colors),
                      const SizedBox(height: 8),
                      TextField(
                        controller: noteContentController,
                        enabled: !isSaving,
                        maxLines: 8,
                        style: TextStyle(color: colors.text, fontSize: 16, height: 1.45),
                        decoration: _dialogInputDecoration(
                          hint: "Escribe el contenido de la nota",
                          icon: Icons.notes_rounded,
                          colors: colors,
                        ).copyWith(alignLabelWithHint: true),
                      ),
                      const SizedBox(height: 18),
                    ],
                    if (selectedContainerType == "reminder") ...[
                      _buildDialogLabel("Fecha y hora", colors),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: isSaving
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
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surface2,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: colors.border),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.edit_calendar_outlined,
                                color: colors.textMuted,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      reminderAt == null
                                          ? "Sin fecha seleccionada"
                                          : _formatDateTime(reminderAt!),
                                      style: TextStyle(
                                        color: colors.text,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "Toca para elegir cuando se activará",
                                      style: TextStyle(
                                        color: colors.textMuted,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                    if (selectedContainerType == "task_list")
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: colors.surface2,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: colors.border),
                        ),
                        child: SwitchListTile(
                          value: completed,
                          onChanged: isSaving
                              ? null
                              : (value) {
                                  setDialogState(() {
                                    completed = value;
                                  });
                                },
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                          title: Text(
                            "Realizado",
                            style: TextStyle(
                              color: colors.text,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            "Marca la tarea como completada",
                            style: TextStyle(color: colors.textMuted),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      );
    } finally {
      titleController.dispose();
      noteContentController.dispose();
    }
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

  Future<void> _toggleTaskCompleted(
    TaskItem task,
    int taskListId,
    int taskListColorId,
    bool value,
  ) async {
    try {
      await _taskApiService.updateTask(
        task: TaskItem(
          id: task.id,
          title: task.title,
          colorId: taskListColorId,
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
            Icon(Icons.alarm, color: _colorFromId(taskList.colorId, fallbackId: 2)),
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
              _toggleTaskCompleted(task, taskList.id, taskList.colorId, value);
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
                  interactionBlocked: _isSceneInteractionBlocked,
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
