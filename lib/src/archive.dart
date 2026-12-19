import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

// Version 1: magic, random salt, nonce, ciphertext, authentication tag.
// The version fixes all KDF parameters, so the file cannot set resource limits.
const _magic = 'ATC1';
const _saltLength = 16;

/// Both paths must be private staging files. Only publish a completed output.
Future<void> encryptArchive(File input, File output, String password) =>
    Isolate.run(() => _process(input, output, password, decrypt: false));

/// Only read [output] after this completes: stream authentication finishes at EOF.
Future<void> decryptArchive(File input, File output, String password) =>
    Isolate.run(() => _process(input, output, password, decrypt: true));

Future<void> _process(
  File input,
  File output,
  String password, {
  required bool decrypt,
}) async {
  if (password.isEmpty) throw ArgumentError('A backup password is required');
  final cipher = Chacha20.poly1305Aead();
  final headerSize = _magic.length + _saltLength + cipher.nonceLength;
  final tagSize = cipher.macAlgorithm.macLength;
  final size = await input.length();
  final payloadSize = decrypt ? size - headerSize - tagSize : size;
  // RFC 8439 section 2.8, maximum bytes for a single invocation.
  if (payloadSize < 0 || payloadSize > 0xffffffff * 64) {
    throw const FormatException('Invalid archive length');
  }

  late final Uint8List header;
  late Mac tag;
  if (decrypt) {
    final source = await input.open();
    try {
      header = await source.read(headerSize);
      if (header.length != headerSize ||
          String.fromCharCodes(header, 0, _magic.length) != _magic) {
        throw const FormatException('Unknown archive version');
      }
      await source.setPosition(size - tagSize);
      tag = Mac(await source.read(tagSize));
    } finally {
      await source.close();
    }
  } else {
    final random = Random.secure();
    header = Uint8List.fromList([
      ...ascii.encode(_magic),
      for (var i = 0; i < _saltLength; i++) random.nextInt(256),
      ...cipher.newNonce(),
    ]);
  }
  final saltEnd = _magic.length + _saltLength;
  final nonce = header.sublist(saltEnd);
  final key =
      await Argon2id(
        memory: 19 * 1024,
        iterations: 2,
        parallelism: 1,
        hashLength: cipher.secretKeyLength,
      ).deriveKey(
        secretKey: SecretKey(utf8.encode(password)),
        nonce: header.sublist(_magic.length, saltEnd),
      );

  await output.create(exclusive: true);
  try {
    final target = await output.open(mode: FileMode.write);
    try {
      if (!decrypt) await target.writeFrom(header);
      final stream = decrypt
          ? cipher.decryptStream(
              input.openRead(headerSize, size - tagSize),
              secretKey: key,
              nonce: nonce,
              aad: header,
              mac: tag,
            )
          : cipher.encryptStream(
              input.openRead(0, size),
              secretKey: key,
              nonce: nonce,
              aad: header,
              onMac: (mac) => tag = mac,
            );
      await for (final bytes in stream) {
        await target.writeFrom(bytes);
      }
      if (!decrypt) await target.writeFrom(tag.bytes);
      final expected = decrypt ? payloadSize : size + headerSize + tagSize;
      if (await target.position() != expected) {
        throw const FormatException('Incomplete archive');
      }
      await target.flush();
    } finally {
      await target.close();
    }
  } catch (_) {
    await output.delete();
    rethrow;
  }
}
