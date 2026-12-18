import 'dart:async';

import 'language.dart';

import 'package:material_ui/material_ui.dart';

import 'bluetooth_link.dart';
import 'lab.dart';
import 'post_office.dart';

class TransferPage extends StatefulWidget {
  const TransferPage({
    super.key,
    required this.lab,
    this.item,
    this.onConnection,
  });
  final ValueChanged<bool>? onConnection;
  final LocalLab lab;
  final String? item;
  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  LocalLab get lab => widget.lab;
  BluetoothSender? sender;
  BluetoothReceiver? receiver;
  late Future<List<Delivery>> pending = lab.pendingTransfers();
  late final contacts = lab.friends();
  String selected = '';
  bool get active => sender != null || receiver != null;
  bool get sending => widget.item != null;
  String state = '';
  double? fraction;
  bool finished = false;
  int generation = 0;
  void report(String s, double? f) {
    if (!mounted) return;
    setState(() {
      state = s;
      fraction = f;
    });
  }

  Future<bool> verify(String peer, String code) async {
    if (sending && selected.isNotEmpty && peer != selected) {
      throw StateError('Wrong friend');
    }
    final name = await lab.friendName(peer);
    if (!mounted) return false;
    var nickname = '';
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Text(
          name ?? tr('ยืนยันเพื่อนที่อยู่ใกล้', 'Confirm nearby friend'),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              code,
              style: const TextStyle(
                fontSize: 29,
                fontFamily: 'monospace',
                letterSpacing: 4,
                color: Color(0xffac3818),
              ),
            ),
            Text(
              tr(
                'ตรวจให้ตรงกับอีกเครื่องก่อนยืนยัน',
                'Check that this code matches on both devices.',
              ),
            ),
            if (name == null)
              TextField(
                maxLength: 32,
                onChanged: (s) => nickname = s.trim(),
                decoration: InputDecoration(
                  labelText: tr(
                    'ชื่อเพื่อนในเครื่องนี้',
                    'Friend’s name on this device',
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              sender != null
                  ? tr(
                      'ส่งรูปอัดใบนี้พร้อมข้อความและลายมือ เมื่อเพื่อนบันทึกสำเร็จ รูปใบนี้จะถูกลบจากเครื่องคุณอย่างถาวร',
                      'Send this print with its note and handwriting? When your friend saves it, this print will be permanently removed from your device.',
                    )
                  : tr(
                      'รับรูปอัดพร้อมข้อความและลายมือเข้าอัลบั้มจากเพื่อน',
                      'Receive this print, note and handwriting in your gift album?',
                    ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('ปฏิเสธ', 'Decline')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              sender != null
                  ? tr('ยืนยันย้ายรูป', 'Move print')
                  : tr('รับรูป', 'Receive'),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return false;
    if (name == null) {
      await lab.rememberFriend(
        peer,
        nickname.isEmpty
            ? tr(
                'เพื่อน • ${peer.substring(0, 5)}',
                'Friend • ${peer.substring(0, 5)}',
              )
            : nickname,
      );
    }
    return true;
  }

  Future<void> start({Delivery? resume}) async {
    if (active) return;
    widget.onConnection?.call(true);
    final token = ++generation;
    final tx = sending || resume != null;
    report(
      tx
          ? tr('กำลังค้นหาเครื่องที่เปิดรับรูป…', 'Looking for a receiver…')
          : tr('กำลังเปิด Bluetooth…', 'Starting Bluetooth…'),
      null,
    );
    void update(String text, double? f) {
      if (token == generation) report(text, f);
    }

    void error() {
      update(
        tr(
          'เชื่อมต่อไม่สำเร็จหรือการส่งขาดช่วง ตรวจ Bluetooth และสิทธิ์อุปกรณ์ใกล้เคียง จากนั้นเปิดรับใหม่ทั้งคู่ หากมีรายการค้าง ให้ส่งต่อกับเครื่องเดิม',
          'Connection interrupted. Check Bluetooth and nearby device permissions. Reopen Receive on both devices. For a pending transfer, resume with the same friend.',
        ),
        null,
      );
    }

    try {
      if (tx) {
        final link = sender = BluetoothSender();
        await link.connect();
        if (!mounted || token != generation) return;
        await PrintSender(
          lab,
          link,
          verify,
          update,
        ).send(item: widget.item, resume: resume);
        finished = true;
        await link.close();
      } else {
        final inbox = PrintReceiver(lab, verify, update);
        final listener = receiver = BluetoothReceiver(inbox.handle, (n) {
          if (inbox.size > 0 && inbox.phase == 'accept' && (n % 32768 < 520)) {
            update(
              tr('กำลังรับภาพ', 'Receiving print'),
              (n / inbox.size).clamp(0, 1),
            );
          }
        }, error);
        await listener.start();
        update(
          tr(
            'พร้อมรับรูป · ให้เพื่อนกดส่งตอนนี้',
            'Ready to receive · Your friend can send now',
          ),
          null,
        );
      }
    } on StateError catch (e) {
      if (e.message == 'Wrong friend') {
        update(
          tr(
            'เครื่องที่พบไม่ตรงกับเพื่อนที่เลือก ยังไม่ได้ส่งรูป กรุณาให้เพื่อนเปิดรับรูปอีกครั้ง',
            'This device belongs to a different friend. Your print is still here. Ask the selected friend to start receiving again.',
          ),
          null,
        );
      } else {
        error();
      }
    } catch (_) {
      error();
    }
  }

  Future<void> stop() async {
    generation++;
    await sender?.close();
    await receiver?.close();
    if (mounted) {
      setState(() {
        finished = false;
        sender = null;
        receiver = null;
        pending = lab.pendingTransfers();
        state = '';
        fraction = null;
      });
      widget.onConnection?.call(false);
    }
  }

  @override
  void dispose() {
    generation++;
    unawaited(sender?.close());
    unawaited(receiver?.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        sending
            ? tr('ส่งรูปให้เพื่อน', 'Give a print')
            : tr('รับรูปและรายการค้าง', 'Receive & pending transfers'),
      ),
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 18),
              const Icon(
                Icons.bluetooth_connected,
                size: 48,
                color: Color(0xff35554c),
              ),
              const SizedBox(height: 16),
              Text(
                sending
                    ? tr('ส่งต่อความทรงจำ', 'Pass on a memory')
                    : tr('ไปรษณีย์ใกล้ตัว', 'Nearby post'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 25,
                  fontFamily: 'Mali',
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                sending
                    ? tr(
                        'ให้เพื่อนเปิดแท็บรับรูป แล้วกดเปิดรับรูปก่อน วางเครื่องไว้ใกล้กันและเปิดหน้านี้ค้างไว้จนส่งเสร็จ',
                        'Ask your friend to open the Receive tab and tap Start receiving. Keep both devices nearby and stay on this screen until the transfer finishes.',
                      )
                    : tr(
                        'เปิดรับรูปทีละใบ ให้ผู้ส่งเลือกส่งรูปผ่าน Bluetooth แล้วตรวจรหัสทั้งสองจอให้ตรงกัน',
                        'Receive one print at a time. Ask the sender to send via Bluetooth, then compare the codes on both devices.',
                      ),
              ),
              const SizedBox(height: 14),
              if (sending)
                Text(
                  tr(
                    'นี่คือการย้ายรูปอัด ไม่เก็บสำเนาใบนี้ไว้ หากเป็นใบสุดท้ายจะไม่มีรูปนี้ในอัลบั้มของคุณอีก เนกาทีฟที่ยังเก็บไว้จะอยู่เหมือนเดิม',
                    'This print will move to your friend. If it is your last copy, the photo will disappear from your album. Any negatives you kept will stay with you.',
                  ),
                  style: TextStyle(color: Color(0xff94331b)),
                ),
              const SizedBox(height: 18),
              if (active) ...[
                if (fraction != null) LinearProgressIndicator(value: fraction),
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    state,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                if (!finished)
                  OutlinedButton(
                    onPressed: stop,
                    child: Text(tr('ปิดการเชื่อมต่อ', 'Disconnect')),
                  ),
                if (widget.onConnection == null)
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(tr('กลับไปที่แอป', 'Back to app')),
                  )
                else if (finished)
                  FilledButton(
                    onPressed: stop,
                    child: Text(tr('เสร็จสิ้น', 'Done')),
                  ),
              ] else
                FutureBuilder<List<Delivery>>(
                  future: pending,
                  builder: (ctx, snap) {
                    if (snap.hasError) {
                      return Text(
                        tr(
                          'ตรวจรายการไม่ได้ กรุณาลองใหม่',
                          'Could not load transfers. Try again.',
                        ),
                      );
                    }
                    if (!snap.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final waiting = snap.requireData
                        .where((d) => !sending || d.item == widget.item)
                        .toList();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (sending && waiting.isEmpty)
                          FutureBuilder<Map<String, String>>(
                            future: contacts,
                            builder: (context, snapshot) {
                              final names = snapshot.data;
                              if (names == null || names.isEmpty) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: DropdownButtonFormField<String>(
                                  initialValue: selected,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    labelText: tr('ผู้รับ', 'Recipient'),
                                    border: OutlineInputBorder(),
                                  ),
                                  items: [
                                    DropdownMenuItem(
                                      value: '',
                                      child: Text(
                                        tr(
                                          'ค้นหาเพื่อนใกล้ตัว',
                                          'Find a nearby friend',
                                        ),
                                      ),
                                    ),
                                    for (final entry in names.entries)
                                      DropdownMenuItem(
                                        value: entry.key,
                                        child: Text(
                                          entry.value,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                  ],
                                  onChanged: (v) =>
                                      setState(() => selected = v ?? ''),
                                ),
                              );
                            },
                          ),
                        if (!sending || waiting.isEmpty)
                          FilledButton.icon(
                            onPressed: () => start(),
                            icon: const Icon(Icons.bluetooth),
                            label: Text(
                              sending
                                  ? tr('ค้นหาผู้รับ', 'Find receiver')
                                  : tr('เปิดรับรูป', 'Start receiving'),
                            ),
                          ),
                        for (final d in waiting)
                          Card(
                            child: ListTile(
                              title: Text(
                                d.phase == 'held'
                                    ? tr(
                                        'รอยืนยันจากผู้ส่ง',
                                        'Waiting for the sender',
                                      )
                                    : d.phase == 'sent'
                                    ? tr(
                                        'รอส่งคำยืนยันสุดท้าย',
                                        'Waiting to send final confirmation',
                                      )
                                    : tr(
                                        'รูปถูกล็อกระหว่างส่ง',
                                        'Print locked during transfer',
                                      ),
                              ),
                              subtitle: FutureBuilder<String?>(
                                future: lab.friendName(d.peer),
                                builder: (_, s) => Text(
                                  '${s.data ?? tr('เพื่อน', 'Friend')} · ${d.id.substring(0, 6)}',
                                ),
                              ),
                              trailing: d.phase == 'held'
                                  ? null
                                  : TextButton(
                                      onPressed: () => start(resume: d),
                                      child: Text(tr('ส่งต่อ', 'Resume')),
                                    ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              const SizedBox(height: 12),
              Text(
                tr(
                  'หากการส่งสะดุด รูปอาจถูกล็อกไว้ เปิดแท็บรับรูป ทั้งสองเครื่อง ผู้รับเปิดรับใหม่ ผู้ส่งเลือกส่งต่อ หากอีกเครื่องหาย อาจกู้สิทธิ์ไม่ได้',
                  'If interrupted, the print may stay locked. Open Receive on both devices. The recipient should start receiving again and the sender should tap Resume. Losing access to either device may prevent recovery.',
                ),
                style: TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
