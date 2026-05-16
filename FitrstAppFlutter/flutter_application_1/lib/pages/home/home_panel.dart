part of '../home_pantalla.dart';

extension _HomePanel on _HomePageState {
  Widget _message({
    required IconData icon,
    required String title,
    required String body,
    required String button,
    required VoidCallback onTap,
  }) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _messageSurface,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: _muted),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _text,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, height: 1.5),
            ),
            const SizedBox(height: 14),
            FilledButton(
              onPressed: onTap,
              style: FilledButton.styleFrom(
                backgroundColor: _fab,
                foregroundColor: Colors.white,
              ),
              child: Text(button),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(Widget child, {Color? color, Color? border}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: color ?? _chipSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: border ?? _border),
      ),
      child: child,
    );
  }

  Widget _topChips(TaskListItem? selected) {
    final selectedColor = selected == null
        ? null
        : _colorById(selected.colorId, fallback: 1);

    return Wrap(
      spacing: 14,
      runSpacing: 14,
      children: [
        _chip(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.account_tree_outlined, color: Colors.blue),
              const SizedBox(width: 10),
              Text(
                '${_lists.length} contenedores',
                style: TextStyle(color: _text, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 14),
              Text('$_totalItems elementos', style: TextStyle(color: _muted)),
            ],
          ),
        ),
        if (selected != null && selectedColor != null)
          _chip(
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_typeIcon(selected.containerType), color: _text),
                const SizedBox(width: 10),
                Text(
                  selected.name,
                  style: TextStyle(color: _text, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            color: selectedColor.withValues(alpha: 0.22),
            border: selectedColor.withValues(alpha: 0.55),
          ),
      ],
    );
  }

  Widget _hintChip() {
    return _chip(
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome, color: Colors.orange),
          const SizedBox(width: 10),
          Text(
            _error ?? 'Selecciona un avatar para abrir su contenedor',
            style: TextStyle(color: _text),
          ),
        ],
      ),
    );
  }

  Widget _panel({required bool compact}) {
    final selected = _selectedList;

    return MouseRegion(
      onEnter: (_) => setState(() => _panelActive = true),
      onExit: (_) => setState(() => _panelActive = false),
      child: Listener(
        onPointerDown: (_) => setState(() => _panelActive = true),
        onPointerCancel: (_) => setState(() => _panelActive = false),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: _border),
            boxShadow: [
              BoxShadow(
                color: _panelShadow,
                blurRadius: 32,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: _panelContent(selected, compact),
        ),
      ),
    );
  }

  Widget _panelContent(TaskListItem? selected, bool compact) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return _message(
        icon: Icons.error_outline,
        title: 'No se pudo cargar el contenedor',
        body: _error!,
        button: 'Reintentar',
        onTap: _loadLists,
      );
    }

    if (_lists.isEmpty) {
      return _message(
        icon: Icons.inbox_outlined,
        title: 'No hay contenedores',
        body: 'Crea uno nuevo y aparecera en la escena.',
        button: 'Crear contenedor',
        onTap: _showListDialog,
      );
    }

    if (selected == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.touch_app_outlined, size: 42, color: _muted),
              const SizedBox(height: 14),
              Text(
                'Selecciona un avatar',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _text,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                compact
                    ? 'Pulsa un avatar para ver su contenedor.'
                    : 'Haz clic en cualquier avatar de la escena para abrir aqui su contenedor.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _muted, height: 1.5),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: _colorById(selected.colorId, fallback: 1),
              child: Icon(_typeIcon(selected.containerType), color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selected.name,
                    style: TextStyle(
                      color: _text,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_typeLabel(selected.containerType)} | ${selected.tasks.length} elementos',
                    style: TextStyle(color: _muted),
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
              onPressed: () => _showTaskDialog(initialTaskListId: selected.id),
              style: FilledButton.styleFrom(
                backgroundColor: _colorById(selected.colorId, fallback: 1),
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.add),
              label: const Text('Nuevo elemento'),
            ),
            OutlinedButton.icon(
              onPressed: () => _showListDialog(taskList: selected),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Editar'),
            ),
            OutlinedButton.icon(
              onPressed: () => _deleteList(selected),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
              ),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Eliminar'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Divider(color: _border),
        const SizedBox(height: 18),
        Expanded(
          child: selected.tasks.isEmpty
              ? Center(
                  child: Text(
                    'Este contenedor aun no tiene contenido.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _muted),
                  ),
                )
              : ListView.builder(
                  itemCount: selected.tasks.length,
                  itemBuilder: (_, i) => _taskCard(selected, selected.tasks[i]),
                ),
        ),
      ],
    );
  }

  Widget _themeButton() {
    final authTheme = AuthThemeScope.of(context);

    return InkWell(
      onTap: authTheme.toggleTheme,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: _surface.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: _border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: _text,
              size: 21,
            ),
            const SizedBox(width: 8),
            Text(
              _dark ? 'Claro' : 'Oscuro',
              style: TextStyle(color: _text, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _desktop(BoxConstraints constraints, TaskListItem? selected) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _topChips(selected),
              const Spacer(),
              Align(
                alignment: Alignment.bottomLeft,
                child: _hintChip(),
              ),
            ],
          ),
        ),
        if (selected != null) ...[
          const SizedBox(width: 24),
          SizedBox(
            width: constraints.maxWidth >= 1400 ? 430 : 380,
            child: _panel(compact: false),
          ),
        ],
      ],
    );
  }

  Widget _compact(BoxConstraints constraints, TaskListItem? selected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _topChips(null),
        const Spacer(),
        if (selected != null)
          SizedBox(
            height: constraints.maxHeight * 0.48,
            width: double.infinity,
            child: _panel(compact: true),
          ),
      ],
    );
  }
}
