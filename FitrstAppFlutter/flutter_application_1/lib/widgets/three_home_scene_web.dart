// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter

import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'dart:js' as js;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

import '../models/task_models.dart';

class ThreeHomeScene extends StatefulWidget {
  const ThreeHomeScene({
    super.key,
    required this.taskLists,
    required this.colorHexById,
    this.selectedContainerId,
    this.onContainerSelected,
    this.interactionBlocked = false,
  });

  final List<TaskListItem> taskLists;
  final Map<int, String> colorHexById;
  final int? selectedContainerId;
  final ValueChanged<int?>? onContainerSelected;
  final bool interactionBlocked;

  @override
  State<ThreeHomeScene> createState() => _ThreeHomeSceneState();
}

class _ThreeHomeSceneState extends State<ThreeHomeScene> {
  static int _viewCounter = 0;
  static const int _maxInitAttempts = 60;
  static const Duration _initRetryDelay = Duration(milliseconds: 120);

  late final String _hostId;
  late final String _viewType;
  late final html.EventListener _selectionListener;
  Timer? _initRetryTimer;
  bool _sceneReady = false;

  js.JsObject? get _sceneApi {
    if (!js.context.hasProperty('threeHomeScene')) {
      return null;
    }
    final sceneApi = js.context['threeHomeScene'];
    return sceneApi is js.JsObject ? sceneApi : null;
  }

  @override
  void initState() {
    super.initState();
    _viewCounter += 1;
    _hostId = 'three-home-scene-host-$_viewCounter';
    _viewType = 'three-home-scene-view-$_viewCounter';

    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      return html.DivElement()
        ..id = _hostId
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.border = '0'
        ..style.background = 'transparent';
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureSceneReady();
    });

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

  @override
  void didUpdateWidget(covariant ThreeHomeScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureSceneReady();
    });
  }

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

  bool _initScene() {
    final sceneApi = _sceneApi;
    if (sceneApi == null) return false;
    final result = sceneApi.callMethod('init', [_hostId]);
    return result == true;
  }

  void _updateScene() {
    final sceneApi = _sceneApi;
    if (sceneApi == null) return;
    sceneApi.callMethod('update', [_hostId, jsonEncode(_serializeTaskLists())]);
    sceneApi.callMethod('setInteractionBlocked', [_hostId, widget.interactionBlocked]);
  }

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

  Map<String, dynamic> _serializeTaskLists() {
    return {
      'selectedContainerId': widget.selectedContainerId,
      'lists': widget.taskLists
          .map(
            (taskList) => {
              'id': taskList.id,
              'name': taskList.name,
              'description': taskList.description,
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
                      'description': task.description,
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

  @override
  Widget build(BuildContext context) {
    return HtmlElementView(viewType: _viewType);
  }
}
