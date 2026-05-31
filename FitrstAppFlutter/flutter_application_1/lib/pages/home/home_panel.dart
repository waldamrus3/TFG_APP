part of '../home_pantalla.dart';

/// Esta extensión reúne las funciones que construyen el panel principal
/// de la pantalla Home.
///
/// Este panel es la parte de la interfaz que muestra información útil
/// sobre los contenedores y su contenido.
///
/// Aquí se define:
///
/// - los mensajes de estado
/// - los pequeños resúmenes visuales o "chips"
/// - el panel con la información del contenedor seleccionado
/// - la distribución para pantallas grandes y pequeñas
///
/// Separar esta lógica ayuda a que el archivo principal de Home
/// sea más fácil de entender.
extension _HomePanel on _HomePageState {
  /// Crea un mensaje visual centrado dentro del panel.
  ///
  /// Se usa cuando no se puede mostrar el contenido normal
  /// y en su lugar hay que informar al usuario de algo.
  ///
  /// Por ejemplo:
  ///
  /// - que hubo un error
  /// - que todavía no hay contenedores
  /// - que debe realizar una acción
  ///
  /// Además del texto, incluye un botón para que el usuario
  /// pueda reaccionar directamente, como volver a intentar o crear algo.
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

  /// Crea un "chip" visual reutilizable.
  ///
  /// Un chip es una pequeña cápsula de información.
  ///
  /// En esta pantalla se usa para mostrar resúmenes rápidos,
  /// como el número de contenedores o el nombre del contenedor seleccionado.
  ///
  /// Esta función actúa como una plantilla: recibe el contenido
  /// y opcionalmente permite cambiar su color de fondo o de borde.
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

  /// Construye la fila superior de chips informativos.
  ///
  /// Aquí se muestran pequeños resúmenes de la pantalla:
  ///
  /// - cuántos contenedores hay
  /// - cuántos elementos hay en total
  /// - qué contenedor está seleccionado, si existe uno
  ///
  /// Si hay un contenedor seleccionado, se añade también un chip especial
  /// con su nombre, su icono y su color.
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

  /// Crea un chip de ayuda en la parte inferior de la pantalla.
  ///
  /// Su objetivo es orientar al usuario.
  ///
  /// Si existe un error, enseña ese error.
  /// Si no hay error, muestra una pista sobre qué debe hacer:
  /// seleccionar un avatar para abrir su contenedor.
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

  /// Construye el panel principal donde se muestra el contenedor seleccionado.
  ///
  /// `compact` indica si estamos en una versión más pequeña del diseño,
  /// pensada para pantallas reducidas.
  ///
  /// Además de dibujar el panel, esta función detecta interacción del usuario
  /// con el ratón o el puntero.
  ///
  /// Eso se usa para marcar `_panelActive` y así bloquear ciertas interacciones
  /// con la escena de fondo mientras el usuario está usando el panel.
  Widget _panel({required bool compact}) {
    final selected = _selectedList;

    return MouseRegion(
      onEnter: (_) => _updateState(() => _panelActive = true),
      onExit: (_) => _updateState(() => _panelActive = false),
      child: Listener(
        onPointerDown: (_) => _updateState(() => _panelActive = true),
        onPointerCancel: (_) => _updateState(() => _panelActive = false),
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

  /// Decide qué contenido debe aparecer dentro del panel.
  ///
  /// Esta función no siempre muestra lo mismo.
  /// Primero revisa en qué estado está la pantalla y, según eso,
  /// enseña una cosa u otra.
  ///
  /// Los posibles estados principales son:
  ///
  /// - cargando datos
  /// - error al cargar
  /// - no hay contenedores
  /// - no hay ningún contenedor seleccionado
  /// - hay un contenedor seleccionado y se puede mostrar su contenido
  Widget _panelContent(TaskListItem? selected, bool compact) {
    /// Mientras los datos se están cargando, se muestra un indicador visual
    /// para que el usuario entienda que la app está trabajando.
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    /// Si ocurrió un error, se muestra un mensaje con un botón para reintentar.
    if (_error != null) {
      return _message(
        icon: Icons.error_outline,
        title: 'No se pudo cargar el contenedor',
        body: _error!,
        button: 'Reintentar',
        onTap: _loadLists,
      );
    }

    /// Si no hay ningún contenedor creado, se invita al usuario a crear uno.
    if (_lists.isEmpty) {
      return _message(
        icon: Icons.inbox_outlined,
        title: 'No hay contenedores',
        body: 'Crea uno nuevo y aparecera en la escena.',
        button: 'Crear contenedor',
        onTap: _showListDialog,
      );
    }

    /// Si sí existen contenedores pero todavía no se ha elegido uno,
    /// se muestra una ayuda visual explicando qué debe hacer el usuario.
    ///
    /// El mensaje cambia un poco entre vista compacta y vista de escritorio,
    /// porque en móvil suele hablarse de "pulsa" y en escritorio de "haz clic".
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

    /// Si hay un contenedor seleccionado, aquí se muestra su contenido real.
    ///
    /// Esta parte enseña:
    ///
    /// - el icono y nombre del contenedor
    /// - el tipo de contenedor
    /// - cuántos elementos tiene
    /// - botones para crear, editar o eliminar
    /// - la lista de elementos guardados dentro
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
        /// Estos botones permiten actuar directamente sobre el contenedor actual.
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
        /// Si el contenedor no tiene elementos, se informa de ello.
        ///
        /// Si sí tiene contenido, se crea una lista desplazable
        /// con una tarjeta por cada elemento.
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

  /// Crea el botón para cambiar entre modo claro y modo oscuro.
  ///
  /// El botón cambia tanto el icono como el texto según el tema actual,
  /// para que el usuario sepa cuál es el modo que puede activar.
  ///
  /// Al pulsarlo, llama a `toggleTheme` del controlador de tema.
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

  /// Construye la distribución de la pantalla para escritorio.
  ///
  /// En pantallas anchas se aprovecha mejor el espacio:
  ///
  /// - a la izquierda se quedan los chips y la pista inferior
  /// - a la derecha aparece el panel del contenedor seleccionado
  ///
  /// Si no hay nada seleccionado, no se muestra el panel.
  Widget _desktop(BoxConstraints constraints, TaskListItem? selected) {
    final panelWidth = constraints.maxWidth >= 1460
        ? 430.0
        : constraints.maxWidth >= 1320
            ? 390.0
            : 360.0;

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
            width: panelWidth,
            child: _panel(compact: false),
          ),
        ],
      ],
    );
  }

  /// Construye la distribución compacta, pensada para pantallas pequeñas.
  ///
  /// En este caso los elementos se colocan en vertical
  /// porque no hay tanto ancho disponible.
  ///
  /// El panel aparece en la parte inferior solo cuando hay un contenedor
  /// seleccionado.
  Widget _compact(BoxConstraints constraints, TaskListItem? selected) {
    final maxPanelHeight = (constraints.maxHeight - 110).clamp(
      220.0,
      double.infinity,
    );
    final desiredPanelHeight = constraints.maxHeight * 0.52;
    final panelHeight = desiredPanelHeight.clamp(220.0, maxPanelHeight);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _topChips(selected),
        const SizedBox(height: 16),
        if (selected != null)
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                height: panelHeight,
                width: double.infinity,
                child: _panel(compact: true),
              ),
            ),
          ),
      ],
    );
  }
}
