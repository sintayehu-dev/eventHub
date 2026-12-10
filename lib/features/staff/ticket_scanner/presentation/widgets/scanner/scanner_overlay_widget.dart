import 'package:eventhub/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Dark scrim with a rounded scan window, accent corner brackets and a
/// sweeping scan line. The window is centred a little above the middle so the
/// bottom panel never covers it.
class ScannerOverlayWidget extends StatefulWidget {
  final bool isScanning;

  const ScannerOverlayWidget({
    super.key,
    required this.isScanning,
  });

  /// Window rectangle inside [size]; shared with the painter.
  static Rect windowFor(Size size) {
    final side = (size.width * 0.68).clamp(180.0, 300.0);
    final center = Offset(size.width / 2, size.height * 0.40);
    return Rect.fromCenter(center: center, width: side, height: side);
  }

  @override
  State<ScannerOverlayWidget> createState() => _ScannerOverlayWidgetState();
}

class _ScannerOverlayWidgetState extends State<ScannerOverlayWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _line = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _line.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final window = ScannerOverlayWidget.windowFor(size);

        return Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: CustomPaint(
                painter: _ScrimPainter(window, 28.r),
              ),
            ),
            Positioned.fromRect(
              rect: window,
              child: IgnorePointer(
                child: Stack(
                  children: [
                    for (final c in _Corner.values) _bracket(c),
                    if (widget.isScanning)
                      AnimatedBuilder(
                        animation: _line,
                        builder: (context, _) => Positioned(
                          left: 22.w,
                          right: 22.w,
                          top: 22.w + (window.height - 44.w - 3) * _line.value,
                          child: Container(
                            height: 3,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.accent.withValues(alpha: 0),
                                  AppColors.accent,
                                  AppColors.accent.withValues(alpha: 0),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      AppColors.accent.withValues(alpha: 0.5),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _bracket(_Corner c) {
    const side = BorderSide(color: AppColors.accent, width: 4);
    const none = BorderSide.none;
    return Positioned(
      top: c.isTop ? 0 : null,
      bottom: c.isTop ? null : 0,
      left: c.isLeft ? 0 : null,
      right: c.isLeft ? null : 0,
      child: Container(
        width: 40.w,
        height: 40.w,
        decoration: BoxDecoration(
          border: Border(
            top: c.isTop ? side : none,
            bottom: c.isTop ? none : side,
            left: c.isLeft ? side : none,
            right: c.isLeft ? none : side,
          ),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(c == _Corner.tl ? 28.r : 0),
            topRight: Radius.circular(c == _Corner.tr ? 28.r : 0),
            bottomLeft: Radius.circular(c == _Corner.bl ? 28.r : 0),
            bottomRight: Radius.circular(c == _Corner.br ? 28.r : 0),
          ),
        ),
      ),
    );
  }
}

enum _Corner {
  tl(true, true),
  tr(true, false),
  bl(false, true),
  br(false, false);

  const _Corner(this.isTop, this.isLeft);
  final bool isTop;
  final bool isLeft;
}

class _ScrimPainter extends CustomPainter {
  _ScrimPainter(this.window, this.radius);

  final Rect window;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(RRect.fromRectAndRadius(window, Radius.circular(radius)));
    canvas.drawPath(
      path,
      Paint()..color = AppColors.primaryDark.withValues(alpha: 0.72),
    );
  }

  @override
  bool shouldRepaint(_ScrimPainter old) =>
      old.window != window || old.radius != radius;
}
