// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter

import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:js' as js;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

import '../models/task_models.dart';

/// `ThreeHomeScene` es la versión web de la escena principal de Home.
///
/// A diferencia del `stub`, esta implementación sí está preparada
/// para conectarse con una escena externa basada en tecnologías web,
/// probablemente JavaScript y Three.js.
///
/// Su función es actuar como puente entre Flutter y esa escena:
///
/// - le pasa los datos de los contenedores
/// - le indica qué elemento está seleccionado
/// - escucha eventos de selección que vienen desde fuera
/// - controla cuándo la escena está lista para usarse
class ThreeHomeScene extends StatefulWidget {
  const ThreeHomeScene({
    super.key,
    required this.taskLists,
    required this.colorHexById,
    required this.isDarkMode,
    this.selectedContainerId,
    this.onContainerSelected,
    this.interactionBlocked = false,
  });

  /// Lista de contenedores que deben representarse en la escena.
  final List<TaskListItem> taskLists;

  /// Mapa de colores en formato hexadecimal.
  ///
  /// La escena web no usa directamente objetos `Color` de Flutter,
  /// así que necesita los colores en texto, por ejemplo `#69a8ff`.
  final Map<int, String> colorHexById;

  /// Indica si la aplicación está en modo oscuro.
  ///
  /// Esto permite que la escena adapte su aspecto visual al tema actual.
  final bool isDarkMode;

  /// ID del contenedor actualmente seleccionado.
  ///
  /// Sirve para que la escena sepa qué avatar o elemento debe aparecer
  /// marcado como activo.
  final int? selectedContainerId;

  /// Función que Flutter ejecutará cuando la escena externa informe
  /// de una nueva selección.
  final ValueChanged<int?>? onContainerSelected;

  /// Indica si la escena debe bloquear interacciones.
  ///
  /// Se usa, por ejemplo, cuando el usuario está interactuando
  /// con un panel o con un diálogo encima de la escena.
  final bool interactionBlocked;

  @override
  State<ThreeHomeScene> createState() => _ThreeHomeSceneState();
}

/// Estado interno de la escena web.
///
/// Aquí se gestiona la parte más técnica de la integración:
///
/// - IDs únicos para cada vista HTML
/// - registro del elemento HTML embebido en Flutter
/// - acceso a la API JavaScript global
/// - reintentos de inicialización
/// - recepción de eventos desde la escena web
class _ThreeHomeSceneState extends State<ThreeHomeScene> {
  /// Contador usado para generar IDs únicos.
  ///
  /// Esto evita conflictos si hay más de una escena creada
  /// durante la vida de la aplicación.
  static int _viewCounter = 0;

  /// Número máximo de intentos para inicializar la escena externa.
  static const int _maxInitAttempts = 60;

  /// Tiempo de espera entre reintentos de inicialización.
  static const Duration _initRetryDelay = Duration(milliseconds: 120);

  /// ID del elemento HTML que actuará como contenedor de la escena.
  late final String _hostId;

  /// Nombre único del tipo de vista registrado en Flutter web.
  late final String _viewType;

  /// Listener que escuchará eventos de selección enviados desde JavaScript.
  late final html.EventListener _selectionListener;

  /// Temporizador usado para programar reintentos de inicialización.
  Timer? _initRetryTimer;

  /// Indica si la escena ya llegó a inicializarse correctamente al menos una vez.
  bool _sceneReady = false;

  /// Intenta obtener la API global de JavaScript de la escena.
  ///
  /// Se espera que exista una propiedad global llamada `threeHomeScene`.
  ///
  /// Si no existe, devuelve `null`.
  /// Si existe pero no es un objeto JavaScript válido, también devuelve `null`.
  js.JsObject? get _sceneApi {
    if (!js.context.hasProperty('threeHomeScene')) {
      return null;
    }
    final sceneApi = js.context['threeHomeScene'];
    return sceneApi is js.JsObject ? sceneApi : null;
  }

  /// Se ejecuta una vez al crear el widget.
  ///
  /// Aquí se preparan varias cosas importantes:
  ///
  /// - se generan IDs únicos
  /// - se registra la vista HTML que alojará la escena
  /// - se programa el primer intento de inicialización
  /// - se empieza a escuchar el evento de selección emitido por JavaScript
  @override
  void initState() {
    super.initState();
    _viewCounter += 1;
    _hostId = 'three-home-scene-host-$_viewCounter';
    _viewType = 'three-home-scene-view-$_viewCounter';

    /// `registerViewFactory` le dice a Flutter web cómo crear
    /// el elemento HTML real que se incrustará dentro del widget.
    ///
    /// En este caso se crea un `DivElement` vacío que actuará
    /// como contenedor para la escena JavaScript.
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      return html.DivElement()
        ..id = _hostId
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.border = '0'
        ..style.background = 'transparent';
    });

    /// Se espera a que Flutter haya terminado de pintar el primer frame
    /// antes de intentar conectar la escena externa.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureSceneReady();
    });

    /// Este listener recibe los eventos de selección enviados por la escena web.
    ///
    /// La escena externa parece emitir un evento llamado `three-home-select`
    /// con información sobre:
    ///
    /// - qué host emitió el evento
    /// - qué contenedor fue seleccionado
    ///
    /// Si el evento pertenece a este host, se informa a Flutter
    /// llamando a `widget.onContainerSelected`.
    _selectionListener = (event) {
      if (event is! html.CustomEvent) return;
      final detail = event.detail;
      if (detail == null) return;

      dynamic eventHostId;
      dynamic selectedId;

      if (detail is Map) {
        eventHostId = detail['hostId'];
        selectedId = detail['containerId'];
      } else {
        try {
          final detailObject = detail is js.JsObject
              ? detail
              : js.JsObject.fromBrowserObject(detail);
          eventHostId = detailObject['hostId'];
          selectedId = detailObject['containerId'];
        } catch (_) {
          return;
        }
      }

      if (eventHostId != _hostId) return;
      if (selectedId is num) {
        widget.onContainerSelected?.call(selectedId.toInt());
      } else if (selectedId == null) {
        widget.onContainerSelected?.call(null);
      }
    };
    html.window.addEventListener('three-home-select', _selectionListener);
  }

  /// Se ejecuta cuando el widget cambia pero sigue siendo el mismo en pantalla.
  ///
  /// Esto ocurre, por ejemplo, si cambian los datos de los contenedores,
  /// el tema o la selección.
  ///
  /// En ese caso se vuelve a comprobar que la escena esté lista
  /// y se actualiza si hace falta.
  @override
  void didUpdateWidget(covariant ThreeHomeScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureSceneReady();
    });
  }

  /// Limpia recursos cuando el widget desaparece.
  ///
  /// Aquí se:
  ///
  /// - cancela el temporizador de reintentos
  /// - elimina el listener de eventos del navegador
  /// - pide a la escena JavaScript que libere sus recursos
  @override
  void dispose() {
    _initRetryTimer?.cancel();
    html.window.removeEventListener('three-home-select', _selectionListener);
    final sceneApi = _sceneApi;
    if (sceneApi != null) {
      sceneApi.callMethod('dispose', [_hostId]);
    }
    super.dispose();
  }

  /// Intenta inicializar la escena JavaScript.
  ///
  /// Llama al método `init` de la API externa pasando el ID del host
  /// donde debe montarse la escena.
  ///
  /// Devuelve `true` si la inicialización tuvo éxito.
  bool _initScene() {
    final sceneApi = _sceneApi;
    if (sceneApi == null) return false;
    final result = sceneApi.callMethod('init', [_hostId]);
    return result == true;
  }

  /// Envía a la escena externa el estado más reciente.
  ///
  /// Esto incluye:
  ///
  /// - los contenedores serializados
  /// - la selección actual
  /// - el tema
  /// - si la interacción debe estar bloqueada
  void _updateScene() {
    final sceneApi = _sceneApi;
    if (sceneApi == null) return;
    sceneApi.callMethod('update', [_hostId, jsonEncode(_serializeTaskLists())]);
    sceneApi.callMethod('setInteractionBlocked', [_hostId, widget.interactionBlocked]);
  }

  /// Se asegura de que la escena exista y esté lista antes de usarla.
  ///
  /// Si la inicialización todavía no funciona, reintenta varias veces
  /// con una pequeña espera entre intentos.
  ///
  /// Esto es útil porque, en web, a veces el JavaScript externo
  /// todavía no está preparado justo en el primer momento.
  void _ensureSceneReady([int attempt = 0]) {
    _initRetryTimer?.cancel();
    if (!mounted) return;

    final initialized = _initScene();
    if (initialized) {
      _sceneReady = true;
      _updateScene();
      return;
    }

    if (_sceneReady) {
      _updateScene();
      return;
    }

    if (attempt >= _maxInitAttempts) {
      return;
    }

    _initRetryTimer = Timer(_initRetryDelay, () {
      _ensureSceneReady(attempt + 1);
    });
  }

  /// Convierte los datos de Flutter a un mapa simple apto para JSON.
  ///
  /// La escena JavaScript no puede trabajar directamente con objetos Dart,
  /// así que aquí se transforma toda la información a un formato básico
  /// de números, textos, listas y mapas.
  ///
  /// Ese resultado luego se envía con `jsonEncode(...)`.
  Map<String, dynamic> _serializeTaskLists() {
    return {
      'selectedContainerId': widget.selectedContainerId,
      'isDarkMode': widget.isDarkMode,
      'lists': widget.taskLists
          .map(
            (taskList) => {
              'id': taskList.id,
              'name': taskList.name,
              'colorId': taskList.colorId,
              'colorHex': widget.colorHexById[taskList.colorId] ??
                  widget.colorHexById[2] ??
                  '#69a8ff',
              'containerType': taskList.containerType,
              'tasks': taskList.tasks
                  .map(
                    (task) => {
                      'id': task.id,
                      'title': task.title,
                      'content': task.content,
                      'completed': task.completed,
                      'reminderAt': task.reminderAt?.toIso8601String(),
                    },
                  )
                  .toList(),
            },
          )
          .toList(),
    };
  }

  /// Devuelve la vista HTML previamente registrada.
  ///
  /// Flutter mostrará aquí el `DivElement` que actúa como host
  /// para la escena web externa.
  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewType);
  }
}
