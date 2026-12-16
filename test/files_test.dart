import 'dart:io';
import 'dart:typed_data';

import 'package:after_the_click/src/files.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as path;

void main() {
  const id = '0123456789abcdef0123456789abcdef';
  final corrupt = throwsA(isA<AssetCorrupt>());
  final ioError = throwsA(isA<FileSystemException>());
  late Directory root;
  late AssetFiles files;
  late File staged;
  late File published;
  final sample = img.Image(width: 3, height: 2, numChannels: 4)
    ..setPixelRgba(1, 0, 7, 8, 9, 100);
  final png = AssetFiles.normalize(img.encodePng(sample));
  final digest = AssetFiles.digest(png);

  setUp(() async {
    root = await Directory.systemTemp.createTemp('m1-files-');
    files = AssetFiles(root);
    staged = File(path.join(root.path, 'staging', '$id.part'));
    published = File(path.join(root.path, 'assets', '$id.png'));
  });
  tearDown(() => root.delete(recursive: true));

  test('JPEG orientation is baked once and location is removed', () {
    final source = img.Image(width: 3, height: 2);
    source.exif.imageIfd.orientation = 6;
    source.exif.gpsIfd.setGpsLocation(latitude: 0, longitude: 0);
    final jpeg = img.encodeJpg(source);
    expect(img.decodeJpg(jpeg)!.exif.gpsIfd.hasGPSLatitude, isTrue);
    final decoded = img.decodePng(AssetFiles.normalize(jpeg))!;
    expect((decoded.width, decoded.height), (2, 3));
    expect(decoded.exif.isEmpty, isTrue);
  });

  test(
    'PNG comments are stripped, RGBA values survive and digest is SHA-256',
    () {
      final source = img.Image.from(sample)..textData = {'comment': 'sample'};
      final original = img.encodePng(source);
      expect(
        img.decodePng(original)!.textData,
        containsPair('comment', 'sample'),
      );
      final clean = AssetFiles.normalize(original);
      expect(clean, orderedEquals(png));
      expect(
        img.decodePng(clean)!.toUint8List(),
        orderedEquals(sample.toUint8List()),
      );
      expect(
        AssetFiles.digest(Uint8List(0)),
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
    },
  );

  test('A08 staged bytes stay private until publish, replay is safe', () async {
    await files.stage(id, png);
    expect(await staged.exists(), isTrue);
    await expectLater(files.read(id, png.length, digest), corrupt);
    await files.stage(id, png);
    await AssetFiles(root).publish(id, png.length, digest);
    expect(await staged.exists(), isFalse);
    await AssetFiles(root).publish(id, png.length, digest);
    expect(await files.read(id, png.length, digest), orderedEquals(png));
    await files.discardStage(id);
    expect(await published.exists(), isTrue);
    await files.remove(id);
    await files.remove(id);
    expect(await published.exists(), isFalse);
  });

  test('A09 no stage or final on low-space preflight', () async {
    files = AssetFiles(root, availableBytes: () async => png.length - 1);
    await files.reserve(png.length - 1);
    await expectLater(files.stage(id, png), ioError);
    expect(await staged.exists(), isFalse);
    expect(await published.exists(), isFalse);
  });

  test(
    'A09 rejects a torn or undecodable file even with matching digest',
    () async {
      await files.stage(id, png);
      final broken = Uint8List.fromList(png.sublist(0, png.length - 1));
      await staged.writeAsBytes(broken);
      await expectLater(files.publish(id, png.length, digest), corrupt);
      await expectLater(
        files.publish(id, broken.length, AssetFiles.digest(broken)),
        corrupt,
      );
      expect(await published.exists(), isFalse);
      await files.discardStage(id);
      expect(await staged.exists(), isFalse);
      expect(() => AssetFiles.normalize(Uint8List(10)), corrupt);
      expect(() => AssetFiles.normalize(broken), corrupt);
    },
  );

  test(
    'Rejects same-size damage, preserves evidence and never replaces a final',
    () async {
      await files.stage(id, png);
      await expectLater(files.publish(id, png.length, 'wrong'), corrupt);
      await files.publish(id, png.length, digest);
      final damaged = Uint8List.fromList(png)..[20] ^= 1;
      await published.writeAsBytes(damaged);
      await expectLater(files.read(id, png.length, digest), corrupt);
      await files.stage(id, png);
      await expectLater(files.publish(id, png.length, digest), corrupt);
      expect(await published.readAsBytes(), orderedEquals(damaged));
      expect(await staged.readAsBytes(), orderedEquals(png));
      await files.remove(id);
      expect(await staged.exists(), isFalse);
      expect(await published.exists(), isFalse);
    },
  );

  test('Rejects unsafe IDs before any write', () async {
    for (final bad in ['../$id', '$id.png', id.toUpperCase(), '', '$id\n']) {
      await expectLater(files.stage(bad, png), throwsArgumentError);
      await expectLater(files.remove(bad), throwsArgumentError);
    }
    expect(await root.list().toList(), isEmpty);
  });

  test(
    'Rejects linked asset directories and leaves linked file targets alone',
    () async {
      final outside = await Directory(path.join(root.path, 'external'))
          .create();
      final sentinel = await File(path.join(outside.path, '$id.png'))
          .writeAsBytes(png);
      await staged.parent.create();
      try {
        await Link(path.join(root.path, 'assets')).create(outside.path);
        await Link(staged.path).create(sentinel.path);
      } on FileSystemException catch (error) {
        if (!Platform.isWindows || error.osError?.errorCode != 1314) rethrow;
        markTestSkipped('Windows denied symlink creation (1314)');
        return;
      }
      await expectLater(files.stage(id, png), ioError);
      await expectLater(files.publish(id, png.length, digest), ioError);
      await expectLater(files.read(id, png.length, digest), ioError);
      await expectLater(files.remove(id), ioError);
      expect(await sentinel.readAsBytes(), orderedEquals(png));
    },
  );

  if (Platform.isWindows) {
    test('Rejects Windows junctions without touching targets', () async {
      final outside = await Directory(path.join(root.path, 'external'))
          .create();
      final sentinel = await File(path.join(outside.path, '$id.png'))
          .writeAsBytes(png);
      final result = await Process.run('cmd.exe', [
        '/d',
        '/c',
        'mklink',
        '/J',
        'assets',
        'external',
      ], workingDirectory: root.path);
      expect(result.exitCode, 0, reason: result.stderr.toString());
      expect(await published.readAsBytes(), orderedEquals(png));
      await expectLater(files.read(id, png.length, digest), ioError);
      await expectLater(files.publish(id, png.length, digest), ioError);
      await expectLater(files.remove(id), ioError);
      expect(await sentinel.readAsBytes(), orderedEquals(png));
    });
  }
}
