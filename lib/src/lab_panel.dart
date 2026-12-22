import 'dart:io';
import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;

import 'bangkok_art.dart';
import 'contact_sheet.dart';
import 'domain.dart';
import 'files.dart';
import 'lab.dart';
import 'negative_strip.dart';
import 'language.dart';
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
  });
  final LocalLab lab;
  final List<Roll> rolls;
  final Set<String> negatives;
  final String? target;
  final bool enabled, notificationError, busy;
  final ValueChanged<bool> onToggle;
  final Future<void> Function() refresh;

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
        AssetCorrupt() => tr(
          'อ่านต้นฉบับไม่ได้ กรุณาตรวจไฟล์ก่อนลองอีกครั้ง',
          'Cannot read the original. Check the file and try again.',
        ),
        FileSystemException() || SqliteException(extendedResultCode: 13) => tr(
          'บันทึกไม่ได้ กรุณาตรวจพื้นที่ว่างในเครื่องแล้วลองอีกครั้ง',
          'Could not save. Check device storage and try again.',
        ),
        StateError(message: 'Negative box full') => tr(
          'กล่องเต็ม ซองยังอยู่ที่แล็บ',
          'Box full. Your envelope is still at the lab.',
        ),
        _ => tr(
          'ทำรายการไม่สำเร็จ กรุณาลองอีกครั้ง',
          'Could not complete this action. Try again.',
        ),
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
    final opened = await lab.roll(roll.id);
    if (!mounted || !opened.visible) return;
    if (roll.state == RollState.sealed && opened.letter.isNotEmpty) {
      await _readLetter(opened);
    }
    await _visit(PrintViewer(lab: lab, rollId: roll.id));
  }

  Future<void> _readLetter(Roll roll) async {
    if (!roll.visible || roll.letter.isEmpty) return;
    final sent = roll.submittedAtUtc!.toLocal();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        backgroundColor: const Color(0xfffff3d9),
        icon: const Icon(
          Icons.mark_email_read_outlined,
          color: Color(0xff964932),
        ),
        title: Text(
          tr('ถึงฉันในวันนี้', 'To my future self'),
          style: const TextStyle(color: Color(0xff432e22)),
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${sent.day} / ${sent.month} / ${sent.year}',
              style: const TextStyle(
                color: Color(0xff964932),
                letterSpacing: 1.2,
              ),
            ),
            const Divider(color: Color(0xffc9b491)),
            Text(
              roll.letter,
              style: const TextStyle(
                color: Color(0xff432e22),
                fontSize: 18,
                height: 1.65,
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(tr('อ่านจบแล้ว', 'Done')),
          ),
        ],
      ),
    );
  }

  Future<void> _copy(Roll roll) async {
    final frame = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (_) => ContactSheet(
          lab: lab,
          roll: roll,
          reprint: (ordinal) => _reprint(roll, ordinal),
        ),
      ),
    );
    if (frame == null || !mounted) return;
    final copy = (await lab.prints(roll.id))
        .lastWhere((p) => p.ordinal == frame);
    await _visit(
      PrintViewer(lab: lab, rollId: roll.id, initialPrintId: copy.id),
    );
  }

  Future<void> _reprint(Roll roll, int frame) async {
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
  }

  Future<void> _discard(Roll roll, int number) async {
    final count = (await lab.prints(roll.id)).length;
    if (!mounted) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(
          tr(
            'ทิ้งเนกาทีฟม้วนที่ $number?',
            'Discard negatives for roll $number?',
          ),
        ),
        content: Text(
          tr(
            'อัดเพิ่มไม่ได้อีกทั้ง ${roll.count} เฟรม รูปอัด $count ใบและข้อความยังอยู่ คืน 1 ช่องในกล่องและกู้เนกาทีฟกลับไม่ได้',
            'This permanently removes all ${roll.count} negatives and frees one slot. You will keep your prints ($count) and notes, but cannot reprint these frames.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('ยกเลิก', 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('ยืนยันทิ้งเนกาทีฟ', 'Discard negatives')),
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
      RollState.developing => tr(
        'กำลังล้าง · รับได้ ${due.day}/${due.month}/${due.year}  ${two(due.hour)}:${two(due.minute)} น.',
        'Developing · Ready ${due.day}/${due.month}/${due.year}  ${two(due.hour)}:${two(due.minute)}',
      ),
      RollState.ready =>
        full
            ? tr(
                'กล่องเต็ม ฝากซองไว้ที่แล็บได้จนกว่าจะมีที่ว่าง',
                'Box full. Your envelope can wait here until you have room.',
              )
            : tr('ซองพร้อมรับแล้ว', 'Ready for pickup'),
      RollState.sealed => tr(
        'รับแล้ว · ซองยังปิดอยู่',
        'Collected · Still sealed',
      ),
      RollState.opened =>
        hasNegative
            ? tr('เปิดซองแล้ว · เก็บเนกาทีฟไว้', 'Opened · Negatives saved')
            : tr('เปิดซองแล้ว · ไม่มีเนกาทีฟ', 'Opened · No negatives'),
      _ => '',
    };
    final button = switch (roll.state) {
      RollState.ready => tr('รับซอง', 'Collect envelope'),
      RollState.sealed => tr('เปิดซอง', 'Open envelope'),
      RollState.opened => tr('ดูรูปในซอง', 'View prints'),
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
        borderRadius: BorderRadius.circular(4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x172c1a08),
            blurRadius: 5,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (roll.bangkok) ...[
            const BangkokArt(envelope: true),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: roll.visible
                      ? const Color(0xff455f54)
                      : const Color(0xffac3818),
                  borderRadius: BorderRadius.circular(3),
                ),
                padding: const EdgeInsets.all(8),
                child: Icon(
                  roll.visible
                      ? Icons.drafts_outlined
                      : roll.state == RollState.developing
                      ? Icons.hourglass_bottom
                      : Icons.mail_outline,
                  color: const Color(0xfffff4da),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  roll.label.isEmpty
                      ? tr(
                          'ม้วนที่ $number · ${roll.count} รูป',
                          'Roll $number · ${roll.count} ${roll.count == 1 ? 'photo' : 'photos'}',
                        )
                      : tr(
                          '${roll.label}\nม้วนที่ $number · ${roll.count} รูป',
                          '${roll.label}\nRoll $number · ${roll.count} ${roll.count == 1 ? 'photo' : 'photos'}',
                        ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: tr('ตั้งชื่อม้วน', 'Name roll'),
                icon: const Icon(Icons.edit_outlined),
                onPressed: busy
                    ? null
                    : () => _act(() async {
                        final name = await editName(
                          context,
                          tr('ชื่อม้วนฟิล์ม', 'Roll name'),
                          roll.label,
                          clear: true,
                        );
                        if (name != null) await lab.nameRoll(roll.id, name);
                      }),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (roll.state == RollState.developing && roll.openAtUtc != null)
            Text(
              tr(
                'ฝากไว้ถึง ${due.day}/${due.month}/${due.year}  ${two(due.hour)}:${two(due.minute)} น.',
                'Held until ${due.day}/${due.month}/${due.year}  ${two(due.hour)}:${two(due.minute)}',
              ),
            )
          else if (roll.state == RollState.developing && roll.quickDevelopment)
            _Countdown(key: ValueKey(roll.id), due: due)
          else
            Text(text),
          if (button != null) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: Icon(
                  roll.visible
                      ? Icons.photo_library_outlined
                      : Icons.mail_outline,
                ),
                onPressed: busy || (full && roll.state == RollState.ready)
                    ? null
                    : () => _act(
                        () => roll.state == RollState.ready
                            ? lab.claim(roll.id)
                            : _view(roll),
                      ),
                label: Text(button),
              ),
            ),
            if (roll.visible && roll.letter.isNotEmpty)
              TextButton.icon(
                onPressed: busy ? null : () => _readLetter(roll),
                icon: const Icon(Icons.mail_outline),
                label: Text(tr('อ่านจดหมายอีกครั้ง', 'Read letter again')),
              ),
            if (hasNegative && roll.visible) ...[
              const SizedBox(height: 12),
              const Divider(),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tr('เนกาทีฟ', 'Negatives'),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xff594532),
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: tr('ตัวเลือกเนกาทีฟ', 'Negative options'),
                    enabled: !busy,
                    onSelected: (_) => _act(() => _discard(roll, number)),
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'discard',
                        child: Text(
                          tr('ทิ้งเนกาทีฟ', 'Discard negatives'),
                          style: TextStyle(color: Color(0xffac3818)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: busy
                          ? null
                          : () => _act(
                              () => _visit(
                                NegativeStrip(
                                  lab: lab,
                                  roll: roll,
                                  number: number,
                                ),
                              ),
                            ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.local_movies_outlined),
                          Text(
                            tr('ส่องเนกาทีฟ', 'View strip'),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: busy ? null : () => _act(() => _copy(roll)),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.grid_view),
                          Text(
                            tr(
                              'ใบรวมภาพ · อัดเพิ่ม',
                              'Contact sheet · Reprint',
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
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
    final headline = Text(
      tr('ห้องล้างฟิล์ม', 'Photo lab'),
      style: Theme.of(context).textTheme.headlineMedium,
    );
    final toggle = SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      tileColor: const Color(0xfff5e8cd),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      title: Text(
        tr('แจ้งเมื่อซองพร้อมรับ', 'Notify me when prints are ready'),
        style: const TextStyle(
          fontFamily: 'Pridi',
          fontSize: 16,
          color: Color(0xff36534a),
        ),
      ),
      value: widget.enabled,
      onChanged: busy ? null : widget.onToggle,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (constraints.maxWidth >= 550)
              Row(
                children: [
                  Expanded(child: headline),
                  const SizedBox(width: 16),
                  Expanded(flex: 2, child: toggle),
                ],
              )
            else ...[
              headline,
              const SizedBox(height: 6),
              toggle,
            ],
            const SizedBox(height: 8),
            if (widget.notificationError)
              Text(
                tr(
                  'แจ้งเตือนไม่ได้ ตรวจเวลารับได้ที่แล็บ',
                  'Notifications unavailable. Check pickup times here.',
                ),
              ),
            Text(
              tr(
                'กล่องเนกาทีฟ ${widget.negatives.length}/${lab.boxSize} ม้วน',
                'Negative box · ${widget.negatives.length}/${lab.boxSize} rolls',
              ),
            ),
            if (_working) const LinearProgressIndicator(),
            if (items.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    Icon(
                      Icons.markunread_mailbox_outlined,
                      size: 52,
                      color: Color(0xffac3818),
                    ),
                    SizedBox(height: 14),
                    Text(
                      tr('ยังไม่มีม้วนที่ส่งล้าง', 'No rolls at the lab yet'),
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      tr(
                        'ถ่ายไว้สักรูป แล้วส่งม้วนแรกมาที่นี่',
                        'Take a photo and send your first roll here.',
                      ),
                    ),
                  ],
                ),
              ),
            if (items.length > 1 && constraints.maxWidth >= 640)
              Wrap(
                spacing: 12,
                children: [
                  for (final (index, roll) in items)
                    SizedBox(
                      width: (constraints.maxWidth - 12) / 2,
                      child: _roll(index + 1, roll),
                    ),
                ],
              )
            else
              for (final (index, roll) in items) _roll(index + 1, roll),
          ],
        );
      },
    );
  }
}

class _Countdown extends StatefulWidget {
  const _Countdown({super.key, required this.due});
  final DateTime due;

  @override
  State<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends State<_Countdown> {
  late final Timer timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = (widget.due.difference(DateTime.now()).inMilliseconds / 1000)
        .ceil()
        .clamp(0, 999999);
    String two(int n) => n.toString().padLeft(2, '0');
    return Text(
      left == 0
          ? tr('กำลังตรวจสถานะซอง…', 'Checking envelope…')
          : tr(
              'กำลังล้าง · เหลือ ${two(left ~/ 60)}:${two(left % 60)} นาที',
              'Developing · ${two(left ~/ 60)}:${two(left % 60)} left',
            ),
      style: const TextStyle(
        color: Color(0xff993417),
        fontWeight: FontWeight.w600,
        fontSize: 16,
      ),
    );
  }
}
