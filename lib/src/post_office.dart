import 'dart:convert';
import 'dart:typed_data';

import 'bluetooth_link.dart';
import 'lab.dart';

typedef VerifyPeer = Future<bool> Function(String peer, String code);
typedef Report = void Function(String status, double? fraction);

/// Messages 1..3 are sender-only. Responses use a separate authenticated
/// type and must match both the transaction and the entire parcel digest.
class PrintSender {
  PrintSender(this.lab, this.link, this.verify, this.report);
  final LocalLab lab;
  final TransferTransport link;
  final VerifyPeer verify;
  final Report report;

  Future<void> send({String? item, Delivery? resume}) async {
    final session = await PairSession.create(lab);
    final hello = await link.request(session.hello, (_) {});
    await session.bind(hello, sender: true);
    if (resume != null && resume.peer != session.peer) {
      throw StateError('Wrong friend');
    }
    if (!await verify(session.peer, session.code)) {
      report('ยกเลิกแล้ว ไม่มีการส่งรูป', null);
      return;
    }
    final offer = resume == null ? await lab.offer(item!, session.peer) : null;
    final d = resume ?? offer!.delivery;
    final data =
        offer?.data ??
        (d.phase == 'sending' ? await lab.resend(d) : Uint8List(0));
    Future<String> request(int type, List<int> content) async {
      final reply = await link.request(await session.seal(type, content), (f) {
        if (type == 2) report(f == 1 ? 'รอเพื่อนบันทึกรูป' : 'กำลังส่งรูป', f);
      });
      final response =
          jsonDecode(utf8.decode(await session.open(type + 10, reply))) as List;
      if (response[0] != d.id || response[1] != d.digest) {
        throw StateError('Receipt mismatch');
      }
      return response[2] as String;
    }

    report('รอเพื่อนยืนยัน', null);
    var status = await request(
      1,
      utf8.encode(jsonEncode([d.id, d.digest, data.length])),
    );
    if (status == 'declined') {
      await lab.confirmRejection(d);
      report('เพื่อนไม่ได้รับรูป รูปยังอยู่ที่เดิม', null);
      return;
    }
    if (status == 'accept') {
      if (d.phase != 'sending') throw StateError('Missing receipt');
      if (resume == null) await lab.lockOffer(d);
      status = await request(2, data);
    }
    if (status != 'held' && status != 'received') {
      throw StateError('No acknowledgement');
    }
    // Only a durable receipt from the intended device may retire this print.
    await lab.acknowledge(d.id, d.peer, d.digest);
    report('เพื่อนบันทึกแล้ว กำลังยืนยันการย้าย', null);
    if (await request(3, utf8.encode(d.id)) != 'received') {
      throw StateError('Not released');
    }
    await lab.finishSend(d);
    report('ส่งสำเร็จ · รูปใบนี้ย้ายไปอยู่กับเพื่อนแล้ว', 1);
  }
}

class PrintReceiver {
  PrintReceiver(this.lab, this.verify, this.report);
  final LocalLab lab;
  final VerifyPeer verify;
  final Report report;
  PairSession? _session;
  String? id, digest, phase;
  int size = 0;

  Future<Uint8List> handle(Uint8List packet) async {
    if (_session == null) {
      final pair = await PairSession.create(lab);
      await pair.bind(packet, sender: false);
      _session = pair;
      report('รอผู้ส่ง · รหัส ${pair.code}', null);
      return pair.hello;
    }
    final pair = _session!;
    final type = packet.first;
    final body = await pair.open(type, packet);
    if (type == 1 && phase == null) {
      final m = jsonDecode(utf8.decode(body)) as List;
      id = m[0] as String;
      digest = m[1] as String;
      size = m[2] as int;
      phase = await lab.incomingStatus(id!, pair.peer, digest!, size);
      if (phase == 'new') {
        if (size < 5) throw StateError('Missing data');
        if (await verify(pair.peer, pair.code)) {
          phase = 'accept';
          report('รอรับภาพจากเพื่อน', 0);
        } else {
          await lab.rejectIncoming(id!, pair.peer, digest!);
          phase = 'declined';
          report('ปฏิเสธแล้ว', null);
        }
      }
    } else if (type == 2 && phase == 'accept' && size == body.length) {
      await lab.holdIncoming(id!, pair.peer, digest!, body);
      phase = 'held';
      report('บันทึกรูปแล้ว รอผู้ส่งยืนยัน', null);
    } else if (type == 3 &&
        (phase == 'held' || phase == 'received') &&
        utf8.decode(body) == id) {
      await lab.releaseIncoming(id!, pair.peer, digest!);
      phase = 'received';
      report('ได้รับรูปแล้ว · ดูในอัลบั้มจากเพื่อน', 1);
    } else {
      throw StateError('Unexpected record');
    }
    return pair.seal(type + 10, utf8.encode(jsonEncode([id, digest, phase])));
  }
}
