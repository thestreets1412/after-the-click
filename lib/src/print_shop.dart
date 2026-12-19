import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:material_ui/material_ui.dart';

import 'export_print.dart';
import 'language.dart';
import 'print_back.dart';

enum PaperStyle { border, postcard }

/// One flattened 6 × 4 inch PNG at 300 pixels per inch. Both the preview
/// and the file picker use these exact bytes. Private layers start off.
Future<Uint8List> renderPaper(
  Uint8List png, {
  required PaperStyle style,
  required String note,
  required BackDesign design,
  bool includeNote = false,
  bool includeInk = false,
}) async {
  final postcard = style == PaperStyle.postcard;
  final header = ByteData.sublistView(png);
  final portrait = header.getUint32(16) < header.getUint32(20);
  final codec = await ui.instantiateImageCodec(
    png,
    targetWidth: portrait ? null : 1800,
    targetHeight: portrait ? 1800 : null,
    allowUpscaling: false,
  );
  ui.Image? photo;
  TextPainter? text;
  try {
    photo = (await codec.getNextFrame()).image;
    final ink = postcard && includeInk && design.strokes.isNotEmpty;
    if (postcard && includeNote && note.isNotEmpty) {
      text = TextPainter(
        text: TextSpan(text: note, style: design.style),
        textAlign: design.align,
        textDirection: TextDirection.ltr,
        maxLines: 32,
      )..layout(minWidth: 320, maxWidth: 320);
      if (text.didExceedMaxLines) throw const NoteTooLong();
    }
    final writingHeight = (text?.height ?? 0) + (ink ? 230 : 0);
    // Keep the note legible. Never truncate what the user chose to include.
    if (writingHeight > 640) throw const NoteTooLong();
    final vertical = portrait && !postcard;
    final size = vertical ? const Size(1200, 1800) : const Size(1800, 1200);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawColor(
      postcard ? const Color(0xfffff7e4) : const Color(0xffffffff),
      BlendMode.src,
    );
    final frame = postcard
        ? const Rect.fromLTWH(60, 60, 858, 1080)
        : (Offset.zero & size).deflate(45);
    paintImage(
      canvas: canvas,
      rect: frame,
      image: photo,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
    if (postcard) {
      _postmark(canvas);
      final scale = math.min(2.25, 830 / math.max(1.0, writingHeight));
      canvas.translate(1380 - 160 * scale, 283);
      canvas.scale(scale);
      text?.paint(canvas, Offset.zero);
      if (ink) {
        canvas.translate(0, (text?.height ?? 0) + 10);
        paintPrintInk(canvas, const Size(320, 220), design);
      }
    }
    final picture = recorder.endRecording();
    try {
      final output = await picture.toImage(
        size.width.toInt(),
        size.height.toInt(),
      );
      try {
        final data = await output.toByteData(format: ui.ImageByteFormat.png);
        if (data == null) throw StateError('PNG encoding failed');
        return Uint8List.sublistView(data);
      } finally {
        output.dispose();
      }
    } finally {
      picture.dispose();
    }
  } finally {
    text?.dispose();
    photo?.dispose();
    codec.dispose();
  }
}

void _postmark(Canvas canvas) {
  final pen = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..color = const Color(0xffcbbba0);
  canvas.drawLine(const Offset(966, 60), const Offset(966, 1140), pen);
  canvas.drawLine(const Offset(1020, 220), const Offset(1420, 220), pen);
  final heading = TextPainter(
    text: const TextSpan(
      text: 'POST CARD',
      style: TextStyle(
        fontSize: 38,
        letterSpacing: 9,
        fontFamily: 'serif',
        color: Color(0xff664b36),
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  heading.paint(canvas, const Offset(1020, 116));
  heading.dispose();
  // A tiny two-tone landscape stamp under the cancellation mark.
  const stamp = Rect.fromLTWH(1550, 58, 190, 170);
  canvas.drawRect(stamp, pen);
  canvas.drawRect(stamp.deflate(12), Paint()..color = const Color(0xffedce96));
  canvas.drawCircle(
    const Offset(1660, 120),
    32,
    Paint()..color = const Color(0xffbd5029),
  );
  canvas.drawPath(
    Path()
      ..moveTo(1562, 177)
      ..lineTo(1624, 134)
      ..lineTo(1686, 177)
      ..lineTo(1728, 154)
      ..lineTo(1728, 216)
      ..lineTo(1562, 216)
      ..close(),
    Paint()..color = const Color(0xff286154),
  );
  pen.color = const Color(0x99463831);
  canvas.drawCircle(const Offset(1550, 168), 64, pen);
  canvas.drawCircle(const Offset(1550, 168), 54, pen);
  for (final y in [145.0, 164.0, 183.0]) {
    canvas.drawPath(
      Path()
        ..moveTo(1370, y)
        ..relativeCubicTo(46, -36, 96, 36, 151, 0),
      pen,
    );
  }
}

class PrintShop extends StatefulWidget {
  const PrintShop({
    super.key,
    required this.png,
    required this.note,
    required this.design,
  });
  final Uint8List png;
  final String note;
  final BackDesign design;

  @override
  State<PrintShop> createState() => _PrintShopState();
}

class _PrintShopState extends State<PrintShop> {
  PaperStyle style = PaperStyle.border;
  bool note = false, ink = false, busy = false;
  late Future<Uint8List> proof = _render();

  Future<Uint8List> _render() => renderPaper(
    widget.png,
    style: style,
    note: widget.note,
    design: widget.design,
    includeNote: note,
    includeInk: ink,
  );

  void _change(VoidCallback update) {
    setState(() {
      update();
      proof = _render();
    });
  }

  Future<void> _export(Uint8List bytes, bool share) async {
    if (busy) return;
    final box = context.findRenderObject()! as RenderBox;
    setState(() => busy = true);
    try {
      if (share) {
        await sharePrint(bytes, box.localToGlobal(Offset.zero) & box.size);
      } else {
        final file = await FlutterFileDialog.saveFile(
          params: SaveFileDialogParams(
            data: bytes,
            fileName:
                'After-the-Click-${style.name}-${DateTime.now().millisecondsSinceEpoch}.png',
            mimeTypesFilter: const ['image/png'],
          ),
        );
        if (mounted && file != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr('บันทึกสำเนาแล้ว', 'Copy saved'))),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(
                'ส่งออกไม่ได้ กรุณาลองอีกครั้ง',
                'Could not export. Try again.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final postcard = style == PaperStyle.postcard;
    final header = ByteData.sublistView(widget.png);
    final portrait = !postcard && header.getUint32(16) < header.getUint32(20);
    return Scaffold(
      appBar: AppBar(title: Text(tr('ร้านอัดรูป', 'Print shop'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    children: [
                      for (final option in PaperStyle.values)
                        ChoiceChip(
                          label: Text(
                            option == PaperStyle.border
                                ? tr('4×6 ขอบขาว', '4×6 white border')
                                : tr('โปสการ์ด', 'Postcard'),
                          ),
                          selected: option == style,
                          onSelected: busy
                              ? null
                              : (value) {
                                  if (value) {
                                    _change(() {
                                      style = option;
                                      note = ink = false;
                                    });
                                  }
                                },
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<Uint8List>(
                    key: ObjectKey(proof),
                    future: proof,
                    builder: (_, snapshot) {
                      final bytes = snapshot.data;
                      final ready = bytes != null && !busy;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: const Color(0xff213d37),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxHeight: 336,
                                ),
                                child: AspectRatio(
                                  aspectRatio: portrait ? 2 / 3 : 3 / 2,
                                  child: snapshot.hasError
                                      ? Center(
                                          child: Text(
                                            snapshot.error is NoteTooLong
                                                ? tr(
                                                    'ข้อความยาวเกินพื้นที่ ลองปิดข้อความหรือลายมือ',
                                                    'Too much writing. Deselect the note or handwriting.',
                                                  )
                                                : tr(
                                                    'สร้างตัวอย่างไม่ได้',
                                                    'Preview unavailable',
                                                  ),
                                            style: const TextStyle(
                                              color: Colors.white,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        )
                                      : bytes == null
                                      ? const Center(
                                          child: CircularProgressIndicator(),
                                        )
                                      : Image.memory(
                                          bytes,
                                          cacheWidth: 960,
                                          semanticLabel: tr(
                                            'ตัวอย่างไฟล์ที่จะส่งออก',
                                            'Export preview',
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'PNG   ·   ${portrait ? '1200 × 1800' : '1800 × 1200'} px',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          Text(
                            tr(
                              'พิมพ์ที่ 4×6 นิ้ว เก็บภาพเต็มโดยไม่ตัดขอบ',
                              'Print at 4×6 inches. Full photo, no cropping.',
                            ),
                            textAlign: TextAlign.center,
                          ),
                          if (postcard && widget.note.isNotEmpty)
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                tr('ใส่ข้อความหลังรูป', 'Include back note'),
                              ),
                              value: note,
                              onChanged: busy
                                  ? null
                                  : (v) => _change(() => note = v),
                            ),
                          if (postcard && widget.design.strokes.isNotEmpty)
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                tr('ใส่ลายมือ', 'Include handwriting'),
                              ),
                              value: ink,
                              onChanged: busy
                                  ? null
                                  : (v) => _change(() => ink = v),
                            ),
                          const SizedBox(height: 12),
                          FilledButton.icon(
                            icon: const Icon(Icons.save_alt),
                            label: Text(tr('บันทึกสำเนา PNG', 'Save PNG copy')),
                            onPressed: ready
                                ? () => _export(bytes, false)
                                : null,
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.ios_share),
                            label: Text(tr('แชร์สำเนา', 'Share copy')),
                            onPressed: ready
                                ? () => _export(bytes, true)
                                : null,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
