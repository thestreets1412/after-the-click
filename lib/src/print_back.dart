import 'dart:convert';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'language.dart';
import 'lab.dart';

const _fonts = ['Mali', 'Itim', 'Sriracha', 'Charm', 'Pridi'];
const _inks = [
  0xff292621,
  0xff244b86,
  0xff943520,
  0xff236052,
  0xff874c78,
  0xffb06a08,
];
const _page = Color(0xfffff9e9);

class BackDesign {
  String font = 'Mali';
  double size = 19;
  bool bold = false, italic = false;
  TextAlign align = TextAlign.left;
  // Each stroke is [ARGB (0 erases), width, x, y, ...] in 320 x 220 units.
  final strokes = <List<num>>[];
  BackDesign();
  BackDesign.decode(String value) {
    if (value.isEmpty) return;
    final map = jsonDecode(value) as Map<String, dynamic>;
    font = map['font'];
    size = (map['size'] as num).toDouble();
    bold = map['bold'];
    italic = map['italic'];
    align = TextAlign.values.byName(map['align']);
    strokes.addAll((map['ink'] as List).map((s) => List<num>.from(s)));
  }
  String encode() => jsonEncode({
    'font': font,
    'size': size,
    'bold': bold,
    'italic': italic,
    'align': align.name,
    'ink': strokes,
  });

  TextStyle get style => TextStyle(
    fontFamily: font,
    fontSize: size,
    height: 1.55,
    color: const Color(0xff292621),
    fontWeight: bold ? FontWeight.bold : FontWeight.normal,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal,
  );
}

class _Handwriting extends CustomPainter {
  const _Handwriting(this.lines);
  final List<List<num>> lines;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 320, size.height / 220);
    canvas.saveLayer(const Rect.fromLTWH(0, 0, 320, 220), Paint());
    for (final line in lines) {
      final pen = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = line[1].toDouble()
        ..color = Color(line[0].toInt())
        ..blendMode = line.first == 0 ? BlendMode.clear : BlendMode.srcOver;
      final start = Offset(line[2].toDouble(), line[3].toDouble());
      if (line.length == 4) {
        canvas.drawCircle(start, pen.strokeWidth / 2, pen);
      } else {
        final path = Path()..moveTo(start.dx, start.dy);
        for (int i = 4; i < line.length; i += 2) {
          path.lineTo(line[i].toDouble(), line[i + 1].toDouble());
        }
        canvas.drawPath(path, pen..style = PaintingStyle.stroke);
      }
    }
    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Handwriting oldDelegate) => true;
}

void paintPrintInk(Canvas canvas, Size size, BackDesign design) {
  _Handwriting(design.strokes).paint(canvas, size);
  const _Ruling().paint(canvas, size);
}

class PrintBack extends StatelessWidget {
  const PrintBack({super.key, required this.note, required this.design});
  final String note;
  final BackDesign design;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: _page,
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (note.isNotEmpty || design.strokes.isEmpty)
            Text(
              note.isEmpty ? tr('ด้านหลังยังว่าง', 'The back is blank') : note,
              textAlign: design.align,
              style: design.style,
            ),
          if (design.strokes.isNotEmpty)
            Semantics(
              label: tr('ลายมือด้านหลังภาพ', 'Handwriting on the back'),
              child: AspectRatio(
                aspectRatio: 320 / 220,
                child: CustomPaint(
                  painter: _Handwriting(design.strokes),
                  foregroundPainter: const _Ruling(),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class BackEditor extends StatefulWidget {
  const BackEditor({
    super.key,
    required this.lab,
    required this.print,
    required this.initial,
  });
  final LocalLab lab;
  final PrintInfo print;
  final BackDesign initial;
  @override
  State<BackEditor> createState() => _BackEditorState();
}

class _BackEditorState extends State<BackEditor> {
  late final design = BackDesign.decode(widget.initial.encode());
  late final text = TextEditingController(text: widget.print.note);
  final redo = <List<num>>[];
  bool draw = false,
      saving = false,
      failed = false,
      erase = false,
      stylusOnly = false;
  double width = 3;
  int color = _inks.first;
  int? pointer;

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving) return;
    setState(() => saving = true);
    try {
      await widget.lab.saveBack(widget.print.id, text.text, design.encode());
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          failed = true;
        });
      }
    }
  }

  Future<void> cancel() async {
    if (saving) return;
    if (text.text != widget.print.note ||
        design.encode() != widget.initial.encode()) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(tr('ออกโดยไม่บันทึกไหม?', 'Leave without saving?')),
          content: Text(
            tr(
              'ข้อความและลายมือที่เพิ่งแก้จะหายไป',
              'You will lose your latest notes and handwriting.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(tr('เขียนต่อ', 'Keep writing')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(tr('ไม่บันทึก', 'Discard changes')),
            ),
          ],
        ),
      );
      if (discard != true) return;
    }
    if (mounted) Navigator.pop(context, false);
  }

  Widget tool(String name, IconData? icon, bool active, VoidCallback? action) =>
      IconButton(
        tooltip: name,
        isSelected: active,
        onPressed: action,
        icon: icon == null
            ? const CustomPaint(size: Size.square(24), painter: _Eraser())
            : Icon(icon),
        style: IconButton.styleFrom(
          backgroundColor: active ? const Color(0xffead2b6) : null,
          foregroundColor: const Color(0xff493422),
        ),
      );

  Widget typography() => Column(
    children: [
      Wrap(
        alignment: WrapAlignment.center,
        children: [
          for (final f in _fonts)
            TextButton(
              onPressed: () => setState(() => design.font = f),
              style: TextButton.styleFrom(
                backgroundColor: f == design.font
                    ? const Color(0xffead2b6)
                    : null,
                minimumSize: const Size(48, 48),
              ),
              child: Text(
                tr('กข $f', 'Aa $f'),
                style: TextStyle(
                  fontFamily: f,
                  fontSize: 17,
                  color: const Color(0xff382e21),
                ),
              ),
            ),
        ],
      ),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          tool(
            tr('ลดขนาด', 'Smaller'),
            Icons.remove,
            false,
            design.size <= 13 ? null : () => setState(() => design.size -= 2),
          ),
          Text('${design.size.round()}'),
          tool(
            tr('เพิ่มขนาด', 'Larger'),
            Icons.add,
            false,
            design.size >= 37 ? null : () => setState(() => design.size += 2),
          ),
          tool(
            tr('ตัวหนา', 'Bold'),
            Icons.format_bold,
            design.bold,
            () => setState(() => design.bold = !design.bold),
          ),
          tool(
            tr('ตัวเอียง', 'Italic'),
            Icons.format_italic,
            design.italic,
            () => setState(() => design.italic = !design.italic),
          ),
          for (final a in [TextAlign.left, TextAlign.center, TextAlign.right])
            tool(
              a == TextAlign.left
                  ? tr('ชิดซ้าย', 'Align left')
                  : a == TextAlign.center
                  ? tr('กึ่งกลาง', 'Center')
                  : tr('ชิดขวา', 'Align right'),
              a == TextAlign.left
                  ? Icons.format_align_left
                  : a == TextAlign.center
                  ? Icons.format_align_center
                  : Icons.format_align_right,
              design.align == a,
              () => setState(() => design.align = a),
            ),
        ],
      ),
      TextField(
        controller: text,
        minLines: 3,
        maxLines: 8,
        textAlign: design.align,
        style: design.style,
        decoration: InputDecoration(
          filled: true,
          fillColor: _page,
          border: OutlineInputBorder(),
          hintText: tr('เขียนสิ่งที่อยากจำ…', 'Write something to remember…'),
        ),
      ),
    ],
  );

  void point(PointerEvent e, double w) {
    final x = (e.localPosition.dx * 320 / w).round(),
        y = (e.localPosition.dy * 320 / w).round();
    final stroke = design.strokes.last;
    if (stroke.length >= 4 &&
        stroke.last == y &&
        stroke[stroke.length - 2] == x) {
      return;
    }
    stroke.addAll([x, y]);
  }

  void end(PointerEvent e) {
    if (pointer == e.pointer) pointer = null;
  }

  Widget drawing() => Column(
    children: [
      Wrap(
        alignment: WrapAlignment.center,
        children: [
          tool(
            tr('ปากกา', 'Pen'),
            Icons.edit,
            !erase,
            () => setState(() => erase = false),
          ),
          tool(
            tr('ยางลบ', 'Eraser'),
            null,
            erase,
            () => setState(() => erase = true),
          ),
          tool(
            tr('ย้อนกลับหนึ่งเส้น', 'Undo stroke'),
            Icons.undo,
            false,
            design.strokes.isEmpty
                ? null
                : () => setState(() => redo.add(design.strokes.removeLast())),
          ),
          tool(
            tr('ทำซ้ำ', 'Redo'),
            Icons.redo,
            false,
            redo.isEmpty
                ? null
                : () => setState(() => design.strokes.add(redo.removeLast())),
          ),
        ],
      ),
      Wrap(
        alignment: WrapAlignment.center,
        children: [
          for (final (i, ink) in _inks.indexed)
            IconButton(
              tooltip: [
                tr('ดำ', 'Black'),
                tr('น้ำเงิน', 'Blue'),
                tr('แดงอิฐ', 'Brick red'),
                tr('เขียว', 'Green'),
                tr('ม่วง', 'Purple'),
                tr('น้ำตาล', 'Brown'),
              ][i],
              onPressed: () => setState(() {
                erase = false;
                color = ink;
              }),
              icon: CircleAvatar(
                radius: 14,
                backgroundColor: Color(ink),
                child: !erase && color == ink
                    ? const Icon(Icons.check, color: Colors.white, size: 18)
                    : null,
              ),
            ),
        ],
      ),
      Row(
        children: [
          Text(
            erase
                ? tr('ขนาดยางลบ', 'Eraser size')
                : tr('ขนาดปากกา', 'Pen size'),
          ),
          Expanded(
            child: Slider(
              min: 1,
              max: 12,
              divisions: 11,
              value: width,
              onChanged: (v) => setState(() => width = v),
            ),
          ),
          Text('${(width * (erase ? 3 : 1)).round()}'),
        ],
      ),
      LayoutBuilder(
        builder: (context, box) => AspectRatio(
          aspectRatio: 320 / 220,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: _page,
              border: Border.all(color: const Color(0xffb9a47f)),
            ),
            child: RawGestureDetector(
              gestures: {
                EagerGestureRecognizer:
                    GestureRecognizerFactoryWithHandlers<
                      EagerGestureRecognizer
                    >(() => EagerGestureRecognizer(), (_) {}),
              },
              child: Listener(
                key: const ValueKey('writing-pad'),
                behavior: HitTestBehavior.opaque,
                onPointerDown: (e) {
                  final inverted = e.kind == PointerDeviceKind.invertedStylus;
                  if (pointer != null ||
                      (stylusOnly &&
                          !inverted &&
                          e.kind != PointerDeviceKind.stylus)) {
                    return;
                  }
                  pointer = e.pointer;
                  final clear = erase || inverted;
                  setState(() {
                    redo.clear();
                    design.strokes.add([
                      clear ? 0 : color,
                      clear ? width * 3 : width,
                    ]);
                    point(e, box.maxWidth);
                  });
                },
                onPointerMove: (e) {
                  if (e.pointer == pointer) {
                    setState(() => point(e, box.maxWidth));
                  }
                },
                onPointerUp: end,
                onPointerCancel: end,
                child: CustomPaint(
                  painter: _Handwriting(design.strokes),
                  foregroundPainter: const _Ruling(),
                ),
              ),
            ),
          ),
        ),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(tr('เขียนด้วยปากกาสไตลัสเท่านั้น', 'Stylus only')),
        subtitle: Text(
          tr(
            'เปิดเพื่อกันรอยจากนิ้วหรือฝ่ามือ',
            'Ignore marks from fingers and palms',
          ),
        ),
        value: stylusOnly,
        onChanged: (v) => setState(() => stylusOnly = v),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (popped, _) {
      if (!popped) cancel();
    },
    child: Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: tr('ยกเลิก', 'Cancel'),
          onPressed: cancel,
          icon: const Icon(Icons.close),
        ),
        title: Text(tr('หลังรูป', 'Back of print')),
        actions: [
          TextButton(
            onPressed: saving ? null : save,
            child: Text(tr('บันทึก', 'Save')),
          ),
        ],
      ),
      body: SafeArea(
        child: AbsorbPointer(
          absorbing: saving,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 580),
              child: ListView(
                key: ValueKey(draw),
                padding: const EdgeInsets.all(16),
                children: [
                  if (failed)
                    Text(
                      tr(
                        'บันทึกไม่ได้ ตรวจพื้นที่ว่างแล้วลองอีกครั้ง',
                        'Could not save. Check device storage and try again.',
                      ),
                    ),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(
                        value: false,
                        label: Text(tr('พิมพ์', 'Type')),
                        icon: Icon(Icons.text_fields),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text(tr('ลายมือ', 'Draw')),
                        icon: Icon(Icons.draw_outlined),
                      ),
                    ],
                    selected: {draw},
                    onSelectionChanged: (v) {
                      FocusScope.of(context).unfocus();
                      setState(() {
                        pointer = null;
                        draw = v.single;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  if (draw) drawing() else typography(),
                  const SizedBox(height: 12),
                  Text(
                    draw
                        ? tr(
                            'ลายมือจะแสดงใต้ข้อความ',
                            'Handwriting appears below the text',
                          )
                        : tr(
                            'ใช้รูปแบบเดียวกับข้อความทั้งใบ',
                            'Formatting applies to the entire note',
                          ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class FullPrint extends StatefulWidget {
  const FullPrint({
    super.key,
    required this.front,
    required this.back,
    required this.showBack,
    this.step,
  });
  final Widget front, back;
  final bool showBack;
  final ValueChanged<int>? step;
  @override
  State<FullPrint> createState() => _FullPrintState();
}

class _FullPrintState extends State<FullPrint> {
  late bool back = widget.showBack;
  final zoom = TransformationController();
  Offset? start;
  int pointers = 0;
  @override
  void dispose() {
    zoom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.black,
    body: SafeArea(
      child: Stack(
        children: [
          Positioned.fill(
            child: Listener(
              onPointerDown: (e) {
                pointers++;
                start =
                    pointers == 1 &&
                        (back || zoom.value.getMaxScaleOnAxis() <= 1.01)
                    ? e.position
                    : null;
              },
              onPointerCancel: (_) {
                pointers--;
                start = null;
              },
              onPointerUp: (e) {
                pointers--;
                if (start == null) return;
                final d = e.position - start!;
                start = null;
                if (d.dx.abs() > 55 &&
                    d.dx.abs() > d.dy.abs() * 1.5 &&
                    (back || zoom.value.getMaxScaleOnAxis() <= 1.01)) {
                  widget.step?.call(d.dx < 0 ? 1 : -1);
                }
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onDoubleTap: () => setState(() => back = !back),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(
                    begin: widget.showBack ? 1.0 : 0.0,
                    end: back ? 1.0 : 0.0,
                  ),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 460),
                  builder: (context, t, child) => Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, .0009)
                      ..rotateY((t < .5 ? t : t - 1) * pi),
                    child: t < .5
                        ? InteractiveViewer(
                            transformationController: zoom,
                            maxScale: 5,
                            child: Center(child: widget.front),
                          )
                        : Padding(
                            padding: const EdgeInsets.fromLTRB(14, 58, 14, 74),
                            child: widget.back,
                          ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 6,
            left: 8,
            child: IconButton.filled(
              tooltip: tr('ออกจากเต็มจอ', 'Exit full screen'),
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 12,
            child: Center(
              child: FilledButton.icon(
                onPressed: () => setState(() => back = !back),
                icon: const Icon(Icons.flip),
                label: Text(
                  back
                      ? tr('ดูด้านหน้า', 'Show front')
                      : tr('พลิกด้านหลัง', 'Flip over'),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Eraser extends CustomPainter {
  const _Eraser();
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = const Color(0xff493422)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(3, 14)
        ..lineTo(14, 3)
        ..lineTo(21, 10)
        ..lineTo(11, 20)
        ..lineTo(8, 20)
        ..close(),
      pen,
    );
    canvas.drawLine(const Offset(8, 9), const Offset(15, 16), pen);
    canvas.drawLine(const Offset(10, 20), const Offset(22, 20), pen);
  }

  @override
  bool shouldRepaint(_Eraser oldDelegate) => false;
}

class _Ruling extends CustomPainter {
  const _Ruling();
  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = const Color(0x25466375)
      ..strokeWidth = .8;
    for (int i = 1; i < 7; i++) {
      final y = size.height * i / 7;
      canvas.drawLine(Offset(1, y), Offset(size.width - 1, y), pen);
    }
    canvas.drawLine(
      Offset(size.width * .1, 1),
      Offset(size.width * .1, size.height - 1),
      pen..color = const Color(0x40b95c42),
    );
  }

  @override
  bool shouldRepaint(_Ruling oldDelegate) => false;
}
