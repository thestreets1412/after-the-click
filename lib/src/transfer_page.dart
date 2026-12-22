import 'dart:async';
import 'dart:typed_data';

import 'print_back.dart';

import 'language.dart';

import 'package:material_ui/material_ui.dart';

import 'studio_panels.dart';
import 'studio_sheet.dart';
import 'bluetooth_link.dart';
import 'lab.dart';
import 'post_office.dart';

class TransferPage extends StatefulWidget {
  const TransferPage({
    super.key,
    required this.lab,
    this.item,
    this.print,
    this.design,
    this.onConnection,
  });
  final ValueChanged<bool>? onConnection;
  final LocalLab lab;
  final String? item;
  final PrintInfo? print;
  final BackDesign? design;
  @override
  State<TransferPage> createState() => _TransferPageState();
}

class _TransferPageState extends State<TransferPage> {
  LocalLab get lab => widget.lab;
  BluetoothSender? sender;
  BluetoothReceiver? receiver;
  late Future<List<Delivery>> pending = lab.pendingTransfers();
  late final contacts = lab.friends();
  late final preview = lab.readPrint(widget.item!);
  late final destination = lab.giftAlbumTitle();
  bool back = false;
  String selected = '';
  bool get active => sender != null || receiver != null;
  bool get sending => widget.item != null;
  String state = '';
  double? fraction;
  bool finished = false;
  int generation = 0;
  DialogRoute<bool>? _prompt;

  void _dismissPrompt() {
    final route = _prompt;
    if (route != null && route.isActive) {
      route.navigator?.removeRoute(route);
    }
  }

  void report(String s, double? f) {
    if (!mounted) return;
    setState(() {
      state = s;
      fraction = f;
    });
  }

  Future<bool> verify(String peer, String code, [GiftInfo? info]) async {
    final token = generation;
    final tx = sender != null;
    if (sending && selected.isNotEmpty && peer != selected) {
      throw StateError('Wrong friend');
    }
    final name = await lab.friendName(peer);
    final album = tx ? '' : await lab.giftAlbumTitle();
    if (!mounted || token != generation) throw StateError('Interrupted');
    var nickname = '';
    final prompt = _prompt = DialogRoute<bool>(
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
            if (info != null) ...[
              const SizedBox(height: 12),
              _GiftTicket(info: info),
            ],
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
              tx
                  ? info == null
                        ? tr(
                            'ส่งคำยืนยันให้เพื่อนคนเดิมเพื่อจบรายการค้าง',
                            'Finish this pending handoff with the same friend.',
                          )
                        : tr(
                            'เมื่อเพื่อนบันทึกสำเร็จ ใบนี้จะถูกนำออกจากคลังของคุณถาวร',
                            'Once your friend saves this print, it leaves your library permanently.',
                          )
                  : tr(
                      'เมื่อยืนยันครบทั้งสองฝ่าย รูปจะอยู่ในอัลบั้ม “$album”',
                      'Once both sides confirm, find this print in “$album”.',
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
              tx
                  ? info == null
                        ? tr('ยืนยันรายการ', 'Confirm')
                        : tr('มอบใบนี้', 'Give this print')
                  : tr('รับใบนี้', 'Accept print'),
            ),
          ),
        ],
      ),
    );
    final expiry = Timer(const Duration(seconds: 95), () {
      if (_prompt == prompt) _dismissPrompt();
    });
    final ok = await Navigator.of(context).push(prompt);
    expiry.cancel();
    if (_prompt == prompt) _prompt = null;
    if (ok == null || !mounted || token != generation) {
      throw StateError('Interrupted');
    }
    if (!ok) return false;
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
    if (!mounted || token != generation) throw StateError('Interrupted');
    return true;
  }

  Future<void> start({Delivery? resume}) async {
    if (active || (sending && resume == null && !canStartGift)) return;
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

    Future<bool> confirm(String peer, String code, [GiftInfo? info]) async {
      if (!mounted || token != generation) throw StateError('Interrupted');
      return verify(peer, code, info);
    }

    void error() {
      if (!mounted || token != generation) return;
      generation++;
      _dismissPrompt();
      report(
        tr(
          'เชื่อมต่อไม่สำเร็จหรือการส่งขาดช่วง ตรวจ Bluetooth และสิทธิ์อุปกรณ์ใกล้เคียง จากนั้นเปิดแท็บรับรูปทั้งคู่ หากมีรายการค้าง ให้ส่งต่อกับเครื่องเดิม',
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
          confirm,
          update,
          onOffer: confirm,
        ).send(item: widget.item, resume: resume);
        if (!mounted || token != generation) return;
        setState(() => finished = true);
        await link.close();
      } else {
        final inbox = PrintReceiver(lab, confirm, update, onOffer: confirm);
        final listener = receiver = BluetoothReceiver(
          inbox.handle,
          (n) {
            if (inbox.size > 0 &&
                inbox.phase == 'accept' &&
                (n % 32768 < 520)) {
              update(
                tr('กำลังรับภาพ', 'Receiving print'),
                (n / inbox.size).clamp(0, 1),
              );
            }
          },
          error,
          isTerminal: () =>
              inbox.phase == 'received' ||
              inbox.phase == 'declined' ||
              inbox.phase == 'noSpace',
        );
        await listener.start();
        if (inbox.phase != null) return;
        update(
          tr(
            'พร้อมรับรูป · ให้เพื่อนกดส่งหรือส่งต่อตอนนี้',
            'Ready · Your friend can send or resume now',
          ),
          null,
        );
      }
    } on StateError catch (e) {
      if (e.message == 'Parcel too large') {
        update(
          tr(
            'รูปใหญ่เกินส่งผ่าน Bluetooth รูปยังอยู่ในคลัง',
            'Too large for Bluetooth. Your print is still in your library.',
          ),
          null,
        );
      } else if (e.message == 'Wrong friend') {
        update(
          tr(
            'เครื่องที่พบไม่ตรงกับเพื่อนที่เลือก กรุณาให้เพื่อนคนเดิมเปิดรับรูปอีกครั้ง',
            'Different friend detected. Ask the original friend to start receiving again.',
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
    _dismissPrompt();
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

  Widget _preview() => Column(
    children: [
      DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xfffff9ed),
          boxShadow: [
            BoxShadow(
              color: Color(0x3027160b),
              blurRadius: 12,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 16),
          child: SizedBox(
            height: 155,
            width: 230,
            child: back
                ? PrintBack(note: widget.print!.note, design: widget.design!)
                : FutureBuilder<Uint8List>(
                    future: preview,
                    builder: (_, snap) {
                      if (snap.hasError) {
                        return Center(
                          child: Text(
                            tr('เปิดรูปไม่ได้', 'Preview unavailable'),
                          ),
                        );
                      }
                      if (!snap.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return Image.memory(
                        snap.requireData,
                        fit: BoxFit.contain,
                        cacheWidth: 500,
                        semanticLabel: tr('รูปที่จะมอบ', 'Print to give'),
                      );
                    },
                  ),
          ),
        ),
      ),
      if (widget.print != null && widget.design != null)
        TextButton.icon(
          icon: const Icon(Icons.flip),
          onPressed: () => setState(() => back = !back),
          label: Text(
            back
                ? tr('ดูด้านหน้า', 'View front')
                : tr('ตรวจด้านหลัง', 'Check the back'),
          ),
        ),
    ],
  );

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
          constraints: const BoxConstraints(maxWidth: 980),
          child: StudioPanels(
            summary: [
              if (!active && sending)
                _preview()
              else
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
              if (!active && !canStartGift)
                Text(
                  tr(
                    'พักการมอบรูปใหม่ชั่วคราว ผู้รับยังเปิดรับรายการค้างได้ ผู้ส่งเลือกส่งต่อกับเพื่อนคนเดิมในแท็บรับรูป',
                    'New gifts are paused. To finish pending transfers, open Receive on both devices. The recipient starts receiving and the sender taps Resume.',
                  ),
                )
              else if (!active)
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
            ],
            actions: [
              if (!active && !sending)
                FutureBuilder<String>(
                  future: destination,
                  builder: (_, snap) => snap.hasData
                      ? ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.photo_album_outlined),
                          title: Text(snap.requireData),
                          subtitle: Text(
                            tr('อัลบั้มปลายทาง', 'Your receiving album'),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              if (!active && sending && canStartGift)
                Text(
                  tr(
                    'มอบรูปพร้อมข้อความและลายมือ ถ้าเป็นใบสุดท้าย รูปจะหายจากอัลบั้ม เนกาทีฟที่เก็บไว้ยังอยู่ หากอยากเก็บใบนี้ ให้กลับไปเลือก “แชร์สำเนา”',
                    'This print will move to your friend. If it is your last copy, the photo will disappear from your album. Notes and handwriting travel with it. You keep your negatives. To keep this print too, go back and choose “Share a copy”.',
                  ),
                  style: TextStyle(color: Color(0xff94331b)),
                ),
              const SizedBox(height: 18),
              if (active) ...[
                if (receiver != null && fraction == 1)
                  Text(
                    tr(
                      'รอให้ฝั่งผู้ส่งยืนยันว่าเสร็จแล้วก่อนปิดการเชื่อมต่อ',
                      'Wait for the sender to confirm completion before disconnecting.',
                    ),
                  ),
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
                        if (sending && canStartGift && waiting.isEmpty)
                          FutureBuilder<Map<String, String>>(
                            future: contacts,
                            builder: (context, snapshot) {
                              final names = snapshot.data;
                              if (names == null || names.isEmpty) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: StudioChoice(
                                  leading: const Icon(Icons.person_outline),
                                  title:
                                      names[selected] ??
                                      tr(
                                        'ค้นหาเพื่อนใกล้ตัว',
                                        'Find a nearby friend',
                                      ),
                                  detail: tr('ผู้รับ', 'Recipient'),
                                  trailing: const Icon(Icons.unfold_more),
                                  onTap: () async {
                                    final next = await studioSheet<String>(
                                      context,
                                      title: tr('ผู้รับ', 'Recipient'),
                                      icon: Icons.contacts_outlined,
                                      content: (sheet) => [
                                        for (final entry in {
                                          '': tr(
                                            'ค้นหาเพื่อนใกล้ตัว',
                                            'Find a nearby friend',
                                          ),
                                          ...names,
                                        }.entries)
                                          StudioChoice(
                                            leading: Icon(
                                              entry.key.isEmpty
                                                  ? Icons.bluetooth_searching
                                                  : Icons.person_outline,
                                            ),
                                            title: entry.value,
                                            selected: selected == entry.key,
                                            onTap: () =>
                                                Navigator.pop(sheet, entry.key),
                                          ),
                                      ],
                                    );
                                    if (mounted && next != null) {
                                      setState(() => selected = next);
                                    }
                                  },
                                ),
                              );
                            },
                          ),
                        if (!sending || (canStartGift && waiting.isEmpty))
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
                                  '${s.data ?? tr('เพื่อน', 'Friend')} · ${giftReference(d.id)}',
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

class _GiftTicket extends StatelessWidget {
  const _GiftTicket({required this.info});
  final GiftInfo info;

  @override
  Widget build(BuildContext context) {
    final attachments = [
      if (info.hasNote) tr('ข้อความ', 'Note'),
      if (info.hasInk) tr('ลายมือ', 'Handwriting'),
    ];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xfff7e8c9),
        border: Border.all(color: const Color(0xffaf916c)),
        borderRadius: BorderRadius.circular(5),
      ),
      child: DefaultTextStyle(
        style: const TextStyle(color: Color(0xff493423), fontSize: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr('ใบอัด  ·  ${info.reference}', 'PRINT  ·  ${info.reference}'),
              style: const TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(color: Color(0xffaf916c)),
            if (info.ordinal == 0)
              Text(
                tr(
                  'รูปหนึ่งใบ อาจมีข้อความและลายมือ',
                  'One print, possibly with a note and handwriting',
                ),
              )
            else ...[
              Text(tr('เฟรมที่ ${info.ordinal}', 'Frame ${info.ordinal}')),
              Text(
                attachments.isEmpty
                    ? tr('ด้านหลังว่าง', 'Blank back')
                    : attachments.join(' · '),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
