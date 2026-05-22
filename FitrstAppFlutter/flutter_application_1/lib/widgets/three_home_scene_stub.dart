import 'package:flutter/material.dart';

import '../models/task_models.dart';

/// `ThreeHomeScene` es una versión simplificada de la escena de Home.
///
/// Esta versión se usa como "stub", es decir, como reemplazo sencillo
/// cuando la implementación completa de la escena 3D no está disponible
/// o no se necesita en una plataforma concreta.
///
/// En lugar de dibujar objetos interactivos complejos, esta clase muestra
/// un fondo decorativo con luces suaves.
///
/// Así la pantalla Home sigue teniendo una base visual agradable,
/// aunque no esté activa la versión más avanzada de la escena.
class ThreeHomeScene extends StatelessWidget {
  const ThreeHomeScene({
    super.key,
    required this.taskLists,
    required this.colorHexById,
    required this.isDarkMode,
    this.selectedContainerId,
    this.onContainerSelected,
    this.interactionBlocked = false,
  });

  /// Lista de contenedores que existirían en la escena.
  ///
  /// En esta versión simplificada no se usan directamente para dibujar,
  /// pero se mantienen como parámetro para que la interfaz pública
  /// del widget sea compatible con la versión completa.
  final List<TaskListItem> taskLists;

  /// Mapa de colores en formato hexadecimal.
  ///
  /// Igual que `taskLists`, aquí se conserva por compatibilidad
  /// con la versión completa de la escena.
  final Map<int, String> colorHexById;

  /// Indica si la aplicación está en modo oscuro.
  ///
  /// En este stub tampoco se usa directamente, pero se mantiene
  /// para que el widget pueda sustituir a la versión real sin romper código.
  final bool isDarkMode;

  /// ID del contenedor actualmente seleccionado.
  ///
  /// Se conserva por compatibilidad con la escena completa,
  /// aunque aquí no se use para cambiar el dibujo.
  final int? selectedContainerId;

  /// Función que se llamaría al seleccionar un contenedor.
  ///
  /// En esta versión de respaldo no hay selección real,
  /// pero el parámetro sigue existiendo para mantener la misma estructura.
  final ValueChanged<int?>? onContainerSelected;

  /// Indica si la interacción con la escena debería estar bloqueada.
  ///
  /// En la escena completa serviría para evitar pulsaciones o acciones
  /// mientras el usuario usa otros elementos de la interfaz.
  final bool interactionBlocked;

  /// Construye el fondo visual simplificado.
  ///
  /// Aquí se dibuja:
  ///
  /// - un degradado oscuro de fondo
  /// - dos burbujas luminosas decorativas
  ///
  /// El objetivo no es mostrar información interactiva,
  /// sino mantener una atmósfera visual parecida a la de la escena real.
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topLeft,
          radius: 1.4,
          colors: [Color(0xFF13213B), Color(0xFF050816)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -60,
            top: -80,
            child: _GlowBubble(
              size: 220,
              color: const Color(0xFF4C8DFF).withValues(alpha: 0.24),
            ),
          ),
          Positioned(
            right: -30,
            bottom: 20,
            child: _GlowBubble(
              size: 180,
              color: const Color(0xFFFF8A5B).withValues(alpha: 0.20),
            ),
          ),
        ],
      ),
    );
  }
}

/// `_GlowBubble` dibuja una mancha de luz circular decorativa.
///
/// Se usa como pieza auxiliar dentro del fondo de `ThreeHomeScene`
/// para crear una sensación de profundidad y ambiente.
///
/// No tiene lógica interactiva: solo aporta estilo visual.
class _GlowBubble extends StatelessWidget {
  const _GlowBubble({required this.size, required this.color});

  /// Tamaño de la burbuja luminosa.
  final double size;

  /// Color de la luz.
  final Color color;

  /// Construye un círculo difuminado con sombra.
  ///
  /// La sombra grande hace que el círculo parezca una luz suave
  /// en lugar de una figura sólida normal.
  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(color: color, blurRadius: 80, spreadRadius: 20),
        ],
      ),
    );
  }
}
