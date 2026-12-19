import 'dart:async';
import 'dart:typed_data';

import 'package:after_the_click/src/bluetooth_link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Uint8List bytes(List<int> v) => Uint8List.fromList(v);

  test('M9 partial writes bind only the first valid peer', () async {
    var failures = 0;
    final inbox = BluetoothInbox(() => failures++);
    addTearDown(inbox.close);
    expect(inbox.append('B', bytes([1, 4]), 2), isFalse);
    expect(inbox.append('B', bytes([8, 4]), 0), isFalse);
    expect(inbox.append('A', bytes([0, 1, 2]), 0), isTrue);
    expect(inbox.append('B', bytes([1, 9]), 0), isFalse);
    inbox.disconnected('B');
    expect(inbox.append('A', bytes([1, 3]), 0), isTrue);
    expect(inbox.append('A', bytes([1, 4]), 0), isFalse);
    await inbox.process((record) async {
      expect(record, [1, 2, 3]);
      return bytes([7, 8, 9]);
    });
    expect(inbox.read('B', 0), isNull);
    expect(inbox.read('A', 1), [8, 9]);
    expect(inbox.read('A', 4), isNull);
    expect(failures, 0);
  });

  testWidgets('M9 partial record expires and cannot be continued', (t) async {
    var failures = 0;
    final inbox = BluetoothInbox(() => failures++);
    inbox.append('A', bytes([0, 1]), 0);
    await t.pump(const Duration(seconds: 31));
    expect(inbox.length, 0);
    expect(inbox.append('A', bytes([1, 2]), 0), isFalse);
    inbox.disconnected('A');
    expect(failures, 1);
  });

  test(
    'M9 disconnect while processing suppresses late or repeated replies',
    () async {
      var failures = 0;
      final inbox = BluetoothInbox(() => failures++);
      final decision = Completer<Uint8List>();
      inbox.append('A', bytes([1, 1]), 0);
      final pending = inbox.process((_) => decision.future);
      await inbox.process((_) async => fail('Duplicate handler invocation'));
      inbox.disconnected('A');
      decision.complete(bytes([1, 2]));
      await pending;
      expect(inbox.read('A', 0), [255]);
      expect(inbox.append('A', bytes([1, 1]), 0), isFalse);
      expect(failures, 1);
    },
  );

  testWidgets('M9 stale verification cannot reply after the session expired', (
    t,
  ) async {
    var failures = 0;
    final inbox = BluetoothInbox(() => failures++);
    final decision = Completer<Uint8List>();
    inbox.append('A', bytes([1, 1]), 0);
    final pending = inbox.process((_) => decision.future);
    await t.pump(const Duration(seconds: 121));
    decision.complete(bytes([8, 9]));
    await pending;
    expect(inbox.read('A', 0), [255]);
    expect(failures, 1);
  });

  test(
    'M9 already delivered retry can finish without a disconnect error',
    () async {
      var failures = 0;
      final inbox = BluetoothInbox(() => failures++, isTerminal: () => true);
      expect(inbox.append('A', bytes([1, 1]), 0), isTrue);
      await inbox.process((_) async => bytes([1, 2]));
      expect(inbox.append('A', bytes([1, 3]), 0), isTrue);
      await inbox.process((_) async => bytes([3, 4]));
      inbox.disconnected('A');
      expect(failures, 0);
    },
  );
}
