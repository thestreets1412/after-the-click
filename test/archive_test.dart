import 'dart:io';
import 'dart:typed_data';

import 'package:after_the_click/src/archive.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory root;
  late File source;
  late File archive;
  late File restored;
  const password = 'แสงเย็นริมทะเล 2026';
  setUp(() async {
    root = await Directory.systemTemp.createTemp('archive-test-');
    source = File('${root.path}/source');
    archive = File('${root.path}/backup');
    restored = File('${root.path}/restored');
  });
  tearDown(() => root.delete(recursive: true));

  test(
    'round trip across multiple read buffers preserves every byte',
    () async {
      final bytes = Uint8List(180001);
      bytes.fillRange(10000, 90000, 123);
      await source.writeAsBytes(bytes);
      await encryptArchive(source, archive, password);
      await decryptArchive(archive, restored, password);
      expect(await restored.readAsBytes(), bytes);
      await expectLater(
        decryptArchive(archive, restored, password),
        throwsA(isA<FileSystemException>()),
      );
      expect(await restored.readAsBytes(), bytes);
    },
  );

  test(
    'wrong password and truncated or reordered input leave no output',
    () async {
      final bytes = Uint8List(160000);
      bytes.fillRange(80000, bytes.length, 22);
      await source.writeAsBytes(bytes);
      await encryptArchive(source, archive, password);
      final saved = await archive.readAsBytes();
      Future<void> reject(String pass) async {
        await expectLater(
          decryptArchive(archive, restored, pass),
          throwsA(isA<SecretBoxAuthenticationError>()),
        );
        expect(await restored.exists(), isFalse);
      }

      await reject('another password');
      await archive.writeAsBytes(saved.sublist(0, saved.length - 1));
      await reject(password);
      await archive.writeAsBytes([
        ...saved.take(1024),
        ...saved.getRange(66560, 132096),
        ...saved.getRange(1024, 66560),
        ...saved.skip(132096),
      ]);
      await reject(password);
    },
  );
}
