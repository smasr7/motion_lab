import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// A grey full circle with a teal arc on top, starting at 12 o'clock.
class RingPainter extends CustomPainter {
  RingPainter(this.sweep);

  /// 0.0 to 1.0
  final double sweep;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final center = size.center(Offset.zero);
    final radius = (math.min(size.width, size.height) - stroke) / 2;

    final track = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, track);

    final arc = Paint()
      ..color = Colors.teal
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * sweep,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(RingPainter oldDelegate) => oldDelegate.sweep != sweep;
}

/// Three dots that grow and shrink one after another.
class DotsPainter extends CustomPainter {
  DotsPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var i = 0; i < 3; i++) {
      final wave = math.sin((progress.value + i / 3) * 2 * math.pi);
      final r = 8 + 5 * wave;
      final x = size.width / 2 + (i - 1) * 36;
      canvas.drawCircle(Offset(x, size.height / 2), r, paint);
    }
  }

  @override
  bool shouldRepaint(DotsPainter oldDelegate) => oldDelegate.color != color;
}
