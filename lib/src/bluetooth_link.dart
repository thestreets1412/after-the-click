import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:bluetooth_low_energy/bluetooth_low_energy.dart';
import 'package:cryptography/cryptography.dart';
import 'package:synchronized/synchronized.dart';

import 'lab.dart';

final _service = UUID.fromString('213e051c-3089-465c-80f6-74e60254b3f4');
final _pipe = UUID.fromString('213e051c-3089-465c-80f6-74e60254b3f5');

/// The transport only carries framed ciphertext and a public handshake.
/// A new salt on both ends makes an old receipt invalid on a new connection.
class PairSession {
  final SimpleKeyPair _pair;
  final Uint8List hello;
  late final SecretKey _key;
  late final String peer, code;
  final _cipher = Chacha20.poly1305Aead();
  PairSession._(this._pair, this.hello);
  static Future<PairSession> create(LocalLab lab) async {
    final pair = await X25519().newKeyPairFromSeed(
      base64Decode(await lab.identitySeed()),
    );
    final rng = Random.secure();
    return PairSession._(
      pair,
      Uint8List.fromList([
        ...(await pair.extractPublicKey()).bytes,
        for (int i = 0; i < 16; i++) rng.nextInt(256),
      ]),
    );
  }

  Future<void> bind(Uint8List remote, {required bool sender}) async {
    if (remote.length != 48) throw const FormatException();
    final key = SimplePublicKey(
      remote.sublist(0, 32),
      type: KeyPairType.x25519,
    );
    peer = base64Encode(key.bytes);
    if (peer == base64Encode(hello.sublist(0, 32))) {
      throw StateError('Same identity');
    }
    final secret = await X25519().sharedSecretKey(
      keyPair: _pair,
      remotePublicKey: key,
    );
    if ((await secret.extractBytes()).every((b) => b == 0)) {
      throw const FormatException();
    }
    final salt = sender ? [...hello, ...remote] : [...remote, ...hello];
    _key = await Hkdf(hmac: Hmac.sha256(), outputLength: 32).deriveKey(
      secretKey: secret,
      nonce: salt,
      info: utf8.encode('ATC-print-v1'),
    );
    final proof = await Hmac.sha256().calculateMac(
      utf8.encode('pair'),
      secretKey: _key,
    );
    code =
        (ByteData.sublistView(Uint8List.fromList(proof.bytes)).getUint32(0) %
                1000000)
            .toString()
            .padLeft(6, '0');
  }

  Future<Uint8List> seal(int type, List<int> bytes) async {
    final box = await _cipher.encrypt(bytes, secretKey: _key, aad: [type]);
    return Uint8List.fromList([type, ...box.concatenation()]);
  }

  Future<Uint8List> open(int type, Uint8List packet) async {
    if (packet.length < 29 || packet.first != type) {
      throw const FormatException();
    }
    final box = SecretBox.fromConcatenation(
      Uint8List.sublistView(packet, 1),
      nonceLength: 12,
      macLength: 16,
    );
    return Uint8List.fromList(
      await _cipher.decrypt(box, secretKey: _key, aad: [type]),
    );
  }
}

abstract interface class TransferTransport {
  Future<Uint8List> request(Uint8List packet, void Function(double) progress);
  Future<void> close();
}

Future<void> _ready(BluetoothLowEnergyManager manager) async {
  if (Platform.isAndroid) await manager.authorize();
  for (
    int i = 0;
    i < 25 && manager.state != BluetoothLowEnergyState.poweredOn;
    i++
  ) {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }
  if (manager.state != BluetoothLowEnergyState.poweredOn) {
    throw StateError('Bluetooth unavailable');
  }
}

class BluetoothSender implements TransferTransport {
  final manager = CentralManager();
  Peripheral? device;
  late GATTCharacteristic characteristic;
  bool closed = false;
  int limit = 20;
  static final _discovery = Lock();
  final _cancel = Completer<void>();
  Future<void>? _closing;
  Future<void> connect() async {
    await _ready(manager);
    if (closed) throw StateError('Closed');
    await _discovery.synchronized(() async {
      if (closed) throw StateError('Closed');
      final found = Completer<Peripheral>();
      final sub = manager.discovered.listen((e) {
        if (!closed && !found.isCompleted) found.complete(e.peripheral);
      });
      try {
        await manager
            .startDiscovery(serviceUUIDs: [_service])
            .timeout(const Duration(seconds: 8));
        device = await Future.any<Peripheral?>([
          found.future,
          _cancel.future.then<Peripheral?>((_) => null),
        ]).timeout(const Duration(seconds: 25));
      } finally {
        await sub.cancel();
        await manager.stopDiscovery().timeout(const Duration(seconds: 5));
      }
    });
    if (closed) throw StateError('Closed');
    final p = device!;
    await manager.connect(p).timeout(const Duration(seconds: 18));
    if (closed) throw StateError('Closed');
    if (Platform.isAndroid) {
      try {
        await manager
            .requestMTU(p, mtu: 517)
            .timeout(const Duration(seconds: 4));
      } catch (_) {}
    }
    if (closed) throw StateError('Closed');
    final services = await manager
        .discoverGATT(p)
        .timeout(const Duration(seconds: 15));
    if (closed) throw StateError('Closed');
    characteristic = services
        .firstWhere((s) => s.uuid == _service)
        .characteristics
        .firstWhere((c) => c.uuid == _pipe);
    limit = min(
      512,
      await manager
          .getMaximumWriteLength(
            p,
            type: GATTCharacteristicWriteType.withResponse,
          )
          .timeout(const Duration(seconds: 5)),
    );
    if (closed) throw StateError('Closed');
    if (limit < 8) throw StateError('MTU');
  }

  @override
  Future<Uint8List> request(
    Uint8List packet,
    void Function(double) progress,
  ) async {
    final p = device!;
    // Ordered GATT writes with response. A final flag closes each record.
    for (int i = 0; i < packet.length;) {
      if (closed) throw StateError('Closed');
      final end = min(packet.length, i + limit - 1);
      final chunk = Uint8List(end - i + 1)..[0] = end == packet.length ? 1 : 0;
      chunk.setRange(1, chunk.length, packet, i);
      await manager
          .writeCharacteristic(
            p,
            characteristic,
            value: chunk,
            type: GATTCharacteristicWriteType.withResponse,
          )
          .timeout(const Duration(seconds: 15));
      if (closed) throw StateError('Closed');
      i = end;
      if (i % ((limit - 1) * 32) == 0 || i == packet.length) {
        progress(i / packet.length);
      }
    }
    for (var i = 0; i < 300 && !closed; i++) {
      final response = await manager
          .readCharacteristic(p, characteristic)
          .timeout(const Duration(seconds: 10));
      if (closed) throw StateError('Closed');
      if (response.length > 1) return response;
      if (response.isNotEmpty && response.first == 255) {
        throw StateError('Peer error');
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    throw StateError('Peer unavailable');
  }

  @override
  Future<void> close() => _closing ??= _shutdown();
  Future<void> _shutdown() async {
    closed = true;
    _cancel.complete();
    // Only the discovery owner stops the shared scan, even when cancelled.
    if (device != null) {
      try {
        await manager.disconnect(device!).timeout(const Duration(seconds: 5));
      } catch (_) {}
    }
  }
}

/// One peer and one ordered record at a time. Once interrupted the next
/// connection must negotiate a new session, never append to stale bytes.
class BluetoothInbox {
  BluetoothInbox(this.failed, {this.isTerminal});
  final void Function() failed;
  final bool Function()? isTerminal;
  final _buffer = BytesBuilder();
  Timer? _timer;
  Object? _peer;
  bool _busy = false;
  bool _closed = false;
  Uint8List _response = Uint8List(1);
  int get length => _buffer.length;

  void _watch(Duration delay) {
    _timer?.cancel();
    _timer = Timer(delay, interrupt);
  }

  bool append(Object peer, Uint8List chunk, int offset) {
    if (_closed ||
        _busy ||
        (_peer != null && peer != _peer) ||
        offset != 0 ||
        chunk.length < 2 ||
        chunk.first > 1 ||
        _buffer.length + chunk.length - 1 > maxParcel + 64) {
      return false;
    }
    _peer = peer;
    _response = Uint8List(1);
    _buffer.add(Uint8List.sublistView(chunk, 1));
    _busy = chunk.first == 1;
    _watch(_busy ? const Duration(seconds: 120) : const Duration(seconds: 30));
    return true;
  }

  Future<void> process(Future<Uint8List> Function(Uint8List) handle) async {
    if (_closed || !_busy || _buffer.isEmpty) return;
    final reply = await handle(_buffer.takeBytes());
    if (_closed) return;
    _response = reply;
    _busy = false;
    _timer?.cancel();
    if (isTerminal?.call() != true) _watch(const Duration(seconds: 120));
  }

  Uint8List? read(Object peer, int offset) {
    if (_peer != peer || offset < 0 || offset > _response.length) return null;
    return _response.sublist(offset);
  }

  void disconnected(Object peer) {
    if (_peer == peer) interrupt();
  }

  void interrupt() {
    if (_closed) return;
    close();
    if (isTerminal?.call() != true) failed();
  }

  void close() {
    _closed = true;
    _timer?.cancel();
    _buffer.clear();
    _response = Uint8List.fromList([255]);
  }
}

class BluetoothReceiver {
  final manager = PeripheralManager();
  final Future<Uint8List> Function(Uint8List) handle;
  final void Function(int) progress;
  final void Function() failed;
  BluetoothReceiver(
    this.handle,
    this.progress,
    this.failed, {
    bool Function()? isTerminal,
  }) : _inbox = BluetoothInbox(failed, isTerminal: isTerminal);
  final BluetoothInbox _inbox;
  final _subs = <StreamSubscription>[];
  static final _lifecycle = Lock();
  bool closed = false;
  Future<void>? _closing;

  Future<void> start() async {
    await _ready(manager);
    if (closed) return;
    final pipe = GATTCharacteristic.mutable(
      uuid: _pipe,
      properties: [
        GATTCharacteristicProperty.write,
        GATTCharacteristicProperty.read,
      ],
      permissions: [
        GATTCharacteristicPermission.write,
        GATTCharacteristicPermission.read,
      ],
      descriptors: [],
    );
    await _lifecycle.synchronized(() async {
      if (closed) return;
      await manager.removeAllServices().timeout(const Duration(seconds: 5));
      if (closed) return;
      await manager
          .addService(
            GATTService(
              uuid: _service,
              isPrimary: true,
              includedServices: [],
              characteristics: [pipe],
            ),
          )
          .timeout(const Duration(seconds: 8));
      if (closed) return;
      if (Platform.isAndroid) {
        _subs.add(
          manager.connectionStateChanged.listen((e) {
            if (e.state == ConnectionState.disconnected) {
              _inbox.disconnected(e.central.uuid);
            }
          }),
        );
      }
      _subs.add(
        manager.characteristicReadRequested.listen((e) async {
          if (closed || e.characteristic.uuid != _pipe) return;
          final value = _inbox.read(e.central.uuid, e.request.offset);
          if (value == null) {
            try {
              await manager.respondReadRequestWithError(
                e.request,
                error: GATTError.readNotPermitted,
              );
            } catch (_) {}
            return;
          }
          try {
            await manager.respondReadRequestWithValue(e.request, value: value);
          } catch (_) {
            _inbox.interrupt();
          }
        }),
      );
      _subs.add(
        manager.characteristicWriteRequested.listen((e) async {
          if (closed || e.characteristic.uuid != _pipe) return;
          final v = e.request.value;
          if (!_inbox.append(e.central.uuid, v, e.request.offset)) {
            try {
              await manager.respondWriteRequestWithError(
                e.request,
                error: GATTError.requestNotSupported,
              );
            } catch (_) {}
            return;
          }
          try {
            progress(_inbox.length);
            await manager.respondWriteRequest(e.request);
            if (v.first == 1) await _inbox.process(handle);
          } catch (_) {
            _inbox.interrupt();
          }
        }),
      );
      await manager
          .startAdvertising(Advertisement(serviceUUIDs: [_service]))
          .timeout(const Duration(seconds: 8));
    });
  }

  Future<void> close() => _closing ??= _shutdown();
  Future<void> _shutdown() async {
    closed = true;
    _inbox.close();
    await _lifecycle.synchronized(() async {
      for (final sub in _subs) {
        await sub.cancel();
      }
      try {
        await manager.stopAdvertising().timeout(const Duration(seconds: 5));
      } catch (_) {}
      try {
        await manager.removeAllServices().timeout(const Duration(seconds: 5));
      } catch (_) {}
    });
  }
}
