import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:bluetooth_low_energy/bluetooth_low_energy.dart';
import 'package:cryptography/cryptography.dart';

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
  Future<void> connect() async {
    await _ready(manager);
    if (closed) throw StateError('Closed');
    final found = Completer<Peripheral>();
    final sub = manager.discovered.listen((e) {
      if (!found.isCompleted) found.complete(e.peripheral);
    });
    try {
      await manager.startDiscovery(serviceUUIDs: [_service]);
      device = await found.future.timeout(const Duration(seconds: 25));
    } finally {
      await sub.cancel();
      await manager.stopDiscovery();
    }
    if (closed) throw StateError('Closed');
    final p = device!;
    await manager.connect(p).timeout(const Duration(seconds: 18));
    if (Platform.isAndroid) {
      try {
        await manager
            .requestMTU(p, mtu: 517)
            .timeout(const Duration(seconds: 4));
      } catch (_) {}
    }
    final services = await manager.discoverGATT(p);
    characteristic = services
        .firstWhere((s) => s.uuid == _service)
        .characteristics
        .firstWhere((c) => c.uuid == _pipe);
    limit = min(
      512,
      await manager.getMaximumWriteLength(
        p,
        type: GATTCharacteristicWriteType.withResponse,
      ),
    );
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
      i = end;
      if (i % ((limit - 1) * 32) == 0 || i == packet.length) {
        progress(i / packet.length);
      }
    }
    for (var i = 0; i < 300 && !closed; i++) {
      final response = await manager
          .readCharacteristic(p, characteristic)
          .timeout(const Duration(seconds: 10));
      if (response.length > 1) return response;
      if (response.isNotEmpty && response.first == 255) {
        throw StateError('Peer error');
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    throw StateError('Peer unavailable');
  }

  @override
  Future<void> close() async {
    closed = true;
    try {
      await manager.stopDiscovery();
    } catch (_) {}
    if (device != null) {
      try {
        await manager.disconnect(device!);
      } catch (_) {}
    }
  }
}

class BluetoothReceiver {
  final manager = PeripheralManager();
  final Future<Uint8List> Function(Uint8List) handle;
  final void Function(int) progress;
  final void Function() failed;
  BluetoothReceiver(this.handle, this.progress, this.failed);
  final _buffer = BytesBuilder(copy: false);
  final _subs = <StreamSubscription>[];
  Central? _client;
  Uint8List _response = Uint8List(1);
  bool _busy = false, closed = false;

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
    await manager.removeAllServices();
    await manager.addService(
      GATTService(
        uuid: _service,
        isPrimary: true,
        includedServices: [],
        characteristics: [pipe],
      ),
    );
    _subs.add(
      manager.characteristicReadRequested.listen((e) async {
        try {
          final offset = e.request.offset;
          if (e.central.uuid != _client?.uuid || offset > _response.length) {
            await manager.respondReadRequestWithError(
              e.request,
              error: GATTError.readNotPermitted,
            );
            return;
          }
          await manager.respondReadRequestWithValue(
            e.request,
            value: _response.sublist(offset),
          );
        } catch (_) {
          failed();
        }
      }),
    );
    _subs.add(
      manager.characteristicWriteRequested.listen((e) async {
        try {
          final v = e.request.value;
          _client ??= e.central;
          if (_client!.uuid != e.central.uuid ||
              _busy ||
              v.length < 2 ||
              v.first > 1 ||
              _buffer.length + v.length > maxParcel + 64) {
            await manager.respondWriteRequestWithError(
              e.request,
              error: GATTError.requestNotSupported,
            );
            return;
          }
          _response = Uint8List(1);
          _buffer.add(Uint8List.sublistView(v, 1));
          progress(_buffer.length);
          _busy = v.first == 1;
          await manager.respondWriteRequest(e.request);
          if (v.first == 1) {
            _response = await handle(_buffer.takeBytes());
            _busy = false;
          }
        } catch (_) {
          _response = Uint8List.fromList([255]);
          _busy = false;
          failed();
        }
      }),
    );
    if (!closed) {
      await manager.startAdvertising(Advertisement(serviceUUIDs: [_service]));
    }
  }

  Future<void> close() async {
    closed = true;
    for (final sub in _subs) {
      await sub.cancel();
    }
    try {
      await manager.stopAdvertising();
    } catch (_) {}
    try {
      await manager.removeAllServices();
    } catch (_) {}
  }
}
