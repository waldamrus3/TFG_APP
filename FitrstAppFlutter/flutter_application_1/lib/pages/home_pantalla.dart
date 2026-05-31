import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth_theme_controller.dart';
import '../config/app_storage_keys.dart';
import '../models/task_models.dart';
import '../services/task_api_service.dart';
import '../widgets/three_home_scene.dart';
import 'login_pantalla.dart';

/// Estos archivos `part` forman una sola unidad con `home_pantalla.dart`.
///
/// Aunque estén separados físicamente en varios ficheros,
/// todos pertenecen a la misma pantalla Home.
///
/// Se separan por organización:
///
/// - `home_constants.dart`: constantes, colores y valores calculados
/// - `home_helpers.dart`: funciones auxiliares
/// - `home_dialogs.dart`: ventanas emergentes y formularios
/// - `home_cards.dart`: tarjetas de tareas, notas y recordatorios
/// - `home_panel.dart`: panel principal y distribución visual
part 'home/home_constants.dart';
part 'home/home_helpers.dart';
part 'home/home_dialogs.dart';
part 'home/home_cards.dart';
part 'home/home_panel.dart';

/// `HomePage` es la pantalla principal de la aplicación una vez
/// que el usuario ha iniciado sesión.
///
/// Es un `StatefulWidget` porque su contenido cambia con el tiempo.
///
/// Por ejemplo, esta pantalla necesita actualizarse cuando:
///
/// - se cargan contenedores desde la API
/// - el usuario selecciona un avatar
/// - se crea, edita o elimina contenido
/// - cambia el modo claro u oscuro
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

/// Esta clase guarda el estado vivo de la pantalla Home.
///
/// Aquí se almacenan los datos temporales que la interfaz necesita
/// para saber qué mostrar en cada momento.
///
/// También se definen las acciones principales de la pantalla:
///
/// - cargar colores y contenedores
/// - cerrar sesión
/// - borrar tareas o contenedores
/// - marcar tareas como completadas
/// - construir la interfaz visual
class _HomePageState extends State<HomePage> {
  /// Servicio encargado de hablar con la API de tareas.
  ///
  /// Gracias a este objeto, la pantalla puede pedir datos al servidor
  /// y enviar cambios cuando el usuario modifica algo.
  final _api = TaskApiService();

  /// Indica si la pantalla está cargando datos.
  ///
  /// Mientras sea `true`, la interfaz puede mostrar indicadores de carga.
  bool _loading = true;

  /// Guarda un posible mensaje de error.
  ///
  /// Si ocurre algún problema al cargar o actualizar datos,
  /// aquí se almacena el texto del error para poder mostrarlo.
  String? _error;

  /// Guarda el ID del contenedor seleccionado actualmente.
  ///
  /// No se guarda el objeto completo, solo su identificador.
  /// Cuando haga falta, se puede recuperar el contenedor real a partir de ese ID.
  int? _selectedId;

  /// Indica si el panel lateral o inferior está siendo usado.
  ///
  /// Esto ayuda a bloquear ciertas interacciones con la escena 3D
  /// mientras el usuario está interactuando con el panel.
  bool _panelActive = false;

  /// Cuenta cuántos diálogos hay abiertos.
  ///
  /// Se usa para saber si la escena debe quedar bloqueada
  /// mientras hay ventanas emergentes en pantalla.
  int _dialogBlocks = 0;

  /// Lista principal de contenedores cargados en la pantalla.
  ///
  /// Cada contenedor puede incluir tareas, notas o recordatorios.
  List<TaskListItem> _lists = [];

  /// Lista de colores disponibles para la interfaz.
  ///
  /// Empieza usando colores de respaldo y luego puede sustituirse
  /// por los colores cargados desde la API.
  List<_ColorChoice> _colors = _fallbackColors;

  /// Pequeño envoltorio de `setState`.
  ///
  /// Se creó para poder actualizar el estado también desde extensiones
  /// como `home_helpers.dart` o `home_panel.dart`, donde llamar a `setState`
  /// directamente da problemas.
  void _updateState(VoidCallback fn) {
    setState(fn);
  }

  /// Se ejecuta una vez cuando la pantalla se crea.
  ///
  /// Aquí se lanzan las primeras cargas necesarias para que Home funcione:
  ///
  /// - cargar la lista de colores
  /// - cargar la lista de contenedores
  @override
  void initState() {
    super.initState();
    _loadColors();
    _loadLists();
  }

  /// Carga los colores disponibles desde la API.
  ///
  /// Si la llamada funciona, transforma los datos recibidos
  /// en objetos `_ColorChoice` que la interfaz puede usar fácilmente.
  ///
  /// Si algo falla, usa `_fallbackColors` para que la app
  /// siga funcionando igualmente.
  ///
  /// `mounted` se comprueba para evitar actualizar la pantalla
  /// si esta ya no existe.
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

  /// Carga todos los contenedores y su contenido desde la API.
  ///
  /// Antes de empezar:
  ///
  /// - activa el estado de carga
  /// - limpia errores anteriores
  ///
  /// Si la petición sale bien:
  ///
  /// - guarda la nueva lista de contenedores
  /// - mantiene la selección si ese contenedor sigue existiendo
  /// - desactiva el estado de carga
  ///
  /// Si falla:
  ///
  /// - guarda el error en texto
  /// - quita el estado de carga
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

  /// Cierra la sesión del usuario actual.
  ///
  /// Para ello elimina el token guardado en `SharedPreferences`
  /// y después lleva al usuario de vuelta a la pantalla de login.
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppStorageKeys.token);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  /// Elimina un contenedor completo.
  ///
  /// Antes de borrarlo, pide confirmación al usuario porque esta acción
  /// también elimina todo lo que haya dentro del contenedor.
  ///
  /// Si el usuario confirma:
  ///
  /// - llama a la API para borrarlo
  /// - vuelve a cargar la lista de contenedores
  ///
  /// Si falla, muestra un mensaje en la parte inferior.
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

  /// Elimina una tarea, nota o recordatorio.
  ///
  /// Igual que en `_deleteList(...)`, primero se pide confirmación.
  ///
  /// Después, si todo sale bien, se recarga la información de la pantalla
  /// para reflejar el cambio.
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

  /// Marca una tarea como completada o pendiente.
  ///
  /// Esta función usa una estrategia muy útil en interfaces modernas:
  /// primero actualiza la pantalla al instante y luego intenta guardar
  /// ese cambio en la API.
  ///
  /// Esto hace que la app se sienta más rápida.
  ///
  /// Si la API falla, se intenta restaurar la tarea a su estado original
  /// para que los datos visuales no queden incorrectos.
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

  /// Construye la interfaz visual completa de la pantalla Home.
  ///
  /// La pantalla se compone de varias capas:
  ///
  /// - la escena 3D de fondo
  /// - una capa de gradiente para dar ambiente visual
  /// - el contenido principal seguro dentro de `SafeArea`
  ///
  /// También decide si debe usar la distribución de escritorio
  /// o la distribución compacta según el ancho disponible.
  @override
  Widget build(BuildContext context) {
    final authTheme = AuthThemeScope.of(context);
    final selected = _selectedList;

    return LayoutBuilder(
      builder: (_, constraints) {
        return Scaffold(
          backgroundColor: _bg,
          extendBodyBehindAppBar: true,
          /// Barra superior con acciones globales de la pantalla.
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
          /// Botón principal para crear un nuevo contenedor.
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showListDialog,
            backgroundColor: _fab,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_box_outlined),
            label: const Text('Nuevo contenedor'),
          ),
          /// `Stack` permite colocar varias capas una encima de otra.
          body: Stack(
            fit: StackFit.expand,
            children: [
              /// Escena 3D de fondo con los avatares o contenedores visuales.
              Positioned.fill(
                child: ThreeHomeScene(
                  taskLists: _lists,
                  colorHexById: _sceneColors(),
                  isDarkMode: authTheme.isDarkMode,
                  selectedContainerId: _selectedId,
                  interactionBlocked: _sceneBlocked,
                  onContainerSelected: (id) {
                    /// Cuando el usuario pulsa un avatar, se guarda su ID
                    /// para abrir ese contenedor en el panel.
                    setState(() {
                      _selectedId = id;
                    });
                  },
                ),
              ),
              /// Capa visual decorativa que añade un gradiente por encima
              /// de la escena sin bloquear la interacción.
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
              /// Contenido principal adaptado a zonas seguras de pantalla,
              /// evitando solaparse con barras del sistema.
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 26),
                  /// Si hay mucho ancho, usa el diseño de escritorio.
                  ///
                  /// Si no, usa el diseño compacto para móvil o pantallas pequeñas.
                  child: constraints.maxWidth >= 1220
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
