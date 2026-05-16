import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth_theme_controller.dart';
import '../config/app_storage_keys.dart';
import '../models/task_models.dart';
import '../services/task_api_service.dart';
import '../widgets/three_home_scene.dart';
import 'login_pantalla.dart';

part 'home/home_constants.dart';
part 'home/home_helpers.dart';
part 'home/home_dialogs.dart';
part 'home/home_cards.dart';
part 'home/home_panel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _api = TaskApiService();

  bool _loading = true;
  String? _error;
  int? _selectedId;
  bool _panelActive = false;
  int _dialogBlocks = 0;

  List<TaskListItem> _lists = [];
  List<_ColorChoice> _colors = _fallbackColors;

  @override
  void initState() {
    super.initState();
    _loadColors();
    _loadLists();
  }

  Future<void> _loadColors() async {
    try {
      final result = await _api.fetchColors();
      if (!mounted || result.isEmpty) return;

      setState(() {
        _colors = result
            .map((e) => _ColorChoice(
                  e.id,
                  e.name,
                  _colorLabel(e.name),
                  _colorFromName(e.name),
                ))
            .toList();
      });
    } catch (_) {
      if (mounted) {
        setState(() => _colors = _fallbackColors);
      }
    }
  }

  Future<void> _loadLists() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _api.fetchTaskLists();
      if (!mounted) return;

      setState(() {
        _lists = result;
        _selectedId = result.any((e) => e.id == _selectedId) ? _selectedId : null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _err(e);
        _loading = false;
      });
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppStorageKeys.token);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  Future<void> _deleteList(TaskListItem list) async {
    final ok = await _confirm(
      'Eliminar contenedor',
      "Se eliminara '${list.name}' con todo su contenido. Esta accion no se puede deshacer.",
    );

    if (!ok) return;

    try {
      await _api.deleteTaskList(list.id);
      await _loadLists();
    } catch (e) {
      if (mounted) _snack(_err(e));
    }
  }

  Future<void> _deleteTask(TaskItem task, String type) async {
    final ok = await _confirm(
      'Eliminar ${_itemLabel(type)}',
      "Se eliminara '${task.title}'.",
    );

    if (!ok) return;

    try {
      await _api.deleteTask(task.id);
      await _loadLists();
    } catch (e) {
      if (mounted) _snack(_err(e));
    }
  }

  Future<void> _toggleTask(TaskItem task, TaskListItem list, bool value) async {
    final originalTask = _copyTaskForList(task, list);
    final updatedTask = _copyTaskForList(task, list, completed: value);

    _replaceTaskInState(list.id, updatedTask);

    try {
      await _api.updateTask(
        taskListId: list.id,
        task: updatedTask,
      );
    } catch (e) {
      if (!mounted) return;

      final currentTask = _findTask(list.id, task.id);
      if (currentTask?.completed == value) {
        _replaceTaskInState(list.id, originalTask);
      }
      _snack(_err(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final authTheme = AuthThemeScope.of(context);
    final selected = _selectedList;

    return LayoutBuilder(
      builder: (_, constraints) {
        return Scaffold(
          backgroundColor: _bg,
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: _appBar,
            foregroundColor: _text,
            elevation: 0,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Center(child: _themeButton()),
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: 'Cerrar sesion',
                onPressed: _logout,
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showListDialog,
            backgroundColor: _fab,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_box_outlined),
            label: const Text('Nuevo contenedor'),
          ),
          body: Stack(
            children: [
              Positioned.fill(
                child: ThreeHomeScene(
                  taskLists: _lists,
                  colorHexById: _sceneColors(),
                  isDarkMode: authTheme.isDarkMode,
                  selectedContainerId: _selectedId,
                  interactionBlocked: _sceneBlocked,
                  onContainerSelected: (id) {
                    setState(() {
                      _selectedId = id;
                    });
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
                        colors: _overlayGradient,
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
                  child: constraints.maxWidth >= 1100
                      ? _desktop(constraints, selected)
                      : _compact(constraints, selected),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
