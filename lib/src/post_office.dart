import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kDebugMode;

import 'language.dart';
import 'bluetooth_link.dart';
import 'lab.dart';
import 'domain.dart';

// Keep existing receipts recoverable on all builds. New gifts await B01.
bool get canStartGift => kDebugMode;

// Keep this stable across reconnections, even for two identical reprints.
String giftReference(String transferId) =>
    transferId.substring(0, 6).toUpperCase();

typedef GiftInfo = ({int ordinal, bool hasNote, bool hasInk, String reference});
typedef VerifyGift = Future<bool> Function(
  String peer,
  String code,
  GiftInfo info,
);

typedef VerifyPeer = Future<bool> Function(String peer, String code);
typedef Report = void Function(String status, double? fraction);

/// Messages 1..3 are sender-only. Responses use a separate authenticated
/// type and must match both the transaction and the entire parcel digest.
class PrintSender {
  PrintSender(
    this.lab,
    this.link,
    this.verify,
    this.report, {
    this.onOffer,
    this.pauseNew = false,
  });
  final bool pauseNew;
  final VerifyGift? onOffer;
  final LocalLab lab;
  final TransferTransport link;
  final VerifyPeer verify;
  final Report report;

  Future<void> send({String? item, Delivery? resume}) async {
    if (resume == null && (pauseNew || !canStartGift)) {
      throw StateError('Gifts paused');
    }
    final session = await PairSession.create(lab);
    final hello = await link.request(session.hello, (_) {});
    await session.bind(hello, sender: true);
    if (resume != null && resume.peer != session.peer) {
      throw StateError('Wrong friend');
    }
    final offer = resume == null ? await lab.offer(item!, session.peer) : null;
    final d = resume ?? offer!.delivery;
    final data =
        offer?.data ??
        (d.phase == 'sending' ? await lab.resend(d) : Uint8List(0));
    final details = data.isEmpty ? null : await lab.describeGift(d, data);
    final consent = onOffer;
    final confirmed = consent != null && details != null
        ? await consent(session.peer, session.code, (
            ordinal: details.ordinal,
            hasNote: details.hasNote,
            hasInk: details.hasInk,
            reference: giftReference(d.id),
          ))
        : await verify(session.peer, session.code);
    if (!confirmed) {
      report(
        resume == null
            ? tr(
                'ยกเลิกแล้ว ไม่มีการส่งรูป',
                'Cancelled. Your print is still here.',
              )
            : tr(
                'ยังมีรายการค้าง กลับมาเชื่อมต่อกับเพื่อนคนเดิม',
                'Still pending. Reconnect to the same friend.',
              ),
        null,
      );
      return;
    }
    Future<String> request(int type, List<int> content) async {
      final reply = await link.request(await session.seal(type, content), (f) {
        if (type == 2) {
          report(
            f == 1
                ? tr(
                    'รอเพื่อนบันทึกรูป',
                    'Waiting for your friend to save the print',
                  )
                : tr('กำลังส่งรูป', 'Sending print'),
            f,
          );
        }
      });
      final response =
          jsonDecode(utf8.decode(await session.open(type + 10, reply))) as List;
      if (response[0] != d.id || response[1] != d.digest) {
        throw StateError('Receipt mismatch');
      }
      return response[2] as String;
    }

    report(tr('รอเพื่อนยืนยัน', 'Waiting for your friend to confirm'), null);
    var status = await request(
      1,
      utf8.encode(
        jsonEncode([
          d.id,
          d.digest,
          data.length,
          if (details != null) ...[
            details.ordinal,
            details.hasNote,
            details.hasInk,
          ],
        ]),
      ),
    );
    if (status == 'noSpace') {
      report(
        resume == null
            ? tr(
                'เครื่องเพื่อนมีพื้นที่ไม่พอ รูปยังอยู่ที่เดิม',
                'Your friend needs more storage. Your print has not moved.',
              )
            : tr(
                'ให้เพื่อนเพิ่มพื้นที่ว่าง แล้วเชื่อมต่อรายการค้างอีกครั้ง',
                'Ask your friend to free space, then resume this transfer.',
              ),
        null,
      );
      return;
    }
    if (status == 'declined') {
      if (d.phase != 'sending') throw StateError('Missing receipt');
      await lab.confirmRejection(d);
      report(
        tr(
          'เพื่อนไม่ได้รับรูป รูปยังอยู่ที่เดิม',
          'Your friend declined. Your print is still here.',
        ),
        null,
      );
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
    report(
      tr(
        'เพื่อนบันทึกแล้ว กำลังยืนยันการย้าย',
        'Print saved by your friend. Confirming the move…',
      ),
      null,
    );
    if (await request(3, utf8.encode(d.id)) != 'received') {
      throw StateError('Not released');
    }
    await lab.finishSend(d);
    report(
      tr(
        'ส่งสำเร็จ · รูปใบนี้ย้ายไปอยู่กับเพื่อนแล้ว',
        'Delivered · Your friend now has this print',
      ),
      1,
    );
  }
}

class PrintReceiver {
  PrintReceiver(
    this.lab,
    this.verify,
    this.report, {
    this.onOffer,
    this.pauseNew = false,
  });
  final bool pauseNew;
  final VerifyGift? onOffer;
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
      report(
        tr(
          'รอผู้ส่ง · รหัส ${pair.code}',
          'Waiting for sender · Code ${pair.code}',
        ),
        null,
      );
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
      try {
        phase = await lab.incomingStatus(id!, pair.peer, digest!, size);
      } on FileSystemException {
        phase = 'noSpace';
        report(
          tr(
            'พื้นที่ไม่พอรับรูป เพิ่มพื้นที่ว่างแล้วเปิดรับใหม่',
            'Free up storage and start receiving again.',
          ),
          null,
        );
      }
      if (phase == 'new') {
        if (size < 5) throw StateError('Missing data');
        if (m.length != 3 && m.length != 6) throw const FormatException();
        final ordinal = m.length == 3 ? 0 : m[3] as int;
        if (m.length == 6 && (ordinal < 1 || ordinal > Roll.exposures)) {
          throw const FormatException();
        }
        // Original senders only supplied the first three fields.
        final info = (
          ordinal: ordinal,
          hasNote: m.length == 6 && (m[4] as bool),
          hasInk: m.length == 6 && (m[5] as bool),
          reference: giftReference(id!),
        );
        final consent = onOffer;
        if (canStartGift &&
            !pauseNew &&
            await (consent == null
                ? verify(pair.peer, pair.code)
                : consent(pair.peer, pair.code, info))) {
          phase = 'accept';
          report(tr('รอรับภาพจากเพื่อน', 'Waiting for your friend’s print'), 0);
        } else {
          await lab.rejectIncoming(id!, pair.peer, digest!);
          phase = 'declined';
          report(tr('ปฏิเสธแล้ว', 'Declined'), null);
        }
      }
    } else if (type == 2 && phase == 'accept' && size == body.length) {
      await lab.holdIncoming(id!, pair.peer, digest!, body);
      phase = 'held';
      report(
        tr(
          'บันทึกรูปแล้ว รอผู้ส่งยืนยัน',
          'Print saved. Waiting for sender confirmation',
        ),
        null,
      );
    } else if (type == 3 &&
        (phase == 'held' || phase == 'received') &&
        utf8.decode(body) == id) {
      await lab.releaseIncoming(id!, pair.peer, digest!);
      phase = 'received';
      final title = await lab.giftAlbumTitle();
      report(
        tr('ได้รับรูปแล้ว · อัลบั้ม $title', 'Received · Albums → $title'),
        1,
      );
    } else {
      throw StateError('Unexpected record');
    }
    return pair.seal(type + 10, utf8.encode(jsonEncode([id, digest, phase])));
  }
}
