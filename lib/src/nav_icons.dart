import 'package:flutter/widgets.dart';

/// Store, darkroom, camera, album and Bluetooth inbox, in tab order.
class NavIcon extends StatelessWidget {
  const NavIcon({super.key, required this.index, required this.color})
    : assert(index >= 0 && index < 5);

  final int index;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(26),
    painter: _NavPainter(index, color),
  );
}

class _NavPainter extends CustomPainter {
  const _NavPainter(this.index, this.color);

  final int index;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / 26;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(scale);
    if (index == 2) canvas.rotate(-0.14);
    canvas.translate(-13, -13);

    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.85
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final ink = Paint()..color = color;
    void line(double x, double y, double u, double v) =>
        canvas.drawLine(Offset(x, y), Offset(u, v), pen);
    void frame(double x, double y, double u, double v, double radius) => canvas
        .drawRRect(RRect.fromLTRBR(x, y, u, v, Radius.circular(radius)), pen);
    void dot(double x, double y) => canvas.drawCircle(Offset(x, y), 1.15, ink);

    switch (index) {
      case 0:
        // A shop bag carrying a short perforated strip.
        canvas.drawPath(
          Path()
            ..moveTo(9, 8)
            ..lineTo(9, 6)
            ..cubicTo(9, 1, 17, 1, 17, 6)
            ..lineTo(17, 8),
          pen,
        );
        frame(4, 8, 22, 23, 2.5);
        line(9, 8, 9, 23);
        line(17, 8, 17, 23);
        for (final x in [6.5, 19.5]) {
          dot(x, 13);
          dot(x, 18);
        }
      case 1:
        // A fresh print clipped to the drying line.
        line(2, 5, 24, 5);
        frame(5, 5, 21, 23, 1.5);
        line(9, 2.5, 9, 8);
        line(17, 2.5, 17, 8);
        line(5, 19, 21, 19);
        canvas.drawPath(
          Path()
            ..moveTo(5, 17)
            ..lineTo(10, 12)
            ..lineTo(17, 19),
          pen,
        );
        dot(17, 12);
      case 2:
        // Keep the tilt of the brand camera and the horizon level.
        canvas.drawPath(
          Path()
            ..moveTo(5, 7)
            ..lineTo(8, 7)
            ..lineTo(10, 4)
            ..lineTo(16, 4)
            ..lineTo(18, 7)
            ..lineTo(21, 7)
            ..quadraticBezierTo(24, 7, 24, 10)
            ..lineTo(24, 19)
            ..quadraticBezierTo(24, 22, 21, 22)
            ..lineTo(5, 22)
            ..quadraticBezierTo(2, 22, 2, 19)
            ..lineTo(2, 10)
            ..quadraticBezierTo(2, 7, 5, 7)
            ..close(),
          pen,
        );
        dot(5.5, 10.5);
        canvas.drawCircle(const Offset(13, 14), 5, pen);
        canvas.save();
        canvas.translate(13, 14);
        canvas.rotate(0.14);
        canvas.drawArc(
          const Rect.fromLTWH(-2.6, -2.6, 5.2, 5.2),
          -3.14159,
          3.14159,
          true,
          ink,
        );
        line(-2, 2, 2, 2);
        canvas.restore();
      case 3:
        // Bound keepsake album with a small cover photo.
        frame(5, 3, 22, 23, 2);
        line(9, 3, 9, 23);
        for (final y in <double>[8, 13, 18]) {
          line(2.5, y, 6, y);
        }
        frame(12.5, 8, 18.5, 15, 0.6);
        line(12.5, 12, 18.5, 12);
      case 4:
        // Bluetooth above the open receiving tray.
        canvas.drawPath(
          Path()
            ..moveTo(8, 5)
            ..lineTo(17.5, 13)
            ..lineTo(13, 17)
            ..lineTo(13, 2)
            ..lineTo(17.5, 6)
            ..lineTo(8, 14),
          pen,
        );
        canvas.drawPath(
          Path()
            ..moveTo(3, 16)
            ..lineTo(3, 20)
            ..quadraticBezierTo(3, 23, 6, 23)
            ..lineTo(20, 23)
            ..quadraticBezierTo(23, 23, 23, 20)
            ..lineTo(23, 16),
          pen,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NavPainter oldDelegate) =>
      index != oldDelegate.index || color != oldDelegate.color;
}
