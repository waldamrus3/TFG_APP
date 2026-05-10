import 'package:flutter/material.dart';

import '../models/task_models.dart';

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

  final List<TaskListItem> taskLists;
  final Map<int, String> colorHexById;
  final bool isDarkMode;
  final int? selectedContainerId;
  final ValueChanged<int?>? onContainerSelected;
  final bool interactionBlocked;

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

class _GlowBubble extends StatelessWidget {
  const _GlowBubble({required this.size, required this.color});

  final double size;
  final Color color;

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
