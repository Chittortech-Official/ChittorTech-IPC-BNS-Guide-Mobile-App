import 'dart:async';
import 'package:flutter/material.dart';

/// Native Flutter motion primitives matching Claude's `ANIMATION_SPECIFICATION.md`.
/// Respects [MediaQuery.disableAnimationsOf] across every transition.
class MotionKit {
  MotionKit._();

  static const Curve easeOutCubic = Curves.easeOutCubic;
  static const Curve easeOutQuad = Curves.easeOutQuad;
  static const Curve easeInOutQuad = Curves.easeInOutQuad;
  static const Curve easeOutExpo = Curves.easeOutCubic;

  static const Duration screenDuration = Duration(milliseconds: 300);
  static const Duration navDuration = Duration(milliseconds: 350);
  static const Duration cardExpandDuration = Duration(milliseconds: 300);
  static const Duration cardCollapseDuration = Duration(milliseconds: 250);
  static const Duration sheetInDuration = Duration(milliseconds: 320);
  static const Duration sheetOutDuration = Duration(milliseconds: 180);
  static const Duration dialogDuration = Duration(milliseconds: 200);
  static const Duration pressDuration = Duration(milliseconds: 120);

  static Duration dur(BuildContext context, Duration d) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : d;
}

/// Staggered card entrance (8px rise + fade, 300ms, 25ms stagger, 40ms base delay).
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.index,
    required this.child,
    this.duration = const Duration(milliseconds: 300),
    this.offsetY = 8.0,
  });

  final int index;
  final Widget child;
  final Duration duration;
  final double offsetY;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _slide;
  Timer? _delayTimer;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _fade = CurvedAnimation(parent: _controller, curve: MotionKit.easeOutQuad);
    _slide = Tween<double>(begin: widget.offsetY, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: MotionKit.easeOutQuad),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
      return;
    }
    final delayMs = (40 + widget.index * 25).clamp(40, 220);
    _delayTimer = Timer(Duration(milliseconds: delayMs), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Opacity(
        opacity: _fade.value,
        child: Transform.translate(
          offset: Offset(0, _slide.value),
          child: child,
        ),
      ),
      child: widget.child,
    );
  }
}

/// 120ms subtle press-scale feedback (0.97) for buttons and tappable tiles.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.scaleDown = 0.97,
  });

  final Widget child;
  final double scaleDown;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? widget.scaleDown : 1.0,
        duration: MotionKit.dur(context, MotionKit.pressDuration),
        curve: MotionKit.easeOutQuad,
        child: widget.child,
      ),
    );
  }
}

/// Dialog transition matching Claude's 200ms fade + 0.96->1.0 scale spec.
Future<T?> showClaudeDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  final duration = MotionKit.dur(context, MotionKit.dialogDuration);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: const Color(0x990B1F4B),
    transitionDuration: duration,
    pageBuilder: (ctx, _, _) => builder(ctx),
    transitionBuilder: (ctx, anim, _, child) {
      if (duration == Duration.zero) return child;
      final curved = CurvedAnimation(parent: anim, curve: MotionKit.easeOutQuad);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}
