part of '../home_pantalla.dart';

/// Esta extensión reúne las funciones que dibujan las tarjetas
/// de los elementos dentro de un contenedor.
///
/// Un contenedor puede mostrar distintos tipos de contenido:
///
/// - tareas
/// - recordatorios
/// - notas
///
/// Cada uno necesita verse de una forma diferente en pantalla.
///
/// Separar este código en un archivo propio ayuda a que
/// `home_pantalla.dart` no sea tan grande y sea más fácil de leer.
extension _HomeCards on _HomePageState {
  /// Crea el pequeño menú de opciones de una tarea o elemento.
  ///
  /// Este menú es el botón que suele aparecer con varias opciones,
  /// por ejemplo para editar o eliminar.
  ///
  /// `PopupMenuButton` muestra un menú desplegable cuando el usuario pulsa.
  ///
  /// Aquí se ofrecen dos acciones:
  ///
  /// - `Editar`: abre la ventana para modificar el elemento.
  /// - `Eliminar`: borra el elemento actual.
  ///
  /// Se usa para no llenar la tarjeta con muchos botones visibles,
  /// dejando la interfaz más limpia.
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

  /// Construye la tarjeta visual de un elemento del contenedor.
  ///
  /// Esta función decide cómo debe verse cada elemento según su tipo.
  ///
  /// No todos los elementos se muestran igual:
  ///
  /// - una nota enseña texto
  /// - un recordatorio enseña título y fecha
  /// - una tarea enseña una casilla para marcarla como hecha
  ///
  /// Por eso lo primero que hace esta función es mirar `list.containerType`.
  /// Ese dato indica qué clase de contenido estamos enseñando.
  ///
  /// Después devuelve la tarjeta adecuada para ese tipo.
  Widget _taskCard(TaskListItem list, TaskItem task) {
    final type = list.containerType;

    /// Si el contenedor es de tipo "notes", se dibuja una nota.
    ///
    /// En este caso se usa `_card(...)`, que es una plantilla visual común.
    ///
    /// Si `task.content` está vacío, se enseña `task.title`.
    /// Si no está vacío, se enseña el contenido de la nota.
    ///
    /// Esto permite que siempre aparezca algo útil en pantalla,
    /// incluso si una nota no tiene contenido largo.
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

    /// Si el contenedor es de tipo "reminder", se dibuja un recordatorio.
    ///
    /// Aquí también se usa `_card(...)`, porque visualmente sigue siendo
    /// una tarjeta parecida, pero con contenido distinto.
    ///
    /// Se muestra:
    ///
    /// - el título del recordatorio
    /// - la fecha y hora, si existen
    ///
    /// Si `task.reminderAt` es `null`, significa que no hay fecha guardada,
    /// y entonces se muestra el texto "Sin fecha".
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

    /// Si no es una nota ni un recordatorio, se trata como una tarea normal.
    ///
    /// En este caso no se usa `_card(...)` porque la tarea necesita un diseño
    /// un poco distinto: lleva una casilla para marcarla como completada.
    ///
    /// La tarjeta cambia de color dependiendo de si la tarea está hecha o no.
    ///
    /// Además:
    ///
    /// - `Checkbox` permite marcar o desmarcar la tarea
    /// - `_toggleTask(...)` actualiza su estado
    /// - si la tarea está completada, el texto aparece tachado
    ///
    /// Esto ayuda al usuario a distinguir rápidamente qué tareas siguen pendientes.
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

  /// Crea una tarjeta base reutilizable para notas y recordatorios.
  ///
  /// En vez de repetir el mismo diseño varias veces, esta función actúa
  /// como una plantilla.
  ///
  /// Recibe desde fuera:
  ///
  /// - el color de fondo
  /// - el icono
  /// - el color del icono
  /// - el contenido principal
  /// - el menú de acciones
  ///
  /// Así, distintas tarjetas pueden compartir la misma estructura visual
  /// pero mostrar información diferente dentro.
  ///
  /// Esto se utiliza para ahorrar código, mantener el diseño consistente
  /// y hacer más fácil futuros cambios estéticos.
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
