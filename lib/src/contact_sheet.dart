import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'domain.dart';
import 'lab.dart';
import 'language.dart';

/// Positive proofs made from the retained negatives, including frames whose
/// last paper print has already been given away or discarded.
class ContactSheet extends StatefulWidget {
  const ContactSheet({
    super.key,
    required this.lab,
    required this.roll,
    required this.reprint,
  });
  final LocalLab lab;
  final Roll roll;
  final Future<void> Function(int ordinal) reprint;

  @override
  State<ContactSheet> createState() => _ContactSheetState();
}

class _ContactSheetState extends State<ContactSheet> {
  final _circled = <int>{};
  final _completed = <int>{};
  bool _busy = false;

  Future<void> _print() async {
    if (_busy || _circled.isEmpty) return;
    setState(() => _busy = true);
    final order = _circled.toList()..sort();
    for (final ordinal in order) {
      try {
        await widget.reprint(ordinal);
      } catch (_) {
        if (!mounted) return;
        setState(() => _busy = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(
                'อัดเฟรม $ordinal ไม่สำเร็จ ภาพที่ยังไม่ได้อัดยังวงไว้ให้',
                'Could not print frame $ordinal. Unfinished frames are still circled.',
              ),
            ),
          ),
        );
        return;
      }
      if (!mounted) return;
      setState(() {
        _circled.remove(ordinal);
        _completed.add(ordinal);
      });
    }
    Navigator.pop(context, order.first);
  }

  @override
  Widget build(BuildContext context) {
    final roll = widget.roll;
    final n = _circled.length;
    final size = MediaQuery.sizeOf(context);
    final wide =
        size.width >= 560 &&
        size.width > size.height &&
        MediaQuery.textScalerOf(context).scale(16) < 27;
    final action = FilledButton(
      onPressed: _busy || n == 0 ? null : _print,
      child: Text(
        _busy
            ? tr('กำลังอัดภาพ…', 'Printing…')
            : tr('อัดเพิ่ม $n ใบ', 'Reprint $n'),
      ),
    );
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(
          actions: wide
              ? [
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: action,
                  ),
                ]
              : null,
          title: Text(tr('ใบรวมภาพ', 'Contact sheet')),
        ),
        body: SafeArea(
          child: ListView(
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: wide ? 6 : 16,
            ),
            children: [
              if (roll.label.isNotEmpty)
                Text(roll.label, style: Theme.of(context).textTheme.titleLarge),
              Text(
                tr(
                  'แตะเพื่อวงภาพที่อยากอัดเพิ่ม แตะซ้ำเพื่อลบวง',
                  'Tap a frame to circle it for reprinting. Tap again to undo.',
                ),
              ),
              const SizedBox(height: 14),
              ColoredBox(
                color: const Color(0xff231f1b),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 160,
                          crossAxisSpacing: 6,
                          mainAxisSpacing: 6,
                        ),
                    itemCount: roll.visible ? roll.count : 0,
                    itemBuilder: (context, i) {
                      final frame = i + 1;
                      final circled = _circled.contains(frame);
                      final done = _completed.contains(frame);
                      return _Proof(
                        lab: widget.lab,
                        id: roll.id,
                        frame: frame,
                        circled: circled,
                        done: done,
                        onTap: _busy || done
                            ? null
                            : () => setState(() {
                                if (!_circled.add(frame)) {
                                  _circled.remove(frame);
                                }
                              }),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                tr(
                  'อัดเพิ่มเฟรมละ 1 ใบลงซองเดิม ด้านหลังจะว่าง',
                  'Each circled frame adds one print with a blank back to this envelope.',
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: wide
            ? null
            : SafeArea(minimum: const EdgeInsets.all(12), child: action),
      ),
    );
  }
}

class _Proof extends StatefulWidget {
  const _Proof({
    required this.lab,
    required this.id,
    required this.frame,
    required this.circled,
    required this.done,
    required this.onTap,
  });
  final LocalLab lab;
  final String id;
  final int frame;
  final bool circled, done;
  final VoidCallback? onTap;

  @override
  State<_Proof> createState() => _ProofState();
}

class _ProofState extends State<_Proof> {
  late final Future<Uint8List> _bytes = widget.lab.negativeFrame(
    widget.id,
    widget.frame,
  );

  @override
  Widget build(BuildContext context) {
    final frame = widget.frame;
    const missing = Center(
      child: Icon(Icons.broken_image_outlined, color: Colors.white),
    );
    return FutureBuilder<Uint8List>(
      future: _bytes,
      builder: (context, result) {
        final bytes = result.data;
        final tap = bytes == null ? null : widget.onTap;
        return Semantics(
          label: tr('เฟรมที่ $frame', 'Frame $frame'),
          selected: widget.circled,
          value: widget.done ? tr('อัดแล้ว', 'Printed') : null,
          button: true,
          enabled: tap != null,
          onTap: tap,
          excludeSemantics: true,
          child: GestureDetector(
            key: ValueKey('proof-$frame'),
            onTap: tap,
            behavior: HitTestBehavior.opaque,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (bytes != null)
                  Image.memory(
                    bytes,
                    fit: BoxFit.contain,
                    cacheWidth: 360,
                    errorBuilder: (_, _, _) => missing,
                  )
                else if (result.hasError)
                  missing
                else
                  const Center(child: CircularProgressIndicator()),
                Positioned(
                  left: 0,
                  bottom: 0,
                  child: ColoredBox(
                    color: const Color(0xff231f1b),
                    child: Text(
                      ' ${frame.toString().padLeft(2, '0')} ',
                      style: const TextStyle(
                        color: Color(0xfff9c68c),
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ),
                if (widget.circled) const CustomPaint(painter: _PencilRing()),
                if (widget.done)
                  const Center(
                    child: Icon(Icons.check_circle, color: Colors.white),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PencilRing extends CustomPainter {
  const _PencilRing();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-.16);
    final oval = Rect.fromCenter(
      center: Offset.zero,
      width: size.width * .91,
      height: size.height * .74,
    );
    final pencil = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3
      ..color = const Color(0xfffa472a);
    canvas.drawArc(oval, -1.4, 6.5, false, pencil);
    canvas.drawArc(
      oval.deflate(3),
      -2.8,
      2.5,
      false,
      pencil..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_PencilRing oldDelegate) => false;
}
