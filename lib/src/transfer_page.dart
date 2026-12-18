import 'dart:async';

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
        title: Text(name ?? 'ยืนยันเพื่อนที่อยู่ใกล้'),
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
            const Text('ตรวจให้ตรงกับอีกเครื่องก่อนยืนยัน'),
            if (name == null)
              TextField(
                maxLength: 32,
                onChanged: (s) => nickname = s.trim(),
                decoration: const InputDecoration(
                  labelText: 'ชื่อเพื่อนในเครื่องนี้',
                ),
              ),
            const SizedBox(height: 12),
            Text(
              sender != null
                  ? 'ส่งรูปอัดใบนี้พร้อมข้อความและลายมือ เมื่อเพื่อนบันทึกสำเร็จ รูปใบนี้จะถูกลบจากเครื่องคุณอย่างถาวร'
                  : 'รับรูปอัดพร้อมข้อความและลายมือเข้าอัลบั้มจากเพื่อน',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('ปฏิเสธ'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(sender != null ? 'ยืนยันย้ายรูป' : 'รับรูป'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return false;
    if (name == null) {
      await lab.rememberFriend(
        peer,
        nickname.isEmpty ? 'เพื่อน • ${peer.substring(0, 5)}' : nickname,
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
      tx ? 'กำลังค้นหาเครื่องที่เปิดรับรูป…' : 'กำลังเปิด Bluetooth…',
      null,
    );
    void update(String text, double? f) {
      if (token == generation) report(text, f);
    }

    void error() {
      update(
        'เชื่อมต่อไม่สำเร็จหรือการส่งขาดช่วง ตรวจ Bluetooth และสิทธิ์อุปกรณ์ใกล้เคียง จากนั้นเปิดรับใหม่ทั้งคู่ หากมีรายการค้าง ให้ส่งต่อกับเครื่องเดิม',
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
            update('กำลังรับภาพ', (n / inbox.size).clamp(0, 1));
          }
        }, error);
        await listener.start();
        update('พร้อมรับรูป · ให้เพื่อนกดส่งตอนนี้', null);
      }
    } on StateError catch (e) {
      if (e.message == 'Wrong friend') {
        update(
          'เครื่องที่พบไม่ตรงกับเพื่อนที่เลือก ยังไม่ได้ส่งรูป กรุณาให้เพื่อนเปิดรับรูปอีกครั้ง',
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
      title: Text(sending ? 'ส่งรูปให้เพื่อน' : 'รับรูปและรายการค้าง'),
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
                sending ? 'ส่งต่อความทรงจำ' : 'ไปรษณีย์ใกล้ตัว',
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
                    ? 'ให้เพื่อนเปิดแท็บรับรูป แล้วกดเปิดรับรูปก่อน วางเครื่องไว้ใกล้กันและเปิดหน้านี้ค้างไว้จนส่งเสร็จ'
                    : 'เปิดรับรูปทีละใบ ให้ผู้ส่งเลือกส่งรูปผ่าน Bluetooth แล้วตรวจรหัสทั้งสองจอให้ตรงกัน',
              ),
              const SizedBox(height: 14),
              if (sending)
                const Text(
                  'นี่คือการย้ายรูปอัด ไม่เก็บสำเนาใบนี้ไว้ หากเป็นใบสุดท้ายจะไม่มีรูปนี้ในอัลบั้มของคุณอีก เนกาทีฟที่ยังเก็บไว้จะอยู่เหมือนเดิม',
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
                    child: const Text('ปิดการเชื่อมต่อ'),
                  ),
                if (widget.onConnection == null)
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('กลับไปที่แอป'),
                  )
                else if (finished)
                  FilledButton(onPressed: stop, child: const Text('เสร็จสิ้น')),
              ] else
                FutureBuilder<List<Delivery>>(
                  future: pending,
                  builder: (ctx, snap) {
                    if (snap.hasError) {
                      return const Text('ตรวจรายการไม่ได้ กรุณาลองใหม่');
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
                                  decoration: const InputDecoration(
                                    labelText: 'ผู้รับ',
                                    border: OutlineInputBorder(),
                                  ),
                                  items: [
                                    const DropdownMenuItem(
                                      value: '',
                                      child: Text('ค้นหาเพื่อนใกล้ตัว'),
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
                            label: Text(sending ? 'ค้นหาผู้รับ' : 'เปิดรับรูป'),
                          ),
                        for (final d in waiting)
                          Card(
                            child: ListTile(
                              title: Text(
                                d.phase == 'held'
                                    ? 'รอยืนยันจากผู้ส่ง'
                                    : d.phase == 'sent'
                                    ? 'รอส่งคำยืนยันสุดท้าย'
                                    : 'รูปถูกล็อกระหว่างส่ง',
                              ),
                              subtitle: FutureBuilder<String?>(
                                future: lab.friendName(d.peer),
                                builder: (_, s) => Text(
                                  '${s.data ?? 'เพื่อน'} · ${d.id.substring(0, 6)}',
                                ),
                              ),
                              trailing: d.phase == 'held'
                                  ? null
                                  : TextButton(
                                      onPressed: () => start(resume: d),
                                      child: const Text('ส่งต่อ'),
                                    ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              const SizedBox(height: 12),
              const Text(
                'หากการส่งสะดุด รูปอาจถูกล็อกไว้ เปิดแท็บรับรูป ทั้งสองเครื่อง ผู้รับเปิดรับใหม่ ผู้ส่งเลือกส่งต่อ หากอีกเครื่องหาย อาจกู้สิทธิ์ไม่ได้',
                style: TextStyle(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
