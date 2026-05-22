part of '../home_pantalla.dart';

/// Esta extensión añade funciones auxiliares a la clase `_HomePageState`.
///
/// Una extensión sirve para separar código en otro archivo sin crear una clase nueva.
/// En este caso, estas funciones ayudan a que `home_pantalla.dart` no quede tan grande.
///
/// Todas estas funciones pertenecen a la pantalla Home, pero están agrupadas aquí
/// porque son "ayudantes": formatean datos, buscan elementos, muestran diálogos,
/// convierten colores, actualizan tareas, etc.
extension _HomeHelpers on _HomePageState {
  
  /// Convierte un error en texto limpio.
  ///
  /// A veces, cuando ocurre un error, Dart lo muestra así:
  ///
  /// Exception: Algo salió mal
  ///
  /// Esta función elimina la parte `"Exception: "` para que al usuario
  /// solo se le enseñe:
  ///
  /// Algo salió mal
  ///
  /// Se usa para mostrar mensajes de error más bonitos y fáciles de leer.
  String _err(Object e) => e.toString().replaceFirst('Exception: ', '');

  /// Muestra un mensaje pequeño en la parte inferior de la pantalla.
  ///
  /// Esto se llama SnackBar.
  ///
  /// Sirve para avisar al usuario de algo sin abrir una ventana nueva.
  /// Por ejemplo:
  ///
  /// - "Tarea creada"
  /// - "Error al guardar"
  /// - "Cambios actualizados"
  ///
  /// `ScaffoldMessenger.of(context)` busca la pantalla actual.
  /// `showSnackBar(...)` muestra el aviso.
  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  /// Devuelve el nombre visible de un tipo de contenedor.
  ///
  /// Por ejemplo, internamente la app puede guardar un tipo como:
  ///
  /// task_list
  ///
  /// Pero al usuario se le quiere enseñar algo más bonito, como:
  ///
  /// Lista de tareas
  ///
  /// `_typeLabels` es un mapa donde se guardan esas traducciones.
  ///
  /// Si no encuentra el tipo recibido, usa por defecto `task_list`.
  /// Esto evita errores si llega un tipo desconocido.
  String _typeLabel(String type) => _typeLabels[type] ?? _typeLabels['task_list']!;

  /// Devuelve el nombre visible de un elemento según su tipo.
  ///
  /// Es parecido a `_typeLabel`, pero este parece estar pensado para el nombre
  /// de los elementos dentro del contenedor.
  ///
  /// Por ejemplo:
  ///
  /// - tipo: task_list
  /// - texto mostrado: tarea
  ///
  /// Si no encuentra el tipo, también usa `task_list` como valor seguro.
  String _itemLabel(String type) => _itemLabels[type] ?? _itemLabels['task_list']!;

  /// Devuelve el icono que corresponde a un tipo de contenedor.
  ///
  /// `_typeIcons` seguramente es un mapa donde cada tipo tiene asignado
  /// un icono de Flutter.
  ///
  /// Por ejemplo:
  ///
  /// - task_list → icono de lista
  /// - note → icono de nota
  ///
  /// Si no encuentra el tipo, usa el icono de `task_list`.
  IconData _typeIcon(String type) => _typeIcons[type] ?? _typeIcons['task_list']!;

  /// Busca una lista de tareas por su ID.
  ///
  /// Cada lista tiene un identificador único, llamado `id`.
  ///
  /// Esta función recorre todas las listas guardadas en `_lists`
  /// y devuelve la que tenga el mismo ID que hemos recibido.
  ///
  /// Si la encuentra, devuelve esa lista.
  /// Si no la encuentra, devuelve `null`.
  ///
  /// Se usa cuando la app necesita encontrar una lista concreta,
  /// por ejemplo para editarla, eliminarla o buscar una tarea dentro de ella.
  TaskListItem? _findListById(int id) {
    for (final list in _lists) {
      if (list.id == id) {
        return list;
      }
    }
    return null;
  }

  /// Convierte el nombre de un color en un color real de Flutter.
  ///
  /// Por ejemplo:
  ///
  /// - "red" → Colors.red
  /// - "green" → Colors.green
  /// - "yellow" → Colors.amber
  ///
  /// Esto es útil porque muchas veces los datos vienen de la base de datos
  /// o de la API como texto, pero Flutter necesita un objeto de tipo `Color`
  /// para pintar algo en pantalla.
  ///
  /// `trim()` elimina espacios al principio o al final.
  /// `toLowerCase()` convierte el texto a minúsculas.
  ///
  /// Así, aunque llegue `" Red "` o `"RED"`, funcionará igual.
  ///
  /// Si el color no existe en la lista, devuelve azul por defecto.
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

  /// Convierte el nombre interno de un color en una etiqueta en español.
  ///
  /// Por ejemplo:
  ///
  /// - "red" → "Rojo"
  /// - "green" → "Verde"
  /// - "purple" → "Morado"
  ///
  /// Esto sirve para mostrar colores al usuario en castellano.
  ///
  /// Igual que antes, usa `trim()` y `toLowerCase()` para evitar problemas
  /// con mayúsculas o espacios.
  ///
  /// Si no reconoce el color, devuelve "Azul" por defecto.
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

  /// Busca una opción de color por su ID.
  ///
  /// `_colors` parece ser una lista con todos los colores disponibles.
  /// Cada color tiene un `id`, un nombre, una etiqueta y un color real.
  ///
  /// Esta función intenta encontrar el color cuyo ID coincida con el recibido.
  ///
  /// Si lo encuentra, lo devuelve.
  ///
  /// Si no lo encuentra, intenta devolver un color por defecto.
  /// Ese color por defecto tiene ID `2`, salvo que se indique otro con `fallback`.
  ///
  /// Si tampoco encuentra el color por defecto, devuelve el primer color
  /// de la lista `_colors`.
  ///
  /// Esto evita que la app se rompa si llega un ID de color incorrecto.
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

  /// Devuelve directamente el color real asociado a un ID.
  ///
  /// Esta función usa `_choice(...)` para buscar el color completo,
  /// pero solo devuelve la propiedad `.color`.
  ///
  /// Es decir, si tienes un ID como `3`, esta función te devuelve
  /// el `Color` correspondiente para poder pintar algo en pantalla.
  Color _colorById(int? id, {int fallback = 2}) {
    return _choice(id, fallback: fallback).color;
  }

  /// Convierte un color de Flutter a texto hexadecimal.
  ///
  /// Un color hexadecimal tiene este aspecto:
  ///
  /// #34a0a4
  ///
  /// Este formato se usa mucho en CSS, JavaScript, Three.js y páginas web.
  ///
  /// `toARGB32()` obtiene el valor numérico del color.
  /// `& 0x00FFFFFF` elimina la parte de transparencia y deja solo RGB.
  /// `toRadixString(16)` convierte el número a hexadecimal.
  /// `padLeft(6, '0')` asegura que siempre tenga 6 caracteres.
  ///
  /// Se usa probablemente para enviar colores a la escena 3D.
  String _hex(Color color) {
    final value = color.toARGB32() & 0x00FFFFFF;
    return '#${value.toRadixString(16).padLeft(6, '0')}';
  }

  /// Crea un mapa de colores para la escena 3D.
  ///
  /// Devuelve algo parecido a esto:
  ///
  /// {
  ///   1: "#ff0000",
  ///   2: "#00ff00",
  ///   3: "#0000ff"
  /// }
  ///
  /// La clave es el ID del color.
  /// El valor es el color en formato hexadecimal.
  ///
  /// Esto es útil porque la escena 3D seguramente necesita recibir los colores
  /// en formato texto, no como objetos `Color` de Flutter.
  Map<int, String> _sceneColors() {
    return {for (final color in _colors) color.id: _hex(color.color)};
  }

  /// Crea una copia de una tarea, pero asignándola a una lista concreta.
  ///
  /// En vez de modificar directamente la tarea original, se crea un nuevo
  /// objeto `TaskItem` con los mismos datos.
  ///
  /// Se cambia:
  ///
  /// - `colorId`: se usa el color de la lista.
  /// - `taskListId`: se usa el ID de la lista.
  /// - `completed`: se puede mantener igual o cambiarlo si se pasa un valor.
  ///
  /// Esto se usa porque en Flutter es muy común no modificar objetos antiguos
  /// directamente, sino crear copias actualizadas.
  ///
  /// Así es más fácil refrescar la pantalla y evitar errores raros.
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

  /// Busca una tarea concreta dentro de una lista concreta.
  ///
  /// Primero busca la lista usando `listId`.
  /// Para eso llama a `_findListById(listId)`.
  ///
  /// Si la lista no existe, devuelve `null`.
  ///
  /// Si la lista existe, recorre sus tareas y busca la tarea cuyo ID coincida
  /// con `taskId`.
  ///
  /// Si la encuentra, devuelve esa tarea.
  /// Si no, devuelve `null`.
  ///
  /// Se usa cuando necesitas editar, marcar, abrir o consultar una tarea
  /// concreta dentro de una lista.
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

  /// Sustituye una tarea antigua por una tarea actualizada dentro del estado.
  ///
  /// Esta función actualiza `_lists`, que es la lista principal de contenedores
  /// o listas de tareas de la pantalla.
  ///
  /// Recorre todas las listas:
  ///
  /// - Si la lista no es la que buscamos, la deja igual.
  /// - Si la lista es la correcta, crea una nueva `TaskListItem`.
  ///
  /// Dentro de esa lista, recorre sus tareas:
  ///
  /// - Si la tarea tiene el mismo ID que `updatedTask`, la sustituye.
  /// - Si no, la deja igual.
  ///
  /// Se usa `_updateState(...)` para que Flutter se entere de que los datos
  /// han cambiado y vuelva a pintar la pantalla.
  ///
  /// Esta forma de actualizar es más segura que modificar la lista directamente.
  void _replaceTaskInState(int listId, TaskItem updatedTask) {
    _updateState(() {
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

  /// Convierte una fecha en texto fácil de leer.
  ///
  /// Por ejemplo, una fecha interna de Dart puede acabar mostrándose así:
  ///
  /// 22/05/2026 18:30
  ///
  /// `toLocal()` convierte la fecha a la zona horaria local del usuario.
  ///
  /// La función interna `two(...)` sirve para que los números tengan siempre
  /// dos cifras.
  ///
  /// Por ejemplo:
  ///
  /// - 5 se convierte en "05"
  /// - 9 se convierte en "09"
  /// - 12 se queda como "12"
  ///
  /// Se usa para mostrar recordatorios o fechas de tareas de forma clara.
  String _date(DateTime value) {
    final localValue = value.toLocal();

    String two(int n) => n.toString().padLeft(2, '0');

    return '${two(localValue.day)}/${two(localValue.month)}/${localValue.year} '
        '${two(localValue.hour)}:${two(localValue.minute)}';
  }

  /// Abre un selector de fecha y hora.
  ///
  /// Esta función permite al usuario elegir primero una fecha y después una hora.
  ///
  /// Se usa probablemente para crear o editar un recordatorio de una tarea.
  ///
  /// Funcionamiento:
  ///
  /// 1. Obtiene la fecha actual con `DateTime.now()`.
  /// 2. Si ya había una fecha inicial, usa esa.
  /// 3. Si no había fecha inicial, propone una hora más tarde.
  /// 4. Abre el calendario con `showDatePicker`.
  /// 5. Si el usuario cancela, devuelve `null`.
  /// 6. Abre el selector de hora con `showTimePicker`.
  /// 7. Si el usuario cancela, devuelve `null`.
  /// 8. Si elige fecha y hora, devuelve un `DateTime` completo.
  ///
  /// `mounted` comprueba que la pantalla siga existiendo antes de continuar.
  /// Esto evita errores si el usuario cierra la pantalla mientras el diálogo
  /// está abierto.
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

  /// Abre un diálogo personalizado y controla cuántos diálogos hay abiertos.
  ///
  /// Esta función es genérica, por eso tiene `<T>`.
  ///
  /// Eso significa que el diálogo puede devolver distintos tipos de resultado:
  ///
  /// - un texto
  /// - un número
  /// - un objeto
  /// - `true` o `false`
  /// - o nada
  ///
  /// Antes de abrir el diálogo, aumenta `_dialogBlocks`.
  ///
  /// Esto parece usarse para bloquear o controlar la pantalla mientras
  /// hay un diálogo abierto.
  ///
  /// Luego abre el diálogo con `showDialog`.
  ///
  /// La parte `finally` se ejecuta siempre, tanto si el diálogo sale bien
  /// como si ocurre un error.
  ///
  /// Dentro del `finally`, si la pantalla sigue montada, reduce `_dialogBlocks`.
  ///
  /// También se asegura de que `_dialogBlocks` nunca baje de 0.
  ///
  /// En resumen:
  ///
  /// - Marca que se ha abierto un diálogo.
  /// - Muestra el diálogo.
  /// - Cuando se cierra, marca que ya no está abierto.
  ///
  /// Esto ayuda a evitar interacciones raras mientras el usuario está usando
  /// una ventana emergente.
  Future<T?> _dialog<T>(WidgetBuilder builder) async {
    _updateState(() => _dialogBlocks += 1);

    try {
      return await showDialog<T>(context: context, builder: builder);
    } finally {
      if (mounted) {
        _updateState(() {
          _dialogBlocks = _dialogBlocks > 0 ? _dialogBlocks - 1 : 0;
        });
      }
    }
  }
}