part of '../home_pantalla.dart';

class _ColorChoice {
  const _ColorChoice(this.id, this.name, this.label, this.color);

  final int id;
  final String name;
  final String label;
  final Color color;
}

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

const Map<String, String> _typeLabels = {
  'task_list': 'Lista de tareas',
  'reminder': 'Recordatorios',
  'notes': 'Bloc de notas',
};

const Map<String, String> _itemLabels = {
  'task_list': 'tarea',
  'reminder': 'recordatorio',
  'notes': 'nota',
};

const Map<String, IconData> _typeIcons = {
  'task_list': Icons.checklist_rounded,
  'reminder': Icons.alarm,
  'notes': Icons.sticky_note_2_outlined,
};

extension _HomeConstants on _HomePageState {
  bool get _dark => AuthThemeScope.of(context).isDarkMode;

  TaskListItem? get _selectedList {
    final id = _selectedId;
    if (id == null) return null;
    return _findListById(id);
  }

  int get _totalItems => _lists.fold(0, (sum, e) => sum + e.tasks.length);

  bool get _sceneBlocked => _panelActive || _dialogBlocks > 0;

  Color get _bg => _dark ? const Color(0xFF050816) : const Color(0xFFEAF4FF);
  Color get _appBar => _dark ? const Color(0x29000000) : const Color(0xCCF6FBFF);
  Color get _surface => _dark ? const Color(0xE6141C31) : const Color(0xEAFDFFFE);
  Color get _surface2 => _dark ? const Color(0xFF1E2636) : Colors.white;
  Color get _text => _dark ? Colors.white : const Color(0xFF1D3448);
  Color get _muted => _dark ? const Color(0xFF9FB0D0) : const Color(0xFF5F7890);
  Color get _border => _dark ? const Color(0x1FFFFFFF) : const Color(0xFFC9DCEC);
  Color get _fab => _dark ? const Color(0xFF4C8DFF) : const Color(0xFF127C88);
  Color get _dialogShadow => Colors.black.withValues(alpha: _dark ? 0.28 : 0.10);
  Color get _panelShadow => Colors.black.withValues(alpha: _dark ? 0.35 : 0.12);
  Color get _noteCard => _dark ? const Color(0xFF352C17) : const Color(0xFFFFF9DF);
  Color get _reminderCard => _dark ? const Color(0xFF392517) : const Color(0xFFFFF1E2);
  Color get _taskCardPending => _dark ? const Color(0xFF1E2636) : const Color(0xFFF7FBFF);
  Color get _taskCardCompleted => _dark ? const Color(0xFF1D3324) : const Color(0xFFE6F6EA);
  Color get _messageSurface => _surface2.withValues(alpha: _dark ? 0.08 : 1);
  Color get _chipSurface => _surface.withValues(alpha: 0.85);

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
