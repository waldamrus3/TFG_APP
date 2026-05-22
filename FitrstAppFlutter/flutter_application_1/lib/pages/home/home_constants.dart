part of '../home_pantalla.dart';

/// Representa una opción de color disponible en la pantalla Home.
///
/// Esta pequeña clase guarda toda la información necesaria sobre un color:
///
/// - `id`: identificador numérico del color
/// - `name`: nombre interno, normalmente en inglés
/// - `label`: nombre visible para el usuario, en español
/// - `color`: color real que Flutter usará para pintar en pantalla
///
/// Se usa para que la app pueda manejar colores de forma ordenada
/// sin tener que trabajar solo con texto suelto o números.
class _ColorChoice {
  const _ColorChoice(this.id, this.name, this.label, this.color);

  /// Identificador único del color.
  ///
  /// Sirve para relacionar este color con los datos que vienen
  /// de la API o de la base de datos.
  final int id;

  /// Nombre interno del color.
  ///
  /// Normalmente este texto se usa para guardar o intercambiar datos
  /// con otros sistemas, por ejemplo `"blue"` o `"red"`.
  final String name;

  /// Nombre visible del color para el usuario.
  ///
  /// Este es el texto bonito que se puede mostrar en la interfaz,
  /// por ejemplo `"Azul"` o `"Rojo"`.
  final String label;

  /// Color real de Flutter.
  ///
  /// Este valor es el que realmente se utiliza para pintar botones,
  /// tarjetas, iconos o cualquier otra parte visual.
  final Color color;
}

/// Lista de colores de respaldo.
///
/// "De respaldo" significa que estos colores se usan si la app no puede
/// cargar los colores desde el servidor o desde la API.
///
/// Gracias a esto, la pantalla puede seguir funcionando aunque falle
/// la carga de datos externos.
const List<_ColorChoice> _fallbackColors = [
  _ColorChoice(1, 'orange', 'Naranja', Colors.orange),
  _ColorChoice(2, 'blue', 'Azul', Colors.blue),
  _ColorChoice(3, 'red', 'Rojo', Colors.red),
  _ColorChoice(4, 'green', 'Verde', Colors.green),
  _ColorChoice(5, 'yellow', 'Amarillo', Colors.amber),
  _ColorChoice(6, 'purple', 'Morado', Colors.purple),
  _ColorChoice(7, 'teal', 'Turquesa', Colors.teal),
  _ColorChoice(8, 'pink', 'Rosa', Colors.pink),
  _ColorChoice(9, 'cyan', 'Cian', Colors.cyan),
  _ColorChoice(10, 'lime', 'Lima', Colors.lime),
  _ColorChoice(11, 'indigo', 'Indigo', Colors.indigo),
  _ColorChoice(12, 'brown', 'Marron', Colors.brown),
  _ColorChoice(13, 'gray', 'Gris', Colors.blueGrey),
  _ColorChoice(14, 'black', 'Negro', Colors.black),
];

/// Traduce el tipo interno de un contenedor a un texto legible.
///
/// Por ejemplo:
///
/// - `task_list` -> `Lista de tareas`
/// - `reminder` -> `Recordatorios`
/// - `notes` -> `Bloc de notas`
///
/// Esto se usa para mostrar nombres claros al usuario
/// en vez de enseñar los códigos internos de la app.
const Map<String, String> _typeLabels = {
  'task_list': 'Lista de tareas',
  'reminder': 'Recordatorios',
  'notes': 'Bloc de notas',
};

/// Traduce el tipo interno de un elemento a su nombre en singular.
///
/// Se usa cuando la app necesita hablar de un único elemento,
/// por ejemplo:
///
/// - "Nueva tarea"
/// - "Editar nota"
/// - "Eliminar recordatorio"
const Map<String, String> _itemLabels = {
  'task_list': 'tarea',
  'reminder': 'recordatorio',
  'notes': 'nota',
};

/// Relaciona cada tipo de contenedor con su icono.
///
/// Esto permite que cada tipo se reconozca visualmente de un vistazo.
///
/// Por ejemplo:
///
/// - una lista de tareas usa un icono de checklist
/// - un recordatorio usa una alarma
/// - una nota usa un icono de nota adhesiva
const Map<String, IconData> _typeIcons = {
  'task_list': Icons.checklist_rounded,
  'reminder': Icons.alarm,
  'notes': Icons.sticky_note_2_outlined,
};

/// Esta extensión agrupa valores calculados y constantes visuales
/// de la pantalla Home.
///
/// Aquí no se crean widgets directamente.
/// Lo que se hace es preparar datos que luego otras funciones usan para:
///
/// - saber qué elemento está seleccionado
/// - contar tareas
/// - bloquear interacciones
/// - decidir colores y estilos de la interfaz
///
/// Tener estos valores juntos ayuda a mantener el resto del código
/// más limpio y fácil de entender.
extension _HomeConstants on _HomePageState {
  /// Indica si la aplicación está en modo oscuro.
  ///
  /// Devuelve `true` si el tema actual es oscuro
  /// y `false` si se está usando el tema claro.
  ///
  /// Se utiliza para cambiar automáticamente los colores de la interfaz.
  bool get _dark => AuthThemeScope.of(context).isDarkMode;

  /// Devuelve el contenedor que está actualmente seleccionado.
  ///
  /// `_selectedId` guarda solamente el número identificador.
  /// Esta función usa ese número para buscar el objeto completo
  /// dentro de la lista `_lists`.
  ///
  /// Si no hay nada seleccionado, devuelve `null`.
  TaskListItem? get _selectedList {
    final id = _selectedId;
    if (id == null) return null;
    return _findListById(id);
  }

  /// Calcula cuántos elementos hay en total entre todos los contenedores.
  ///
  /// Por ejemplo, si una lista tiene 3 tareas y otra tiene 2,
  /// el resultado será 5.
  ///
  /// Esto se usa para mostrar un resumen rápido en la pantalla.
  int get _totalItems => _lists.fold(0, (sum, e) => sum + e.tasks.length);

  /// Indica si la escena 3D debe bloquear interacciones.
  ///
  /// La escena se bloquea si:
  ///
  /// - el panel lateral o inferior está activo
  /// - hay uno o más diálogos abiertos
  ///
  /// Esto ayuda a evitar pulsaciones raras o acciones accidentales
  /// mientras el usuario está interactuando con otra parte de la interfaz.
  bool get _sceneBlocked => _panelActive || _dialogBlocks > 0;

  /// Color de fondo principal de toda la pantalla.
  Color get _bg => _dark ? const Color(0xFF050816) : const Color(0xFFEAF4FF);

  /// Color de la barra superior.
  ///
  /// En ambos modos usa transparencia para que la interfaz
  /// tenga un aspecto más suave.
  Color get _appBar => _dark ? const Color(0x29000000) : const Color(0xCCF6FBFF);

  /// Color principal de paneles y superficies grandes.
  Color get _surface => _dark ? const Color(0xE6141C31) : const Color(0xEAFDFFFE);

  /// Color secundario para tarjetas, campos o zonas interiores.
  Color get _surface2 => _dark ? const Color(0xFF1E2636) : Colors.white;

  /// Color principal del texto.
  Color get _text => _dark ? Colors.white : const Color(0xFF1D3448);

  /// Color de textos menos importantes.
  ///
  /// Se utiliza para información secundaria, ayudas o subtítulos.
  Color get _muted => _dark ? const Color(0xFF9FB0D0) : const Color(0xFF5F7890);

  /// Color de bordes y separaciones visuales.
  Color get _border => _dark ? const Color(0x1FFFFFFF) : const Color(0xFFC9DCEC);

  /// Color principal de botones destacados, como el botón flotante.
  Color get _fab => _dark ? const Color(0xFF4C8DFF) : const Color(0xFF127C88);

  /// Sombra usada en las ventanas de diálogo.
  ///
  /// Cambia ligeramente según el tema para que el resultado
  /// se vea natural en oscuro y en claro.
  Color get _dialogShadow => Colors.black.withValues(alpha: _dark ? 0.28 : 0.10);

  /// Sombra usada en el panel principal del contenedor seleccionado.
  Color get _panelShadow => Colors.black.withValues(alpha: _dark ? 0.35 : 0.12);

  /// Color de fondo de las tarjetas de notas.
  Color get _noteCard => _dark ? const Color(0xFF352C17) : const Color(0xFFFFF9DF);

  /// Color de fondo de las tarjetas de recordatorios.
  Color get _reminderCard => _dark ? const Color(0xFF392517) : const Color(0xFFFFF1E2);

  /// Color de una tarea pendiente.
  Color get _taskCardPending => _dark ? const Color(0xFF1E2636) : const Color(0xFFF7FBFF);

  /// Color de una tarea ya completada.
  ///
  /// Se diferencia visualmente de la pendiente para que el usuario
  /// vea rápidamente qué cosas ya están hechas.
  Color get _taskCardCompleted => _dark ? const Color(0xFF1D3324) : const Color(0xFFE6F6EA);

  /// Color del fondo usado en mensajes informativos o de estado.
  Color get _messageSurface => _surface2.withValues(alpha: _dark ? 0.08 : 1);

  /// Color base de los "chips", es decir, las pequeñas cápsulas informativas.
  Color get _chipSurface => _surface.withValues(alpha: 0.85);

  /// Gradiente decorativo que se coloca por encima de la escena.
  ///
  /// Un gradiente es una transición suave entre varios colores.
  ///
  /// Aquí se usa para dar ambiente visual a la pantalla y evitar
  /// que el fondo se vea demasiado plano.
  ///
  /// Cambia según el tema para que combine con modo oscuro o claro.
  List<Color> get _overlayGradient => _dark
      ? const [
          Color(0x4D030712),
          Color(0x1406142C),
          Color(0x5C02040A),
        ]
      : const [
          Color(0x66FFFFFF),
          Color(0x1A9ED8FF),
          Color(0x52DCEFFF),
        ];
}
