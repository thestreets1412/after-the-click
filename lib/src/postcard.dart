import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Original screen-printed landscape and rangefinder. No stored photo is read.
class Postcard extends CustomPainter {
  const Postcard({this.camera = true});
  final bool camera;
  @override
  bool shouldRepaint(Postcard oldDelegate) => camera != oldDelegate.camera;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 350, size.height / 232);
    final p = Paint();
    void box(
      double x,
      double y,
      double w,
      double h,
      int color, [
      double radius = 0,
      List<Color>? colors,
    ]) {
      final r = Rect.fromLTWH(x, y, w, h);
      p.color = Color(color);
      p.shader = colors == null
          ? null
          : LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: colors,
            ).createShader(r);
      canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(radius)), p);
      p.shader = null;
    }

    void dot(double x, double y, double radius, int color) {
      canvas.drawCircle(Offset(x, y), radius, p..color = Color(color));
    }

    void line(
      double x,
      double y,
      double xx,
      double yy,
      int color, [
      double width = 1,
    ]) {
      canvas.drawLine(
        Offset(x, y),
        Offset(xx, yy),
        p
          ..color = Color(color)
          ..strokeWidth = width,
      );
    }

    void label(String s, double x, double y, double font, int color) {
      (TextPainter(
        text: TextSpan(
          text: s,
          style: TextStyle(
            color: Color(color),
            fontFamily: 'monospace',
            fontSize: font,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout()).paint(canvas, Offset(x, y));
    }

    const dark = 0xff242627, cream = 0xffffedc3;
    box(0, 0, 350, 232, cream, 0, const [
      Color(0xff89acaa),
      Color(0xffebd7ab),
      Color(0xffffad74),
    ]);
    dot(263, 65, 34, 0xffffe4a0);
    final rng = Random(71);
    for (final pos in [
      const Offset(28, 39),
      const Offset(245, 79),
      const Offset(123, 27),
    ]) {
      for (var i = 0; i < 17; i++) {
        box(
          pos.dx + rng.nextDouble() * 48,
          pos.dy + rng.nextDouble() * 7,
          12 + rng.nextDouble() * 39,
          1.7,
          0x60fff1cd,
          1,
        );
      }
    }
    for (var i = 0; i < 3; i++) {
      final x = 168.0 + 13 * i, y = i == 1 ? 40.0 : 34.0;
      line(x - 4, y - 2, x, y, 0xff47483c);
      line(x, y, x + 4, y - 3, 0xff47483c);
    }
    for (var i = 0; i < 3; i++) {
      final ridge = Path()..moveTo(0, 155);
      for (var x = 0.0; x <= 350; x += 2) {
        ridge.lineTo(
          x,
          87 +
              17 * i +
              sin(x / 43 + i) * 12 +
              sin(x / 17 + i) * 6 +
              sin(x / 7) * 2 +
              rng.nextDouble() * 2,
        );
      }
      canvas.drawPath(
        ridge
          ..lineTo(350, 155)
          ..close(),
        p..color = Color([0xffa69476, 0xff728477, 0xff3c605b][i]),
      );
    }
    box(0, 141, 350, 91, dark, 0, const [Color(0xff86a18d), Color(0xff315850)]);
    for (var i = 0; i < 180; i++) {
      final x = rng.nextDouble() * 350, y = 141 + rng.nextDouble() * 91;
      line(
        x,
        y,
        min(350, x + rng.nextDouble() * 23),
        y,
        (x - 260).abs() < 28 ? 0x9affda8c : 0x45ffefc4,
        .8,
      );
    }
    for (final x in [27.0, 318.0]) {
      final y = x == 27 ? 161.0 : 150.0;
      line(x - 8, y, x + 8, y, 0xff383a31, 2);
      line(x, y, x, y - 19, dark);
      canvas.drawPath(
        Path()
          ..moveTo(x - 1, y - 18)
          ..lineTo(x - 7, y - 3)
          ..lineTo(x - 1, y - 3)
          ..close(),
        p..color = const Color(cream),
      );
    }
    if (camera) {
      canvas.save();
      canvas.translate(174, 137);
      canvas.rotate(-.079);
      canvas.drawOval(
        const Rect.fromLTWH(-118, 47, 240, 27),
        Paint()
          ..color = const Color(0x600f201e)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
      const metal = [
        Color(0xffa59b88),
        Color(0xfffff2d8),
        Color(0xffc9bda5),
        Color(0xff958d80),
      ];
      for (final x in [-86.0, -44.0, 64.0]) {
        box(x, -65, 26, 12, dark, 3);
        for (var j = 2; j < 25; j += 3) {
          line(x + j, -63, x + j, -55, 0xff908a78);
        }
        box(x, -66, 26, 3, cream, 1);
      }
      box(-109, -56, 218, 118, dark, 10);
      box(-107, -55, 214, 114, cream, 9, metal);
      box(-107, -18, 214, 68, 0xff392e27, 3);
      for (var i = 0; i < 3000; i++) {
        dot(
          -105 + rng.nextDouble() * 210,
          -17 + rng.nextDouble() * 66,
          .58,
          0x405e5446,
        );
      }
      box(-92, -46, 32, 21, dark, 3);
      box(-88, -43, 24, 15, 0xff46625c, 2);
      line(-86, -30, -72, -42, 0x99ffffff, 2);
      box(-54, -44, 13, 16, dark, 2);
      for (var i = 0; i < 4; i++) {
        line(-52 + 3.0 * i, -42, -52 + 3.0 * i, -30, 0xffbfb395);
      }
      label('ATC', 60, -46, 13, dark);
      label('12', 72, 23, 11, cream);
      dot(-71, 1, 7, 0xffb8ae9c);
      dot(-71, 1, 5, 0xffdc4b24);
      canvas.translate(6, 3);
      dot(2, 4, 62, 0x66000000);
      dot(0, 0, 62, dark);
      box(-60, -60, 120, 120, cream, 60, metal);
      dot(0, 0, 56, dark);
      for (var i = 0; i < 100; i++) {
        canvas.rotate(pi / 50);
        line(0, 50, 0, 55, 0xff837f74, 1.4);
      }
      dot(0, 0, 48, 0xffbbae93);
      dot(0, 0, 46, 0xff201f1c);
      for (final r in [35.0, 32.0, 29.0]) {
        dot(0, 0, r, 0xff655f50);
        dot(0, 0, r - 1, 0xff131917);
      }
      label('AFTER', -16, -44, 8, cream);
      label('THE CLICK', -23, 35, 8, cream);
      dot(0, 0, 26, 0xff2a514e);
      dot(1, 0, 20, 0xff18262d);
      dot(0, 0, 13, 0xff0a1014);
      dot(-9, -10, 8, 0x704dacc2);
      dot(-14, -14, 4, 0xc0fffce2);
      dot(10, 12, 5, 0x90875b4c);
      canvas.restore();
    }
    for (var i = 0; i < 11000; i++) {
      dot(
        rng.nextDouble() * 350,
        rng.nextDouble() * 232,
        .49,
        i.isEven ? 0x27fff4d7 : 0x200a120e,
      );
    }
    canvas.restore();
  }
}
