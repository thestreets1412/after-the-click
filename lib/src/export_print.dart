import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'language.dart';
import 'studio_sheet.dart';
import 'print_back.dart';

enum PrintExport { original, framed, back, both, story }

Future<PrintExport?> chooseExport(
  BuildContext context, {
  required bool hasNotes,
}) => studioSheet<PrintExport>(
  context,
  title: tr('แชร์สำเนา PNG', 'Share a PNG copy'),
  icon: Icons.ios_share,
  content: (sheet) => [
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        tr(
          'รูปอัดยังอยู่กับคุณ หากต้องการมอบรูปใบนี้ให้เพื่อน ให้ใช้ Bluetooth',
          'You keep this print. Use Bluetooth to give it away instead.',
        ),
        style: const TextStyle(color: Color(0xff67523c), fontSize: 15),
      ),
    ),
    StudioLabel(tr('เฉพาะภาพด้านหน้า', 'Front only')),
    for (final mode in PrintExport.values.where(
      (m) => m != PrintExport.back && m != PrintExport.both,
    ))
      _format(sheet, mode),
    if (hasNotes) ...[
      StudioLabel(tr('รวมข้อความส่วนตัว', 'Includes private notes')),
      _format(sheet, PrintExport.back),
      _format(sheet, PrintExport.both),
    ],
  ],
);

Widget _format(BuildContext sheet, PrintExport mode) => StudioChoice(
  title: switch (mode) {
    PrintExport.original => tr('รูปเต็มความละเอียด', 'Full-resolution photo'),
    PrintExport.framed => tr('รูปพร้อมขอบขาว', 'White border'),
    PrintExport.story => tr('สตอรี่ 9:16', 'Story · 9:16'),
    PrintExport.back => tr(
      'ด้านหลังพร้อมข้อความและลายมือ',
      'Back with notes and handwriting',
    ),
    PrintExport.both => tr(
      'หน้าและหลังวางคู่กัน',
      'Front and back side by side',
    ),
  },
  leading: SizedBox(
    width: 52,
    height: 50,
    child: Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (mode != PrintExport.back)
            Container(
              width: mode == PrintExport.both
                  ? 24
                  : mode == PrintExport.story
                  ? 24
                  : 45,
              height: mode == PrintExport.story ? 43 : 33,
              decoration: BoxDecoration(
                color: studioPetrol,
                border: mode == PrintExport.framed
                    ? Border.all(color: Colors.white, width: 4)
                    : null,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x40251600),
                    offset: Offset(0, 2),
                    blurRadius: 3,
                  ),
                ],
              ),
              child: const Icon(
                Icons.landscape,
                size: 19,
                color: Color(0xffedb873),
              ),
            ),
          if (mode == PrintExport.back || mode == PrintExport.both)
            Container(
              width: mode == PrintExport.both ? 24 : 45,
              height: 33,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xffc8a67a)),
              ),
              child: const Icon(
                Icons.draw_outlined,
                color: studioRust,
                size: 19,
              ),
            ),
        ],
      ),
    ),
  ),
  onTap: () => Navigator.pop(sheet, mode),
);

/// Writes only the selected side(s) to the share cache. Some Android
/// recipients use the share provider's own copy after the chooser closes.
Future<void> sharePrint(Uint8List bytes, Rect origin) =>
    sharePngs(Stream.value(bytes), origin);

/// Stage one full-resolution image at a time. Only present the share sheet
/// after every selected image has been read and written successfully.
Future<void> sharePngs(Stream<Uint8List> images, Rect origin) async {
  final directory = await Directory.systemTemp.createTemp('atc-share-');
  try {
    final files = <XFile>[];
    await for (final bytes in images) {
      final number = (files.length + 1).toString().padLeft(2, '0');
      final file = await File('${directory.path}/After-the-Click-$number.png')
          .writeAsBytes(bytes);
      files.add(XFile(file.path, mimeType: 'image/png'));
    }
    if (files.isEmpty) return;
    await SharePlus.instance.share(
      ShareParams(files: files, sharePositionOrigin: origin),
    );
  } finally {
    await directory.delete(recursive: true);
  }
}

class NoteTooLong implements Exception {
  const NoteTooLong();
}

/// Lay out the full note independently of scroll position and device size.
/// The 320-unit writing surface is shared with the back editor.
Future<Uint8List> renderExport(
  PrintExport mode,
  Uint8List png,
  String note,
  BackDesign design,
) async {
  if (mode == PrintExport.original) return png;
  final withBack = mode == PrintExport.back || mode == PrintExport.both;
  final story = mode == PrintExport.story;
  const width = 344.0;
  const gap = 8.0;
  const margin = 12.0;
  const inkHeight = 220.0;
  TextPainter? text;
  ui.Image? image;
  try {
    if (withBack && note.isNotEmpty) {
      text = TextPainter(
        text: TextSpan(text: note, style: design.style),
        textAlign: design.align,
        textDirection: TextDirection.ltr,
        maxLines: 80,
      )..layout(minWidth: 320, maxWidth: 320);
      if (text.didExceedMaxLines) throw const NoteTooLong();
    }
    if (mode != PrintExport.back) {
      final header = ByteData.sublistView(png);
      final codec = await ui.instantiateImageCodec(
        png,
        targetWidth: header.getUint32(16) >= header.getUint32(20) ? 2048 : null,
        targetHeight: header.getUint32(16) < header.getUint32(20) ? 2048 : null,
        allowUpscaling: false,
      );
      try {
        image = (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
    }
    final ink = withBack && design.strokes.isNotEmpty;
    final textHeight = text?.height ?? 0;
    final frontHeight = image == null
        ? 0.0
        : 320 * image.height / image.width + 36;
    final backHeight = max(244.0, textHeight + (ink ? inkHeight : 0) + 24);
    final h = story
        ? width * 16 / 9
        : withBack
        ? max(frontHeight, backHeight)
        : frontHeight;
    final w = mode == PrintExport.both ? 2 * width + gap : width;
    // Bound GPU allocations even for unusually long notes.
    final scale = story ? 1080 / width : min(4.0, 4096 / h);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(scale);
    canvas.drawColor(const Color(0xff24443d), BlendMode.src);
    if (image != null) {
      final paper = Rect.fromCenter(
        center: Offset(width / 2, h / 2),
        width: story ? width - 32 : width,
        height: story ? min(frontHeight, h - 32) : h,
      );
      canvas.drawRect(paper, Paint()..color = const Color(0xfffffdf6));
      paintImage(
        canvas: canvas,
        rect: const EdgeInsets.fromLTRB(12, 12, 12, 24).deflateRect(paper),
        image: image,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      );
      canvas.translate(width + gap, 0);
    }
    if (withBack) {
      canvas.drawRect(
        Rect.fromLTWH(0, 0, width, h),
        Paint()..color = const Color(0xfffff9e9),
      );
      canvas.translate(margin, margin);
      text?.paint(canvas, Offset.zero);
      if (ink) {
        canvas.translate(0, textHeight);
        paintPrintInk(canvas, const Size(320, inkHeight), design);
      }
    }
    final picture = recorder.endRecording();
    try {
      final output = await picture.toImage(
        (w * scale).round(),
        (h * scale).round(),
      );
      try {
        final data = await output.toByteData(format: ui.ImageByteFormat.png);
        if (data == null) throw StateError('Export failed');
        return Uint8List.sublistView(data);
      } finally {
        output.dispose();
      }
    } finally {
      picture.dispose();
    }
  } finally {
    image?.dispose();
    text?.dispose();
  }
}
