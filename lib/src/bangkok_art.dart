import 'package:material_ui/material_ui.dart';

import 'language.dart';

/// A screen-printed Chao Phraya sunset. Drawn locally, never from a user's roll.
class BangkokArt extends StatelessWidget {
  const BangkokArt({super.key, this.height = 108, this.envelope = false});

  final double height;
  final bool envelope;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: envelope
        ? tr('ซองล้างรูป Bangkok 1998', 'Bangkok 1998 envelope')
        : tr('ปกอัลบั้ม Bangkok 1998', 'Bangkok 1998 album cover'),
    child: ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _Riverside(envelope),
            child: FractionallySizedBox(
              widthFactor: .40,
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'BANGKOK',
                        style: TextStyle(
                          color: Color(0xffffe7ab),
                          decoration: TextDecoration.none,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4,
                          height: 1,
                          fontSize: 18,
                        ),
                      ),
                      const Text(
                        '1998',
                        style: TextStyle(
                          fontFamily: 'serif',
                          decoration: TextDecoration.none,
                          color: Color(0xffffbc70),
                          height: 1.05,
                          fontSize: 48,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      Text(
                        tr('ริมเจ้าพระยา', 'CHAO PHRAYA'),
                        style: const TextStyle(
                          color: Color(0xffffe7ab),
                          decoration: TextDecoration.none,
                          letterSpacing: 2,
                          height: 1.45,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Riverside extends CustomPainter {
  const _Riverside(this.envelope);
  final bool envelope;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 360, size.height / 120);
    const teal = Color(0xff163e40);
    const distant = Color(0xff935447);
    const cream = Color(0xffffe7ab);
    const ochre = Color(0xfff09b5b);
    final paint = Paint();
    void block(double x, double y, double w, double h, Color color) {
      canvas.drawRect(Rect.fromLTWH(x, y, w, h), paint..color = color);
    }

    const sky = Rect.fromLTWH(0, 0, 360, 84);
    paint.shader = const LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xffc2523e), ochre, Color(0xffffd99a)],
    ).createShader(sky);
    canvas.drawRect(sky, paint);
    paint.shader = null;
    canvas.drawCircle(const Offset(263, 51), 30, paint..color = cream);
    for (final (x, y, w) in [
      (198.0, 29.0, 52.0),
      (210.0, 33.0, 19.0),
      (281.0, 50.0, 64.0),
      (268.0, 54.0, 22.0),
    ]) {
      block(x, y, w, 1.5, const Color(0xfff6bf81));
    }
    // Distant shophouses and the stepped prangs of Wat Arun.
    for (var i = 0; i < 32; i++) {
      final top = 65.0 + (i * 17 % 13);
      block(138 + i * 7.0, top, 8, 84 - top, distant);
    }
    void prang(double x, double h, Color color) {
      canvas.save();
      canvas.translate(x, 84);
      canvas.scale(h / 72);
      canvas.drawPath(
        Path()
          ..moveTo(-17, 0)
          ..lineTo(-16, -6)
          ..lineTo(-12, -6)
          ..lineTo(-12, -14)
          ..lineTo(-9, -14)
          ..lineTo(-8, -22)
          ..lineTo(-6, -24)
          ..quadraticBezierTo(-6, -42, -1, -58)
          ..lineTo(0, -72)
          ..lineTo(1, -58)
          ..quadraticBezierTo(6, -42, 6, -24)
          ..lineTo(8, -22)
          ..lineTo(9, -14)
          ..lineTo(12, -14)
          ..lineTo(12, -6)
          ..lineTo(16, -6)
          ..lineTo(17, 0)
          ..close(),
        paint..color = color,
      );
      for (final y in [26.0, 33.0, 39.0]) {
        block(-6, -y, 12, 1.2, color);
      }
      block(-7, -17, 3, 2, ochre);
      block(-3, -31, 2, 5, ochre);
      canvas.restore();
    }

    prang(300, 43, distant);
    prang(337, 49, distant);
    prang(318, 78, teal);
    prang(286, 32, teal);
    prang(350, 37, teal);
    block(0, 80, 360, 40, teal);
    block(142, 84, 218, 32, const Color(0xff427572));
    for (var i = 0; i < 25; i++) {
      block(
        244.0 + (i * 13 % 35),
        85.0 + (i * 7 % 29),
        4.0 + i % 18,
        1.4,
        i.isEven ? ochre : cream,
      );
      block(
        150.0 + (i * 43 % 203),
        86.0 + (i * 3 % 28),
        5.0 + i % 12,
        1.4,
        teal,
      );
    }
    // Long-tail ferry, canvas roof and its wake.
    canvas.drawPath(
      Path()
        ..moveTo(162, 93)
        ..lineTo(225, 95)
        ..lineTo(239, 89)
        ..lineTo(226, 101)
        ..lineTo(174, 101)
        ..close(),
      paint..color = teal,
    );
    block(180, 88, 42, 2, teal);
    block(184, 90, 2, 6, teal);
    block(216, 90, 2, 6, teal);
    block(155, 103, 59, 1.2, cream);
    block(196, 106, 22, 1.2, ochre);
    canvas.drawPath(
      Path()
        ..lineTo(162, 0)
        ..lineTo(138, 120)
        ..lineTo(0, 120)
        ..close(),
      paint..color = teal,
    );
    block(5, 0, 1, 120, const Color(0x50ffe7ab));
    if (envelope) {
      block(0, 114, 360, 6, cream);
      for (var i = 0; i < 30; i++) {
        final x = i * 12.0;
        canvas.drawPath(
          Path()
            ..moveTo(x, 120)
            ..relativeLineTo(6, -6)
            ..relativeLineTo(6, 0)
            ..relativeLineTo(-6, 6)
            ..close(),
          paint..color = i.isEven ? teal : const Color(0xffc2523e),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Riverside oldDelegate) =>
      envelope != oldDelegate.envelope;
}
