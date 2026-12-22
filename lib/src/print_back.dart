import 'dart:convert';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'language.dart';
import 'photo_desk.dart';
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

  Widget noteField() => TextField(
    controller: text,
    minLines: 3,
    maxLines: 8,
    textAlign: design.align,
    style: design.style,
    decoration: InputDecoration(
      filled: true,
      fillColor: _page,

      hintText: tr('เขียนสิ่งที่อยากจำ…', 'Write something to remember…'),
    ),
  );

  Widget pad() => AspectRatio(
    aspectRatio: 320 / 220,
    child: LayoutBuilder(
      builder: (context, box) => DecoratedBox(
        decoration: BoxDecoration(
          color: _page,
          border: Border.all(color: const Color(0xffb9a47f)),
        ),
        child: RawGestureDetector(
          gestures: {
            EagerGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                  () => EagerGestureRecognizer(),
                  (_) {},
                ),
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
          child: PhotoDesk(
            maxWidth: 580,
            key: ValueKey(draw),
            before: [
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
            ],
            preview: draw ? Center(child: pad()) : Center(child: noteField()),
            after: [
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
  );
}

/// Keep each sheet mounted through the turn, including its previous side.
class PrintSlide extends StatefulWidget {
  const PrintSlide({super.key, required this.index, required this.child});
  final int index;
  final Widget child;
  @override
  State<PrintSlide> createState() => _PrintSlideState();
}

class _PrintSlideState extends State<PrintSlide>
    with SingleTickerProviderStateMixin {
  late final motion =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 340),
        value: 1,
      )..addStatusListener((s) {
        if (s == AnimationStatus.completed && mounted) {
          setState(() => previous = null);
        }
      });
  PrintSlide? previous;

  @override
  void didUpdateWidget(PrintSlide oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      previous = null;
      motion.value = 1;
      return;
    }
    previous = oldWidget;
    motion.forward(from: 0);
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedBuilder(
      animation: motion,
      builder: (context, _) {
        final old = previous;
        final direction = old == null || old.index < widget.index ? 1.0 : -1.0;
        final t = Curves.easeOutCubic.transform(motion.value);
        return Stack(
          fit: StackFit.passthrough,
          alignment: Alignment.center,
          children: [
            if (old != null)
              FractionalTranslation(
                key: ValueKey(old.index),
                translation: Offset(-direction * t * 1.03, 0),
                child: ExcludeSemantics(child: IgnorePointer(child: old.child)),
              ),
            FractionalTranslation(
              key: ValueKey(widget.index),
              translation: Offset(direction * (1 - t) * 1.03, 0),
              child: ExcludeSemantics(
                excluding: false,
                child: IgnorePointer(ignoring: false, child: widget.child),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class FullPrint extends StatefulWidget {
  const FullPrint({
    super.key,
    required this.front,
    required this.back,
    required this.showBack,
    required this.index,
    required this.count,
    required this.frame,
    this.step,
  });
  final Widget front, back;
  final bool showBack;
  final int index, count, frame;
  final ValueChanged<int>? step;
  @override
  State<FullPrint> createState() => _FullPrintState();
}

class _FullPrintState extends State<FullPrint> {
  static const cream = Color(0xffffeed3);
  static const amber = Color(0xffffbd73);
  late bool back = widget.showBack;
  bool controls = true;

  @override
  void didUpdateWidget(FullPrint oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) back = widget.showBack;
  }

  void flip() => setState(() => back = !back);

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).height < 460;
    final reduced = MediaQuery.disableAnimationsOf(context);
    final duration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 200);
    final counter = '${widget.index + 1} / ${widget.count}';
    final frame = widget.frame.toString().padLeft(2, '0');
    Widget button(String label, IconData icon, VoidCallback? action) =>
        IconButton(
          tooltip: label,
          onPressed: action,
          color: cream,
          disabledColor: const Color(0xff736d61),
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          icon: Icon(icon),
        );
    return Scaffold(
      backgroundColor: const Color(0xff101815),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            radius: 1,
            colors: [Color(0xff324238), Color(0xff0b110f)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: AnimatedPadding(
                  duration: duration,
                  padding: !controls
                      ? EdgeInsets.zero
                      : compact
                      ? const EdgeInsets.symmetric(horizontal: 60)
                      : const EdgeInsets.fromLTRB(10, 66, 10, 90),
                  child: PrintSlide(
                    index: widget.index,
                    child: _FullSheet(
                      front: widget.front,
                      reverse: widget.back,
                      back: back,
                      controls: controls,
                      flip: flip,
                      step: widget.step,
                      toggle: () => setState(() => controls = !controls),
                    ),
                  ),
                ),
              ),
              if (controls)
                Positioned(
                  left: 6,
                  top: 6,
                  right: compact ? null : 14,
                  child: compact
                      ? button(
                          tr('ออกจากเต็มจอ', 'Exit full screen'),
                          Icons.close,
                          () => Navigator.pop(context),
                        )
                      : Row(
                          children: [
                            button(
                              tr('ออกจากเต็มจอ', 'Exit full screen'),
                              Icons.close,
                              () => Navigator.pop(context),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                tr('เฟรม $frame', 'FRAME $frame'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: amber,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.4,
                                ),
                              ),
                            ),
                            Semantics(
                              liveRegion: true,
                              child: Text(
                                counter,
                                style: const TextStyle(
                                  color: cream,
                                  fontFamily: 'monospace',
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              if (controls && compact)
                Positioned(
                  right: 6,
                  bottom: 6,
                  child: button(
                    back
                        ? tr('ดูด้านหน้า', 'Show front')
                        : tr('พลิกด้านหลัง', 'Flip over'),
                    Icons.flip,
                    flip,
                  ),
                ),
              if (controls && compact)
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: button(
                      tr('ใบก่อนหน้า', 'Previous print'),
                      Icons.chevron_left,
                      widget.index == 0 ? null : () => widget.step?.call(-1),
                    ),
                  ),
                ),
              if (controls && compact)
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: button(
                      tr('ใบถัดไป', 'Next print'),
                      Icons.chevron_right,
                      widget.index + 1 == widget.count
                          ? null
                          : () => widget.step?.call(1),
                    ),
                  ),
                ),
              if (controls && !compact)
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      button(
                        tr('ใบก่อนหน้า', 'Previous print'),
                        Icons.chevron_left,
                        widget.index == 0 ? null : () => widget.step?.call(-1),
                      ),
                      Flexible(
                        child: Material(
                          color: cream,
                          borderRadius: BorderRadius.circular(30),
                          child: InkWell(
                            onTap: flip,
                            borderRadius: BorderRadius.circular(30),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 13,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.flip,
                                    color: Color(0xff22463b),
                                    size: 21,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      back
                                          ? tr('ดูด้านหน้า', 'Show front')
                                          : tr('พลิกด้านหลัง', 'Flip over'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xff22463b),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      button(
                        tr('ใบถัดไป', 'Next print'),
                        Icons.chevron_right,
                        widget.index + 1 == widget.count
                            ? null
                            : () => widget.step?.call(1),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FullSheet extends StatefulWidget {
  const _FullSheet({
    required this.front,
    required this.reverse,
    required this.back,
    required this.controls,
    required this.flip,
    required this.step,
    required this.toggle,
  });
  final Widget front, reverse;
  final bool back, controls;
  final VoidCallback flip, toggle;
  final ValueChanged<int>? step;
  @override
  State<_FullSheet> createState() => _FullSheetState();
}

class _FullSheetState extends State<_FullSheet> {
  final zoom = TransformationController();
  Offset? start;
  int pointers = 0;
  bool get swipeable => widget.back || zoom.value.getMaxScaleOnAxis() <= 1.01;
  @override
  void dispose() {
    zoom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (e) {
      pointers++;
      start = pointers == 1 && swipeable ? e.position : null;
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
      if (d.dx.abs() > 55 && d.dx.abs() > d.dy.abs() * 1.5 && swipeable) {
        widget.step?.call(d.dx < 0 ? 1 : -1);
      }
    },
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.toggle,
      onDoubleTap: widget.flip,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: widget.back ? 1.0 : 0.0),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        builder: (context, t, _) => Transform(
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
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: AspectRatio(
                      aspectRatio: .82,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: _page,
                          boxShadow: [
                            BoxShadow(color: Colors.black54, blurRadius: 24),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: widget.reverse,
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
