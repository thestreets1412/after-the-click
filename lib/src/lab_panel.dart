import 'dart:io';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import 'albums_page.dart';
import 'domain.dart';
import 'files.dart';
import 'lab.dart';
import 'print_viewer.dart';

class LabPanel extends StatefulWidget {
  const LabPanel({
    super.key,
    required this.lab,
    required this.rolls,
    required this.negatives,
    required this.target,
    required this.enabled,
    required this.notificationError,
    required this.busy,
    required this.onToggle,
    required this.refresh,
    required this.onCamera,
  });
  final LocalLab lab;
  final List<Roll> rolls;
  final Set<String> negatives;
  final String? target;
  final bool enabled, notificationError, busy;
  final ValueChanged<bool> onToggle;
  final Future<void> Function() refresh;
  final VoidCallback onCamera;

  @override
  State<LabPanel> createState() => _LabPanelState();
}

class _LabPanelState extends State<LabPanel> {
  LocalLab get lab => widget.lab;
  bool _working = false;
  bool get busy => _working || widget.busy;
  bool get full => widget.negatives.length >= lab.boxSize;
  final _tokens = <String, String>{};

  Future<void> _act(Future<void> Function() task) async {
    if (busy) return;
    setState(() => _working = true);
    try {
      await task();
    } catch (e) {
      if (!mounted) return;
      final message = switch (e) {
        AssetCorrupt() => 'อ่านต้นฉบับไม่ได้ กรุณาตรวจไฟล์ก่อนลองอีกครั้ง',
        FileSystemException() || SqliteException(extendedResultCode: 13) =>
          'บันทึกไม่ได้ กรุณาตรวจพื้นที่ว่างในเครื่องแล้วลองอีกครั้ง',
        StateError(message: 'Negative box full') =>
          'กล่องเต็ม ซองยังอยู่ที่แล็บ',
        _ => 'ทำรายการไม่สำเร็จ กรุณาลองอีกครั้ง',
      };
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) await widget.refresh();
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _visit(Widget page) async {
    if (!mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> _view(Roll roll) async {
    if (roll.state == RollState.sealed) await lab.openEnvelope(roll.id);
    if (!(await lab.roll(roll.id)).visible) return;
    await _visit(PrintViewer(lab: lab, rollId: roll.id));
  }

  Future<void> _copy(Roll roll) async {
    final frame = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('อัดเพิ่มลงซอง'),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: Text('ใบใหม่จะมีด้านหลังว่าง ย้ายเข้าอัลบั้มได้หลังอัด'),
          ),
          for (var i = 1; i <= roll.count; i++)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, i),
              child: Text('เฟรมที่ $i'),
            ),
        ],
      ),
    );
    if (frame == null || !mounted) return;
    final request = '${roll.id}:$frame';
    final token = _tokens.putIfAbsent(
      request,
      () => List.generate(
        16,
        (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join(),
    );
    if (await lab.operationStatus(token) != OperationStatus.done) {
      await lab.reprint(roll.id, frame, token);
    }
    _tokens.remove(request);
    final copy = (await lab.prints(roll.id))
        .lastWhere((p) => p.ordinal == frame);
    await _visit(
      PrintViewer(lab: lab, rollId: roll.id, initialPrintId: copy.id),
    );
  }

  Future<void> _discard(Roll roll, int number) async {
    final count = (await lab.prints(roll.id)).length;
    if (!mounted) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('ทิ้งเนกาทีฟม้วนที่ $number?'),
        content: Text(
          'อัดเพิ่มไม่ได้อีกทั้ง ${roll.count} เฟรม รูปอัด $count ใบและข้อความยังอยู่ คืน 1 ช่องในกล่องและกู้เนกาทีฟกลับไม่ได้',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('ยกเลิก'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ยืนยันทิ้งเนกาทีฟ'),
          ),
        ],
      ),
    );
    if (yes == true) await lab.discardNegative(roll.id);
  }

  Widget _roll(int number, Roll roll) {
    final hasNegative = widget.negatives.contains(roll.id);
    final due = roll.readyAtUtc!.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    final text = switch (roll.state) {
      RollState.developing =>
        'กำลังล้าง · รับได้ ${due.day}/${due.month}/${due.year}  ${two(due.hour)}:${two(due.minute)} น.',
      RollState.ready =>
        full
            ? 'กล่องเต็ม ฝากซองไว้ที่แล็บได้จนกว่าจะมีที่ว่าง'
            : 'ซองพร้อมรับแล้ว',
      RollState.sealed => 'รับแล้ว · ซองยังปิดอยู่',
      RollState.opened =>
        hasNegative
            ? 'เปิดซองแล้ว · เก็บเนกาทีฟไว้'
            : 'เปิดซองแล้ว · ไม่มีเนกาทีฟ',
      _ => '',
    };
    final button = switch (roll.state) {
      RollState.ready => 'รับซอง',
      RollState.sealed => 'เปิดซอง',
      RollState.opened => 'ดูรูปในซอง',
      _ => null,
    };
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xfffffaf0),
        border: Border.all(
          color: widget.target == roll.id
              ? const Color(0xffac3818)
              : const Color(0xffdbcbb6),
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                roll.visible ? Icons.drafts_outlined : Icons.mail_outline,
                color: const Color(0xffac3818),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'ม้วนที่ $number · ${roll.count} รูป',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(text),
          if (button != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Wrap(
                spacing: 8,
                children: [
                  FilledButton(
                    onPressed: busy || (full && roll.state == RollState.ready)
                        ? null
                        : () => _act(
                            () => roll.state == RollState.ready
                                ? lab.claim(roll.id)
                                : _view(roll),
                          ),
                    child: Text(button),
                  ),
                  if (hasNegative && roll.visible) ...[
                    OutlinedButton(
                      onPressed: busy ? null : () => _act(() => _copy(roll)),
                      child: const Text('อัดเพิ่ม'),
                    ),
                    TextButton(
                      onPressed: busy
                          ? null
                          : () => _act(() => _discard(roll, number)),
                      child: const Text('ทิ้งเนกาทีฟ'),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.rolls.indexed
        .where((pair) => pair.$2.submittedAtUtc != null)
        .toList()
        .reversed
        .toList();
    final target = items.indexWhere((pair) => pair.$2.id == widget.target);
    if (target > 0) items.insert(0, items.removeAt(target));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'แล็บ',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            OutlinedButton.icon(
              onPressed: busy
                  ? null
                  : () => _act(() => _visit(AlbumsPage(lab: lab))),
              icon: const Icon(Icons.photo_album_outlined),
              label: const Text('อัลบั้ม'),
            ),
          ],
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('แจ้งเมื่อซองพร้อมรับ'),
          value: widget.enabled,
          onChanged: busy ? null : widget.onToggle,
        ),
        if (widget.notificationError)
          const Text('แจ้งเตือนไม่ได้ ตรวจเวลารับได้ที่แล็บ'),
        Text('กล่องเนกาทีฟ ${widget.negatives.length}/${lab.boxSize} ม้วน'),
        if (_working) const LinearProgressIndicator(),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text('ยังไม่มีม้วนที่ส่งล้าง'),
          ),
        for (final (index, roll) in items) _roll(index + 1, roll),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: busy ? null : widget.onCamera,
          child: Text(
            widget.rolls.any((r) => r.submittedAtUtc == null)
                ? 'กลับไปที่ม้วนเดิม'
                : 'ไปเริ่มม้วนใหม่',
          ),
        ),
      ],
    );
  }
}
