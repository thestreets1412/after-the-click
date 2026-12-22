import 'package:flutter/widgets.dart';

import 'date_segments.dart';

class SevenDate extends StatelessWidget {
  const SevenDate({super.key, required this.text, this.height = 18});
  final String text;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: text,
    child: CustomPaint(
      size: Size(height * 4, height),
      painter: _SevenDatePainter(text),
    ),
  );
}

class _SevenDatePainter extends CustomPainter {
  _SevenDatePainter(this.text);
  final String text;
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    const r = DateSegments.radius, l = DateSegments.halfLength;
    var left = 1.0;
    for (final code in text.codeUnits) {
      if (code == 32) {
        left += DateSegments.gap;
        continue;
      }
      final mask = DateSegments.masks[code - 48];
      for (final (i, bar) in DateSegments.bars.indexed) {
        if (mask & (1 << i) == 0) continue;
        final (x, y, horizontal) = bar;
        Offset point(double a, double b) => Offset(
          left + x + (horizontal ? a : b),
          1 + y + (horizontal ? b : a),
        );
        path.addPolygon([
          point(-l, 0),
          point(-l + r, -r),
          point(l - r, -r),
          point(l, 0),
          point(l - r, r),
          point(-l + r, r),
        ], true);
      }
      left += DateSegments.spacing;
    }
    canvas.save();
    canvas.scale(size.width / 40, size.height / 10);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xffff5219)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .7),
    );
    canvas.drawPath(path, Paint()..color = const Color(0xffffa448));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SevenDatePainter oldDelegate) => oldDelegate.text != text;
}
