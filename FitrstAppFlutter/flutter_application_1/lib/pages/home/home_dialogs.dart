part of '../home_pantalla.dart';

/// Esta extensión agrupa todas las funciones relacionadas con ventanas emergentes
/// y formularios de la pantalla Home.
///
/// Aquí vive el código que permite:
///
/// - crear y editar contenedores
/// - crear y editar tareas, notas y recordatorios
/// - mostrar mensajes de confirmación
/// - construir campos de formulario con el mismo estilo visual
///
/// Separar esta parte en un archivo propio hace que la pantalla principal
/// sea más fácil de mantener y más sencilla de leer.
extension _HomeDialogs on _HomePageState {
  /// Crea el estilo visual base de un campo de formulario.
  ///
  /// Un `InputDecoration` define cómo se ve un campo de texto o un selector:
  ///
  /// - el texto de ayuda
  /// - el icono que aparece al inicio
  /// - el color de fondo
  /// - el borde normal
  /// - el borde cuando el usuario selecciona el campo
  ///
  /// Esta función se usa para que todos los campos de los diálogos
  /// tengan una apariencia consistente.
  InputDecoration _input(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: _muted),
      filled: true,
      fillColor: _dark ? const Color(0xFF201F1D) : const Color(0xFFFBFBF9),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _fab, width: 1.4),
      ),
    );
  }

  /// Muestra un pequeño título encima de un campo del formulario.
  ///
  /// Sirve para indicar claramente qué dato debe escribir o elegir
  /// el usuario en la parte que viene justo debajo.
  ///
  /// Por ejemplo:
  ///
  /// - "Nombre del contenedor"
  /// - "Tipo de contenedor"
  /// - "Fecha y hora"
  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          color: _text,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  /// Construye la estructura base de un diálogo de edición.
  ///
  /// Esta función actúa como una plantilla reutilizable.
  ///
  /// En vez de crear desde cero cada ventana emergente, aquí se define
  /// una estructura común con:
  ///
  /// - icono superior
  /// - título
  /// - subtítulo
  /// - contenido variable
  /// - botón de guardar
  /// - botón de cancelar
  ///
  /// Los datos concretos cambian según el caso, pero la forma general
  /// de la ventana se mantiene igual.
  ///
  /// `saving` sirve para desactivar botones mientras se están guardando
  /// los datos, evitando pulsaciones repetidas.
  Widget _editor({
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Widget> children,
    required bool saving,
    required VoidCallback onCancel,
    required VoidCallback onSubmit,
    String submitLabel = 'Guardar',
  }) {
    final card = _dark ? const Color(0xF21C1B19) : const Color(0xF2FBFBF9);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: card,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: _border),
            boxShadow: [
              BoxShadow(
                color: _dialogShadow,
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
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: _fab.withValues(alpha: 0.15),
                      child: Icon(icon, color: _fab, size: 28),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: saving ? null : onCancel,
                      icon: Icon(Icons.close_rounded, color: _text),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  title,
                  style: TextStyle(
                    color: _text,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: TextStyle(color: _muted, height: 1.4),
                ),
                const SizedBox(height: 28),
                ...children,
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: saving ? null : onSubmit,
                    style: FilledButton.styleFrom(
                      backgroundColor: _fab,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 17),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: saving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            submitLabel,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: saving ? null : onCancel,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _fab,
                      side: BorderSide(color: _border),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Cancelar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Abre el diálogo para crear o editar un contenedor.
  ///
  /// Un contenedor es la estructura principal que agrupa elementos,
  /// como listas de tareas, recordatorios o notas.
  ///
  /// Si `taskList` viene vacío (`null`), la ventana se usa para crear
  /// un contenedor nuevo.
  ///
  /// Si `taskList` contiene datos, la ventana se usa para editar
  /// un contenedor ya existente.
  ///
  /// Al principio se preparan los controladores y variables temporales
  /// del formulario:
  ///
  /// - `name`: guarda el texto del nombre
  /// - `type`: guarda el tipo de contenedor
  /// - `colorId`: guarda el color elegido
  /// - `saving`: indica si el guardado está en curso
  Future<void> _showListDialog({TaskListItem? taskList}) async {
    final name = TextEditingController(text: taskList?.name ?? '');
    var type = taskList?.containerType ?? 'task_list';
    var colorId = _choice(taskList?.colorId, fallback: 1).id;
    var saving = false;

    try {
      await _dialog<void>((dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            /// Guarda los datos escritos en el formulario del contenedor.
            ///
            /// Este bloque hace varias cosas:
            ///
            /// 1. Limpia espacios del nombre con `trim()`.
            /// 2. Comprueba que el nombre no esté vacío.
            /// 3. Activa el estado `saving` para bloquear la interfaz.
            /// 4. Decide si debe crear o actualizar.
            /// 5. Cierra el diálogo y recarga la lista principal.
            /// 6. Si algo falla, muestra un aviso al usuario.
            Future<void> save() async {
              final text = name.text.trim();

              if (text.isEmpty) {
                _snack('El nombre del contenedor es obligatorio');
                return;
              }

              setDialogState(() => saving = true);

              try {
                if (taskList == null) {
                  await _api.createTaskList(
                    name: text,
                    colorId: colorId,
                    containerType: type,
                  );
                } else {
                  await _api.updateTaskList(
                    id: taskList.id,
                    name: text,
                    colorId: colorId,
                    containerType: type,
                  );
                }

                if (!mounted || !dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                await _loadLists();
              } catch (e) {
                if (!mounted) return;
                _snack(_err(e));
                setDialogState(() => saving = false);
              }
            }

            /// Aquí se monta visualmente la ventana del contenedor
            /// usando la plantilla `_editor(...)`.
            ///
            /// Dentro se añaden los campos concretos que el usuario puede cambiar:
            ///
            /// - nombre
            /// - tipo de contenedor
            /// - color
            return _editor(
              icon: taskList == null ? Icons.add_box_outlined : Icons.edit_outlined,
              title: taskList == null ? 'Nuevo contenedor' : 'Editar contenedor',
              subtitle: 'Define el nombre, el tipo y el color del contenedor.',
              saving: saving,
              onCancel: () => Navigator.pop(dialogContext),
              onSubmit: save,
              children: [
                _label('Nombre del contenedor'),
                TextField(
                  controller: name,
                  enabled: !saving,
                  style: TextStyle(color: _text),
                  decoration: _input('Escribe un nombre', Icons.label_outline),
                ),
                const SizedBox(height: 18),
                _label('Tipo de contenedor'),
                DropdownButtonFormField<String>(
                  initialValue: type,
                  dropdownColor: _surface2,
                  decoration: _input('Selecciona un tipo', Icons.widgets_outlined),
                  items: const [
                    DropdownMenuItem(
                      value: 'task_list',
                      child: Text('Lista de tareas'),
                    ),
                    DropdownMenuItem(
                      value: 'reminder',
                      child: Text('Recordatorios'),
                    ),
                    DropdownMenuItem(
                      value: 'notes',
                      child: Text('Bloc de notas'),
                    ),
                  ],
                  /// Si el formulario está guardando, el selector se desactiva.
                  ///
                  /// Además, cuando estamos editando un contenedor existente,
                  /// el tipo también queda bloqueado.
                  ///
                  /// Esto evita cambios delicados en la estructura del contenedor.
                  onChanged: saving || taskList != null
                      ? null
                      : (v) => setDialogState(() => type = v ?? type),
                ),
                const SizedBox(height: 18),
                _label('Color del contenedor'),
                DropdownButtonFormField<int>(
                  initialValue: colorId,
                  dropdownColor: _surface2,
                  decoration: _input('Elige un color', Icons.palette_outlined),
                  items: _colors.map((color) {
                    return DropdownMenuItem(
                      value: color.id,
                      child: Row(
                        children: [
                          CircleAvatar(radius: 8, backgroundColor: color.color),
                          const SizedBox(width: 10),
                          Text(color.label),
                        ],
                      ),
                    );
                  }).toList(),
                  /// Cuando el usuario elige otro color, se actualiza el valor
                  /// temporal del formulario sin cerrar la ventana.
                  onChanged: saving
                      ? null
                      : (v) => setDialogState(() => colorId = v ?? colorId),
                ),
              ],
            );
          },
        );
      });
    } finally {
      name.dispose();
    }
  }

  /// Abre el diálogo para crear o editar un elemento dentro de un contenedor.
  ///
  /// Ese elemento puede ser:
  ///
  /// - una tarea
  /// - un recordatorio
  /// - una nota
  ///
  /// Igual que en `_showListDialog(...)`, el comportamiento depende de si
  /// `task` tiene datos o no:
  ///
  /// - si `task` es `null`, se crea un elemento nuevo
  /// - si `task` existe, se edita uno ya guardado
  ///
  /// También se preparan variables temporales para controlar el formulario
  /// mientras la ventana está abierta.
  Future<void> _showTaskDialog({
    required int initialTaskListId,
    TaskItem? task,
  }) async {
    final title = TextEditingController(text: task?.title ?? '');
    final content = TextEditingController(text: task?.content ?? '');

    final listId = task?.taskListId ?? initialTaskListId;
    var completed = task?.completed ?? false;
    var reminderAt = task?.reminderAt;
    var saving = false;

    try {
      await _dialog<void>((dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            /// Se obtiene el contenedor al que pertenece el elemento.
            ///
            /// A partir de ahí también se calcula:
            ///
            /// - el tipo de contenido
            /// - el color principal
            /// - el color de acento que se usará en la ventana
            final list = _findListById(listId);
            final type = list?.containerType ?? 'task_list';
            final colorId = list?.colorId ?? task?.colorId ?? 2;
            final accent = _colorById(colorId);

            /// Guarda los datos del elemento actual.
            ///
            /// Antes de guardar, valida que el contenido tenga sentido.
            ///
            /// Por ejemplo:
            ///
            /// - una tarea necesita título
            /// - un recordatorio necesita título y fecha
            /// - una nota necesita texto
            ///
            /// Si todo está bien, decide si crea o actualiza en la API.
            /// Después cierra la ventana y recarga los datos de la pantalla.
            Future<void> save() async {
              if (list == null) {
                _snack('No se pudo identificar el contenedor');
                return;
              }

              final titleText = title.text.trim();
              final contentText = content.text.trim();

              if (type != 'notes' && titleText.isEmpty) {
                _snack(
                  type == 'reminder'
                      ? 'El nombre del recordatorio es obligatorio'
                      : 'El nombre de la tarea es obligatorio',
                );
                return;
              }

              if (type == 'reminder' && reminderAt == null) {
                _snack('Selecciona una fecha y hora para el recordatorio');
                return;
              }

              if (type == 'notes' && contentText.isEmpty) {
                _snack('La nota no puede estar vacia');
                return;
              }

              setDialogState(() => saving = true);

              try {
                if (task == null) {
                  await _api.createTask(
                    taskListId: listId,
                    title: titleText,
                    colorId: colorId,
                    completed: completed,
                    content: contentText,
                    reminderAt: reminderAt,
                  );
                } else {
                  await _api.updateTask(
                    taskListId: listId,
                    task: TaskItem(
                      id: task.id,
                      title: titleText,
                      colorId: colorId,
                      completed: completed,
                      content: contentText,
                      reminderAt: reminderAt,
                      taskListId: listId,
                    ),
                  );
                }

                if (!mounted || !dialogContext.mounted) return;
                Navigator.pop(dialogContext);
                await _loadLists();
              } catch (e) {
                if (!mounted) return;
                _snack(_err(e));
                setDialogState(() => saving = false);
              }
            }

            /// Aquí se construye el contenido visual del diálogo del elemento.
            ///
            /// Lo interesante es que el formulario cambia según el tipo:
            ///
            /// - las notas muestran un cuadro grande de texto
            /// - los recordatorios muestran selector de fecha y hora
            /// - las tareas muestran un interruptor para marcar si están hechas
            return _editor(
              icon: task == null ? _typeIcon(type) : Icons.edit_note_rounded,
              title: task == null ? 'Nuevo ${_itemLabel(type)}' : 'Editar ${_itemLabel(type)}',
              subtitle: "Contenido de '${list?.name ?? 'contenedor'}'.",
              saving: saving,
              onCancel: () => Navigator.pop(dialogContext),
              onSubmit: save,
              children: [
                _containerInfo(list, type, accent),
                const SizedBox(height: 18),
                if (type != 'notes') ...[
                  _label(type == 'reminder' ? 'Titulo del recordatorio' : 'Titulo'),
                  TextField(
                    controller: title,
                    enabled: !saving,
                    style: TextStyle(color: _text),
                    decoration: _input(
                      type == 'reminder'
                          ? 'Nombre del recordatorio'
                          : 'Nombre de la tarea',
                      type == 'reminder'
                          ? Icons.alarm_outlined
                          : Icons.check_circle_outline,
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                if (type == 'notes') ...[
                  _label('Texto'),
                  TextField(
                    controller: content,
                    enabled: !saving,
                    maxLines: 8,
                    style: TextStyle(color: _text, height: 1.45),
                    decoration: _input(
                      'Escribe el contenido de la nota',
                      Icons.notes_rounded,
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                if (type == 'reminder') ...[
                  _label('Fecha y hora'),
                  _datePickerTile(
                    reminderAt: reminderAt,
                    saving: saving,
                    onTap: () async {
                      final picked = await _pickDateTime(reminderAt);
                      if (picked != null && context.mounted) {
                        setDialogState(() => reminderAt = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 18),
                ],
                /// Solo las tareas normales tienen un interruptor de completado.
                if (type == 'task_list')
                  SwitchListTile(
                    value: completed,
                    onChanged: saving ? null : (v) => setDialogState(() => completed = v),
                    tileColor: _surface2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: _border),
                    ),
                    title: Text('Realizado', style: TextStyle(color: _text)),
                    subtitle: Text(
                      'Marca la tarea como completada',
                      style: TextStyle(color: _muted),
                    ),
                  ),
              ],
            );
          },
        );
      });
    } finally {
      title.dispose();
      content.dispose();
    }
  }

  /// Muestra una pequeña tarjeta informativa sobre el contenedor actual.
  ///
  /// Esta parte aparece dentro del diálogo del elemento para recordar
  /// al usuario en qué contenedor está trabajando.
  ///
  /// Se enseña:
  ///
  /// - un icono del tipo de contenedor
  /// - el nombre del contenedor
  /// - un color de acento relacionado con ese contenedor
  Widget _containerInfo(TaskListItem? list, String type, Color accent) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withValues(alpha: 0.30)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: accent,
            child: Icon(_typeIcon(type), color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              list?.name ?? 'Contenedor',
              style: TextStyle(color: _text, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  /// Crea una fila pulsable para elegir una fecha y una hora.
  ///
  /// Visualmente parece un campo, pero al pulsarlo no se escribe texto:
  /// se abre el selector de fecha y hora.
  ///
  /// Si ya existe una fecha, se muestra formateada.
  /// Si no existe, aparece el texto "Sin fecha seleccionada".
  ///
  /// `saving` sirve para desactivar esta opción mientras se está guardando.
  Widget _datePickerTile({
    required DateTime? reminderAt,
    required bool saving,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: saving ? null : onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _surface2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _border),
        ),
        child: Row(
          children: [
            Icon(Icons.edit_calendar_outlined, color: _muted),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                reminderAt == null ? 'Sin fecha seleccionada' : _date(reminderAt),
                style: TextStyle(color: _text, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Muestra una ventana de confirmación antes de eliminar algo.
  ///
  /// Este tipo de diálogo se usa para evitar borrados accidentales.
  ///
  /// Devuelve:
  ///
  /// - `true` si el usuario confirma
  /// - `false` si cancela o cierra la ventana
  ///
  /// Así, la pantalla principal puede decidir si continúa con la eliminación
  /// o si debe detenerse.
  Future<bool> _confirm(String title, String body) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    return result == true;
  }
}
