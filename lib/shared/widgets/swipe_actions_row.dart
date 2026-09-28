import 'package:flutter/material.dart';

class SwipeActionsRow extends StatefulWidget {
  final String id;
  final Widget child;
  final List<SwipeAction> actions;
  final ValueNotifier<String?> openIdNotifier;
  final double actionSize;
  final double actionSpacing;

  const SwipeActionsRow({
    super.key,
    required this.id,
    required this.child,
    required this.actions,
    required this.openIdNotifier,
    this.actionSize = 48,
    this.actionSpacing = 8,
  });

  @override
  State<SwipeActionsRow> createState() => _SwipeActionsRowState();
}

class _SwipeActionsRowState extends State<SwipeActionsRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final double _actionsWidth;

  @override
  void initState() {
    super.initState();
    _actionsWidth = widget.actions.length * widget.actionSize +
        (widget.actions.length - 1) * widget.actionSpacing;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    widget.openIdNotifier.addListener(_onOpenIdChanged);
  }

  @override
  void dispose() {
    widget.openIdNotifier.removeListener(_onOpenIdChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onOpenIdChanged() {
    // Кто-то другой стал открытым → закрываемся
    if (widget.openIdNotifier.value != widget.id && _controller.value > 0) {
      _controller.animateTo(0, curve: Curves.easeOut);
    }
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final delta = details.primaryDelta ?? 0;
    // Сдвиг влево (отрицательный delta) → увеличиваем value
    final change = -delta / _actionsWidth;
    _controller.value = (_controller.value + change).clamp(0.0, 1.0);
  }

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;

    if (velocity < -200 || (velocity.abs() <= 200 && _controller.value > 0.5)) {
      // Открываемся
      _controller.animateTo(1, curve: Curves.easeOut);
      widget.openIdNotifier.value = widget.id;
    } else {
      // Закрываемся
      _controller.animateTo(0, curve: Curves.easeOut);
      if (widget.openIdNotifier.value == widget.id) {
        widget.openIdNotifier.value = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Слой с кнопками (под строкой)
        Positioned.fill(
          child: Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < widget.actions.length; i++) ...[
                  if (i > 0) SizedBox(width: widget.actionSpacing),
                  _ActionButton(
                    action: widget.actions[i],
                    size: widget.actionSize,
                    onTap: () {
                      widget.openIdNotifier.value = null;
                      widget.actions[i].onTap();
                    },
                  ),
                ],
              ],
            ),
          ),
        ),

        // Слой со строкой (спереди, сдвигается)
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(-_actionsWidth * _controller.value, 0),
              child: child,
            );
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: _onDragUpdate,
            onHorizontalDragEnd: _onDragEnd,
            onTap: () {
              // Тап по строке закрывает открытую
              if (widget.openIdNotifier.value != null) {
                widget.openIdNotifier.value = null;
              }
            },
            child: widget.child,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final SwipeAction action;
  final double size;
  final VoidCallback onTap;

  const _ActionButton({
    required this.action,
    required this.size,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: action.color,
          shape: BoxShape.circle,
        ),
        child: Icon(
          action.icon,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }
}

class SwipeAction {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const SwipeAction({
    required this.icon,
    required this.color,
    required this.onTap,
  });
}