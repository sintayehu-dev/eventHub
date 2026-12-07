import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Three-dot "wave" loader. Each dot rises, swells and brightens in turn, then
/// settles back, so the dots ripple smoothly from left to right.
class SpinKitLoadingWidget extends StatefulWidget {
  final Color? color;
  final double? size;
  final Duration duration;

  const SpinKitLoadingWidget({
    super.key,
    this.color,
    this.size,
    this.duration = const Duration(milliseconds: 1100),
  });

  @override
  State<SpinKitLoadingWidget> createState() => _SpinKitLoadingWidgetState();
}

class _SpinKitLoadingWidgetState extends State<SpinKitLoadingWidget>
    with SingleTickerProviderStateMixin {
  static const int _dotCount = 3;
  // Fraction of the cycle between one dot starting and the next.
  static const double _stagger = 0.16;
  // Fraction of the cycle each dot spends moving; the rest is rest time.
  static const double _active = 0.55;

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void didUpdateWidget(SpinKitLoadingWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.duration != widget.duration) {
      _controller
        ..duration = widget.duration
        ..repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 0 → 1 → 0 pulse for the dot at [index], eased with a sine curve.
  double _pulse(int index) {
    final local = (_controller.value - index * _stagger) % 1.0;
    if (local > _active) return 0;
    return math.sin(local / _active * math.pi);
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).colorScheme.primary;
    final size = widget.size ?? 20.0;
    final dot = size * 0.34;

    return RepaintBoundary(
      child: SizedBox(
        width: size * 3,
        height: size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: List.generate(_dotCount, (i) {
                final t = Curves.easeInOut.transform(_pulse(i));
                return Transform.translate(
                  offset: Offset(0, -t * size * 0.28),
                  child: Transform.scale(
                    scale: 0.7 + 0.45 * t,
                    child: Container(
                      width: dot,
                      height: dot,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.35 + 0.65 * t),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}
