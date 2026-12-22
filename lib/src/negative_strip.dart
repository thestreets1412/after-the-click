import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'domain.dart';
import 'language.dart';
import 'lab.dart';

Future<String?> editName(
  BuildContext context,
  String title,
  String initial, {
  bool clear = false,
}) async {
  var value = initial;
  return showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, update) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: TextFormField(
          initialValue: initial,
          autofocus: true,
          maxLength: 60,
          onChanged: (s) => update(() => value = s.trim()),
          decoration: InputDecoration(
            hintText: tr('เช่น ฤดูร้อนที่บ้านยาย', 'Summer at home'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('ยกเลิก', 'Cancel')),
          ),
          FilledButton(
            onPressed: value.isEmpty && !clear
                ? null
                : () => Navigator.pop(ctx, value),
            child: Text(tr('บันทึก', 'Save')),
          ),
        ],
      ),
    ),
  );
}

class NegativeStrip extends StatefulWidget {
  const NegativeStrip({
    super.key,
    required this.lab,
    required this.roll,
    required this.number,
  });
  final LocalLab lab;
  final Roll roll;
  final int number;
  @override
  State<NegativeStrip> createState() => _NegativeStripState();
}

class _NegativeStripState extends State<NegativeStrip> {
  final pages = PageController(viewportFraction: .82);
  int index = 0;
  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  void turn(int delta) {
    if (MediaQuery.disableAnimationsOf(context)) {
      pages.jumpToPage(index + delta);
      return;
    }
    pages.animateToPage(
      index + delta,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final roll = widget.roll;
    final size = MediaQuery.sizeOf(context);
    final wide =
        size.width >= 560 &&
        size.width > size.height &&
        MediaQuery.textScalerOf(context).scale(17) < 28;
    final short = size.height < 440 || wide;
    final controls = IconTheme(
      data: const IconThemeData(color: Color(0xfffbefdc)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            tooltip: tr('เฟรมก่อนหน้า', 'Previous frame'),
            onPressed: index > 0 ? () => turn(-1) : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Semantics(
                liveRegion: true,
                child: Text(
                  tr(
                    '  เฟรม ${index + 1} / ${roll.count}  ',
                    '  Frame ${index + 1} / ${roll.count}  ',
                  ),
                  style: const TextStyle(
                    color: Color(0xffffc570),
                    fontFamily: 'Pridi',
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: tr('เฟรมถัดไป', 'Next frame'),
            onPressed: index + 1 < roll.count ? () => turn(1) : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
    return Scaffold(
      backgroundColor: const Color(0xff231f1b),
      appBar: AppBar(
        backgroundColor: const Color(0xff231f1b),
        foregroundColor: const Color(0xfffbefdc),
        actions: wide ? [controls] : null,
        title: Text(
          roll.label.isEmpty
              ? tr(
                  'เนกาทีฟม้วนที่ ${widget.number}',
                  'Negative roll ${widget.number}',
                )
              : roll.label,
          style: const TextStyle(color: Color(0xfffbefdc)),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (!short)
              Padding(
                padding: EdgeInsets.only(top: 22),
                child: Text(
                  tr('ส่องเนกาทีฟ', 'View negatives'),
                  style: TextStyle(
                    color: Color(0xffecd9b4),
                    fontFamily: 'Mali',
                    fontSize: 24,
                  ),
                ),
              ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 760,
                    maxHeight: 520,
                  ),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 850),
                    curve: Curves.easeOutCubic,
                    builder: (ctx, t, child) => ClipRect(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        widthFactor: t,
                        child: Transform(
                          alignment: Alignment.centerLeft,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, .001)
                            ..rotateY(.85 * (1 - t))
                            ..rotateZ(-.055 * (1 - t)),
                          child: child,
                        ),
                      ),
                    ),
                    child: PageView.builder(
                      controller: pages,
                      itemCount: roll.count,
                      onPageChanged: (i) => setState(() => index = i),
                      itemBuilder: (ctx, i) => _NegativeFrame(
                        key: ValueKey(i),
                        lab: widget.lab,
                        id: roll.id,
                        ordinal: i + 1,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (!wide) controls,
            if (!short)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 28),
                child: Text(
                  roll.count == 1
                      ? tr('ม้วนนี้มีเฟรมเดียว', 'This roll has one frame')
                      : tr(
                          'เลื่อนซ้ายหรือขวาเพื่อส่องทีละเฟรม',
                          'Swipe left or right to browse frames',
                        ),
                  style: const TextStyle(color: Color(0xffddc8ab)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NegativeFrame extends StatefulWidget {
  const _NegativeFrame({
    super.key,
    required this.lab,
    required this.id,
    required this.ordinal,
  });
  final LocalLab lab;
  final String id;
  final int ordinal;
  @override
  State<_NegativeFrame> createState() => _NegativeFrameState();
}

class _NegativeFrameState extends State<_NegativeFrame> {
  late final Future<Uint8List> image = widget.lab.negativeFrame(
    widget.id,
    widget.ordinal,
  );
  @override
  Widget build(BuildContext context) => Center(
    child: AspectRatio(
      aspectRatio: MediaQuery.orientationOf(context) == Orientation.landscape
          ? 1.32
          : .78,
      child: CustomPaint(
        painter: _Stock(widget.ordinal),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 31),
          child: FutureBuilder<Uint8List>(
            future: image,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    tr('อ่านเนกาทีฟไม่ได้', 'Could not load negative'),
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return ColoredBox(
                color: const Color(0xffb46d3d),
                child: ColorFiltered(
                  colorFilter: const ColorFilter.matrix([
                    -.84,
                    0,
                    0,
                    0,
                    255,
                    0,
                    -.68,
                    0,
                    0,
                    206,
                    0,
                    0,
                    -.57,
                    0,
                    169,
                    0,
                    0,
                    0,
                    1,
                    0,
                  ]),
                  child: Image.memory(
                    snapshot.requireData,
                    fit: BoxFit.contain,
                    semanticLabel: tr(
                      'เนกาทีฟเฟรม ${widget.ordinal}',
                      'Negative frame ${widget.ordinal}',
                    ),
                    cacheWidth: 960,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _Stock extends CustomPainter {
  const _Stock(this.number);
  final int number;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(rect);
    final step = size.width / 10;
    for (final y in [5.0, size.height - 15]) {
      for (var i = 0; i < 10; i++) {
        path.addRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH((i + .23) * step, y, step * .54, 10),
            const Radius.circular(2),
          ),
        );
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xff683315), Color(0xffab6434), Color(0xff642c14)],
        ).createShader(rect),
    );
    final text = TextPainter(
      text: TextSpan(
        text: 'ATC  ${number.toString().padLeft(2, '0')}    •    135',
        style: const TextStyle(
          fontFamily: 'monospace',
          letterSpacing: 1.5,
          fontSize: 9,
          color: Color(0xffffc570),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, const Offset(10, 16));
    text.paint(canvas, Offset(10, size.height - 29));
  }

  @override
  bool shouldRepaint(_Stock oldDelegate) => number != oldDelegate.number;
}
