import 'language.dart';

import 'package:material_ui/material_ui.dart';

import 'film.dart';
import 'postcard.dart';

const ink = Color(0xff292621),
    paper = Color(0xfffbefdc),
    rust = Color(0xffac3818);
const imprint = TextStyle(
  fontFamily: 'monospace',
  fontSize: 12,
  fontWeight: FontWeight.bold,
  letterSpacing: 1.4,
);

class FrameMeter extends StatelessWidget {
  const FrameMeter(this.count, {super.key});
  final int count;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: ink,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            '$count/12',
            style: imprint.copyWith(fontSize: 17, color: paper),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Row(
          children: List.generate(
            12,
            (i) => Expanded(
              child: Container(
                height: 15,
                margin: const EdgeInsets.symmetric(horizontal: 1.6),
                decoration: BoxDecoration(
                  color: i < count
                      ? rust
                      : i == count
                      ? const Color(0xfffff9ec)
                      : const Color(0xffdfcdb1),
                  borderRadius: BorderRadius.circular(1.5),
                  border: i == count
                      ? Border.all(color: rust, width: 1.5)
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class ReleaseButton extends StatelessWidget {
  const ReleaseButton({super.key, required this.wind, required this.action});
  final bool wind;
  final VoidCallback? action;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: wind ? tr('ขึ้นฟิล์ม', 'Wind film') : tr('ถ่ายรูป', 'Take photo'),
    child: Container(
      height: 78,
      width: 78,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ink, width: 2),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Color(0xffa5947a),
            Color(0xfff9edce),
            Color(0xff857764),
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4926190b),
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: action == null
            ? const Color(0xff877d69)
            : wind
            ? ink
            : rust,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          enableFeedback: false,
          onTap: action,
          child: Center(
            child: action == null
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(
                      color: paper,
                      strokeWidth: 2,
                    ),
                  )
                : wind
                ? const Icon(Icons.double_arrow, color: paper, size: 32)
                : Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0x70ffdfa6)),
                    ),
                  ),
          ),
        ),
      ),
    ),
  );
}

class FinderMarks extends CustomPainter {
  const FinderMarks({this.grid = false});
  final bool grid;
  @override
  void paint(Canvas c, Size s) {
    final pen = Paint()
      ..color = const Color(0xbdffffff)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    if (grid) {
      final line = Paint()
        ..color = const Color(0x88ffffff)
        ..strokeWidth = 1;
      for (final value in [1 / 3, 2 / 3]) {
        c.drawLine(
          Offset(s.width * value, 0),
          Offset(s.width * value, s.height),
          line,
        );
        c.drawLine(
          Offset(0, s.height * value),
          Offset(s.width, s.height * value),
          line,
        );
      }
    }
    for (final x in [-1, 1]) {
      for (final y in [-1, 1]) {
        final p =
            s.center(Offset.zero) +
            Offset(x * (s.width / 2 - 16), y * (s.height / 2 - 16));
        c.drawLine(p, p - Offset(x * 18, 0), pen);
        c.drawLine(p, p - Offset(0, y * 18), pen);
      }
    }
    c.drawCircle(s.center(Offset.zero), 19, pen..strokeWidth = .9);
    c.drawLine(
      s.center(Offset.zero) - const Offset(7, 0),
      s.center(Offset.zero) + const Offset(7, 0),
      pen,
    );
  }

  @override
  bool shouldRepaint(FinderMarks oldDelegate) => grid != oldDelegate.grid;
}

Future<Film?> pickFilm(BuildContext context, Film current) =>
    showModalBottomSheet<Film>(
      context: context,
      backgroundColor: paper,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr('เลือกโทนฟิล์ม', 'Choose film tone'),
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Text(
                tr(
                  'ใช้ตั้งแต่รูปถัดไป เปลี่ยนได้ก่อนถ่ายเท่านั้น',
                  'Applies from your next shot. Choose before shooting.',
                ),
              ),
              const SizedBox(height: 12),
              for (final film in Film.values)
                InkWell(
                  onTap: () => Navigator.pop(context, film),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Row(
                      children: [
                        ColorFiltered(
                          colorFilter: ColorFilter.matrix(
                            FilmLook(film).matrix,
                          ),
                          child: const CustomPaint(
                            size: Size(86, 58),
                            painter: Postcard(camera: false),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                film.name,
                                style: TextStyle(
                                  fontFamily: 'serif',
                                  color: Color(film.ink),
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(film.description),
                            ],
                          ),
                        ),
                        Icon(
                          film == current
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: film == current ? rust : ink,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

class SpotMark extends CustomPainter {
  const SpotMark(this.point);
  final Offset point;
  @override
  void paint(Canvas c, Size s) {
    final center = Offset(point.dx * s.width, point.dy * s.height);
    c.drawRect(
      Rect.fromCenter(center: center, width: 46, height: 46),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = const Color(0xffffc957),
    );
  }

  @override
  bool shouldRepaint(SpotMark oldDelegate) => point != oldDelegate.point;
}

class LensRing extends StatelessWidget {
  const LensRing({
    super.key,
    required this.enabled,
    required this.manual,
    required this.value,
    required this.reset,
    required this.change,
  });
  final bool enabled, manual;
  final double? value;
  final VoidCallback reset;
  final ValueChanged<double> change;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: Material(
      color: const Color(0xbb191813),
      borderRadius: BorderRadius.circular(9),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(
            onPressed: !enabled
                ? null
                : value != null
                ? reset
                : manual
                ? () => change(.5)
                : reset,
            style: TextButton.styleFrom(foregroundColor: paper),
            child: Text(
              value != null
                  ? tr('กลับ AF', 'Use AF')
                  : manual
                  ? 'AF  /  MF'
                  : tr('AF · แตะเพื่อโฟกัส', 'AF · Tap to focus'),
            ),
          ),
          if (value != null)
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tr('ใกล้', 'Near'),
                          style: const TextStyle(color: paper),
                        ),
                        Text(
                          tr('ไกล  ', 'Far  '),
                          style: const TextStyle(color: paper),
                        ),
                      ],
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        activeTrackColor: Colors.transparent,
                        inactiveTrackColor: Colors.transparent,
                        thumbColor: const Color(0xffffc46b),
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 5,
                        ),
                      ),
                      child: CustomPaint(
                        painter: _Knurl(value!),
                        child: Slider(
                          value: value!,
                          onChanged: enabled ? change : null,
                          semanticFormatterCallback: (v) => tr(
                            'ระยะโฟกัส ${(v * 100).round()}%',
                            'Focus distance ${(v * 100).round()}%',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _Knurl extends CustomPainter {
  const _Knurl(this.value);
  final double value;
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..strokeWidth = 2;
    for (var i = 0; i < s.width / 6; i++) {
      final x = i * 6.0 + (value * 120) % 6;
      final dy = i % 5 == 0 ? 12.0 : 7.0;
      if (x < s.width - 3) {
        c.drawLine(
          Offset(x, s.height / 2 - dy),
          Offset(x, s.height / 2 + dy),
          p..color = i % 5 == 0 ? paper : const Color(0xffac9d88),
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Knurl oldDelegate) => value != oldDelegate.value;
}
