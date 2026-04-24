import 'package:flutter/material.dart';

class InteractiveHoverButton extends StatefulWidget {
  const InteractiveHoverButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.backgroundColor,
    required this.foregroundColor,
    this.hoverColor,
    this.height = 56,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? hoverColor;
  final double height;
  final bool isLoading;

  @override
  State<InteractiveHoverButton> createState() => _InteractiveHoverButtonState();
}

class _InteractiveHoverButtonState extends State<InteractiveHoverButton> {
  bool _isHovered = false;

  bool get _isEnabled => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final hoverColor = widget.hoverColor ?? widget.backgroundColor.withValues(alpha: 0.92);

    return MouseRegion(
      onEnter: (_) {
        setState(() {
          _isHovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _isHovered = false;
        });
      },
      cursor: _isEnabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        height: widget.height,
        decoration: BoxDecoration(
          color: _isEnabled
              ? (_isHovered ? hoverColor : widget.backgroundColor)
              : widget.backgroundColor.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(16),
          boxShadow: _isEnabled
              ? [
                  BoxShadow(
                    color: widget.backgroundColor.withValues(alpha: _isHovered ? 0.30 : 0.20),
                    blurRadius: _isHovered ? 26 : 18,
                    offset: Offset(0, _isHovered ? 10 : 6),
                  ),
                ]
              : const [],
        ),
        transform: Matrix4.identity()..translate(0.0, _isHovered && _isEnabled ? -2.0 : 0.0),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _isEnabled ? widget.onPressed : null,
            borderRadius: BorderRadius.circular(16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    left: _isHovered && _isEnabled ? 0 : 14,
                    right: _isHovered && _isEnabled ? 0 : -36,
                    child: IgnorePointer(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          color: widget.foregroundColor,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                  widget.isLoading
                      ? SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: widget.foregroundColor,
                          ),
                        )
                      : Text(
                          widget.label,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: widget.foregroundColor,
                          ),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
