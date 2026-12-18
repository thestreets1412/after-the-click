import 'dart:math';

import 'package:material_ui/material_ui.dart';

abstract class _Still extends CustomPainter {
  const _Still();
  @override
  bool shouldRepaint(covariant _Still oldDelegate) => false;
}

class SampleEnvelope extends _Still {
  const SampleEnvelope();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360, size.height / 280);
    final paint = Paint();
    void panel(List<Offset> points, int color) {
      canvas.drawPath(
        Path()..addPolygon(points, true),
        paint..color = Color(color),
      );
    }

    final shape = Path()..addRect(const Rect.fromLTWH(0, 68, 360, 206));
    canvas.drawShadow(shape, Colors.black54, 6, false);
    canvas.drawPath(shape, paint..color = const Color(0xffad774c));
    canvas.save();
    canvas.translate(64, 3);
    canvas.rotate(.075);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 255, 183),
      paint..color = const Color(0xfffffaed),
    );
    canvas.translate(8, 8);
    const SampleScene(night: false).paint(canvas, const Size(239, 160));
    canvas.restore();
    panel(const [Offset(0, 68), Offset(215, 199), Offset(0, 274)], 0xffdfaf72);
    panel(const [
      Offset(360, 68),
      Offset(145, 199),
      Offset(360, 274),
    ], 0xffeabe81);
    panel(const [
      Offset(0, 274),
      Offset(180, 161),
      Offset(360, 274),
    ], 0xfff4cd93);
    canvas.drawCircle(
      const Offset(180, 174),
      27,
      paint..color = const Color(0xff9b3520),
    );
    canvas.drawCircle(
      const Offset(180, 174),
      21,
      paint..color = const Color(0xffc55024),
    );
    for (final rotation in [0.0, pi / 2]) {
      canvas.save();
      canvas.translate(180, 174);
      canvas.rotate(rotation);
      panel(const [
        Offset(-3, 0),
        Offset(0, -14),
        Offset(3, 0),
        Offset(0, 14),
      ], 0xffffefcc);
      canvas.restore();
    }
    canvas.restore();
  }
}

class SampleFilm extends _Still {
  const SampleFilm();
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size);
    final step = size.width / 12;
    for (final y in [5.0, size.height - 15]) {
      for (var i = 0; i < 12; i++) {
        path.addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH((i + .25) * step, y, step * .5, 10),
            const Radius.circular(2),
          ),
        );
      }
    }
    canvas.drawPath(path, Paint()..color = const Color(0xff6a351e));
  }
}

class InkHeart extends _Still {
  const InkHeart();
  @override
  void paint(Canvas canvas, Size size) {
    final line = Path()
      ..moveTo(2, 24)
      ..quadraticBezierTo(28, 14, 76, 20)
      ..moveTo(40, 28)
      ..cubicTo(3, 7, 32, -6, 38, 10)
      ..cubicTo(50, -7, 71, 7, 37, 29);
    canvas.drawPath(
      line,
      Paint()
        ..color = const Color(0xff943520)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }
}

/// Two stops on a day trip, printed with a fixed grain pattern.
class SampleScene extends _Still {
  const SampleScene({required this.night});
  final bool night;
  @override
  bool shouldRepaint(SampleScene oldDelegate) => night != oldDelegate.night;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 360, size.height / 240);
    final random = Random(night ? 137 : 71);
    final paint = Paint();
    void box(
      double x,
      double y,
      double w,
      double h,
      int color, [
      double radius = 0,
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h),
          Radius.circular(radius),
        ),
        paint..color = Color(color),
      );
    }

    void disc(double x, double y, double radius, int color) {
      canvas.drawCircle(Offset(x, y), radius, paint..color = Color(color));
    }

    const dark = 0xff192e32, cream = 0xffffebbc, red = 0xffb84226;
    const sky = Rect.fromLTWH(0, 0, 360, 240);
    canvas.drawRect(
      sky,
      paint
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: night
              ? const [Color(0xff1c3247), Color(0xff68818a)]
              : const [Color(0xffda8a66), Color(0xffffde99), Color(0xffe4b787)],
        ).createShader(sky),
    );
    paint.shader = null;
    if (night) {
      for (int i = 0; i < 75; i++) {
        disc(
          random.nextDouble() * 360,
          random.nextDouble() * 95,
          .65,
          0xaaeeeecc,
        );
      }
      disc(275, 42, 19, cream);
      for (var x = 0.0; x < 360; x += 28) {
        final y = 81 + random.nextDouble() * 40;
        box(x, y, 28, 160, 0xff294749);
        for (var j = 0; j < 5; j++) {
          box(
            x + 6,
            y + 9 + j * 16,
            6,
            8,
            random.nextBool() ? 0xffdb915c : dark,
          );
        }
      }
      box(0, 191, 360, 49, dark);
      box(42, 67, 202, 126, 0xff85412d);
      box(49, 76, 188, 113, cream);
      for (var i = 0; i < 4; i++) {
        final x = 57.0 + i * 45;
        box(x, 95, 40, 86, 0xffe89247);
        box(x + 19, 95, 2, 24, dark);
        disc(x + 20, 119, 6, cream);
        box(x, 159, 40, 5, dark);
      }
      for (int i = 0; i < 14; i++) {
        final x = 31.0 + 16 * i;
        final color = i.isEven ? red : cream;
        box(x, 66, 16, 31, color);
        disc(x + 8, 96, 8, color);
      }
      box(23, 184, 241, 10, 0xff764331);
      for (int i = 0; i < 150; i++) {
        box(
          32 + random.nextDouble() * 215,
          197 + random.nextDouble() * 45,
          random.nextDouble() * 20,
          1,
          0x88fcac4b,
        );
      }
      box(291, 98, 5, 110, dark);
      disc(294, 95, 24, 0x33ffd07f);
      disc(294, 95, 9, cream);
    } else {
      disc(99, 70, 37, cream);
      for (int i = 0; i < 3; i++) {
        final ridge = Path()..moveTo(0, 240);
        for (double x = 0; x <= 360; x++) {
          ridge.lineTo(
            x,
            95 + i * 25 + 18 * sin(x / 46 + i * 2) + random.nextDouble() * 2,
          );
        }
        ridge.lineTo(360, 240);
        canvas.drawPath(
          ridge,
          paint..color = Color([0xffbf7657, 0xff88634b, 0xff435846][i]),
        );
      }
      box(0, 172, 360, 68, 0xffd29451);
      box(0, 185, 360, 37, 0xff514942);
      for (double x = 0; x < 360; x += 64) {
        box(x, 209, 37, 2, cream);
      }
      box(117, 108, 168, 84, cream, 13);
      box(117, 151, 168, 36, red, 6);
      for (var i = 0; i < 6; i++) {
        box(122 + i * 27, 119, 23, 28, dark, 4);
        box(124 + i * 27, 121, 19, 9, 0xff54665c, 2);
      }
      box(122, 161, 158, 4, cream);
      box(275, 171, 10, 8, cream, 3);
      for (final x in [149.0, 253.0]) {
        disc(x, 188, 15, dark);
        disc(x, 188, 7, 0xffd6b290);
      }
      box(33, 53, 6, 133, dark);
      box(18, 64, 37, 5, dark);
      canvas.drawPath(
        Path()
          ..moveTo(0, 57)
          ..lineTo(36, 64)
          ..quadraticBezierTo(180, 106, 362, 36),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = const Color(dark),
      );
    }
    for (int i = 0; i < 4800; i++) {
      disc(
        random.nextDouble() * 360,
        random.nextDouble() * 240,
        .48,
        random.nextBool() ? 0x36fff8e0 : 0x350b171c,
      );
    }
    canvas.restore();
  }
}
