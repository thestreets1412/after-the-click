part of 'lab.dart';

const maxParcel = 16 * 1024 * 1024;
typedef Delivery = ({
  String id,
  String peer,
  String item,
  String digest,
  String phase,
});

Uint8List _parcel(Uint8List image, String note, String design) {
  final meta = utf8.encode(jsonEncode([note, design]));
  if (meta.length > 1024 * 1024 || image.length + meta.length + 4 > maxParcel) {
    throw StateError('Parcel too large');
  }
  final bytes = Uint8List(4 + meta.length + image.length);
  ByteData.sublistView(bytes).setUint32(0, meta.length);
  bytes.setAll(4, meta);
  bytes.setAll(4 + meta.length, image);
  return bytes;
}

({String note, String design, Uint8List image}) _unpack(Uint8List bytes) {
  if (bytes.length > maxParcel || bytes.length < 5) {
    throw const FormatException();
  }
  final size = ByteData.sublistView(bytes).getUint32(0);
  if (size > 1024 * 1024 || size + 4 >= bytes.length) {
    throw const FormatException();
  }
  final meta = jsonDecode(utf8.decode(bytes.sublist(4, 4 + size))) as List;
  final design = meta[1] as String;
  if (design.isNotEmpty) {
    final d = jsonDecode(design) as Map;
    if (!const [
          'Mali',
          'Itim',
          'Sriracha',
          'Charm',
          'Pridi',
        ].contains(d['font']) ||
        !const ['left', 'right', 'center'].contains(d['align']) ||
        d['italic'] is! bool ||
        d['bold'] is! bool ||
        d['size'] is! num ||
        d['size'] < 13 ||
        d['size'] > 37) {
      throw const FormatException();
    }
    for (final s in d['ink'] as List) {
      if (s is! List ||
          s.length < 4 ||
          s.length.isOdd ||
          s.first is! int ||
          s.first < 0 ||
          s.first > 0xffffffff ||
          s[1] is! num ||
          s[1] < 1 ||
          s[1] > 36 ||
          s.skip(2).any((n) => n is! num || !n.isFinite || n.abs() > 8192)) {
        throw const FormatException();
      }
    }
  }
  return (
    note: meta[0] as String,
    design: design,
    image: Uint8List.sublistView(bytes, 4 + size),
  );
}

extension Exchange on LocalLab {
  Future<String> giftAlbumTitle() => _run(() async {
    final rows = await _rows("SELECT title FROM albums WHERE id='gift-inbox'");
    return rows.isEmpty
        ? tr('จากเพื่อน', 'From friends')
        : rows.single.read<String>('title');
  });

  /// Describe the exact parcel, including when its print is locked for retry.
  Future<({int ordinal, bool hasNote, bool hasInk})> describeGift(
    Delivery delivery,
    Uint8List data,
  ) => _run(() async {
    final row = await _one(
      'SELECT f.ordinal FROM prints p JOIN frames f ON f.id=p.frame_id WHERE p.id=?',
      [delivery.item],
    );
    final parcel = _unpack(data);
    return (
      ordinal: row.read<int>('ordinal'),
      hasNote: parcel.note.isNotEmpty,
      hasInk:
          parcel.design.isNotEmpty &&
          (jsonDecode(parcel.design)['ink'] as List).isNotEmpty,
    );
  });

  Future<String> identitySeed() => _run(() async {
    await _exec("INSERT OR IGNORE INTO transfer_keys VALUES('identity',?)", [
      base64Encode(List.generate(32, (_) => _random.nextInt(256))),
    ]);
    return (await _one("SELECT value FROM transfer_keys WHERE name='identity'"))
        .read<String>('value');
  });
  Future<Map<String, String>> friends() => _run(
    () async => {
      for (final row in await _rows(
        "SELECT name,value FROM transfer_keys WHERE name LIKE 'friend:%' ORDER BY value",
      ))
        row.read<String>('name').substring(7): row.read<String>('value'),
    },
  );
  Future<String?> friendName(String key) => _run(() async {
    final rows = await _rows('SELECT value FROM transfer_keys WHERE name=?', [
      'friend:$key',
    ]);
    return rows.isEmpty ? null : rows.first.read<String>('value');
  });
  Future<void> rememberFriend(String key, String name) => _run(
    () => _exec('INSERT OR REPLACE INTO transfer_keys VALUES(?,?)', [
      'friend:$key',
      name,
    ]),
  );

  Delivery _delivery(QueryRow r) => (
    id: r.read('id'),
    item: r.read('item'),
    peer: r.read('peer'),
    digest: r.read('digest'),
    phase: r.read('phase'),
  );
  Future<List<Delivery>> pendingTransfers() => _run(
    () async => [
      for (final row in await _rows(
        "SELECT id,item,peer,digest,phase FROM transfers WHERE phase IN ('sending','sent','held')",
      ))
        _delivery(row),
    ],
  );
  Future<void> _unlockedRoll(String roll) async {
    if ((await _rows(
      "SELECT 1 FROM transfers t JOIN prints p ON p.id=t.item JOIN frames f ON f.id=p.frame_id WHERE t.phase='sending' AND f.roll_id=?",
      [roll],
    )).isNotEmpty) {
      throw StateError('Transfer pending');
    }
  }

  Future<Uint8List> _packPrint(String item) async {
    final row = await _one(
      "SELECT p.* FROM prints p JOIN frames f ON p.frame_id=f.id JOIN rolls r ON f.roll_id=r.id WHERE p.id=? AND r.state='opened'",
      [item],
    );
    return _parcel(
      await _asset(row.read('render_id')),
      row.read('note'),
      row.read('design'),
    );
  }

  Future<({Delivery delivery, Uint8List data})> offer(
    String item,
    String peer,
  ) => _run(() async {
    await _print(item);
    final data = await _packPrint(item);
    _unpack(data);
    return (
      delivery: (
        id: _id(),
        peer: peer,
        item: item,
        digest: AssetFiles.digest(data),
        phase: 'sending',
      ),
      data: data,
    );
  });
  Future<void> lockOffer(Delivery d) => _run(
    () => _db.transaction(() async {
      await _print(d.item);
      if (AssetFiles.digest(await _packPrint(d.item)) != d.digest) {
        throw StateError('Print changed');
      }
      await _exec(
        "INSERT INTO transfers(id,item,peer,digest,phase) VALUES(?,?,?,?,'sending')",
        [d.id, d.item, d.peer, d.digest],
      );
    }),
  );
  Future<QueryRow?> _match(String id, String peer, String digest) async {
    final rows = await _rows('SELECT * FROM transfers WHERE id=?', [id]);
    if (rows.isEmpty) return null;
    final r = rows.single;
    if (r.read<String>('peer') != peer || r.read<String>('digest') != digest) {
      throw StateError('Wrong receipt');
    }
    return r;
  }

  Future<Uint8List> resend(Delivery d) => _run(() async {
    final row = await _match(d.id, d.peer, d.digest);
    if (row == null || row.read<String>('phase') != 'sending') {
      throw StateError('Not pending');
    }
    final bytes = await _packPrint(row.read('item'));
    if (AssetFiles.digest(bytes) != d.digest) throw StateError('Changed');
    return bytes;
  });

  Future<String> incomingStatus(
    String id,
    String peer,
    String digest,
    int size,
  ) => _run(() async {
    if (!RegExp(r'^[a-f0-9]{32}$').hasMatch(id) ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(digest) ||
        size < 0 ||
        size > maxParcel) {
      throw const FormatException();
    }
    final old = await _match(id, peer, digest);
    if (old != null) return old.read<String>('phase');
    await _files.reserve(size * 4 + 1024 * 1024);
    return 'new';
  });

  // Durable but inaccessible until the sender confirms removal. Reconnection
  // replays the same receipt, never a second copy.
  Future<void> holdIncoming(
    String id,
    String peer,
    String digest,
    Uint8List data,
  ) => _run(() async {
    if (AssetFiles.digest(data) != digest) throw const FormatException();
    final existing = await _match(id, peer, digest);
    if (existing != null) {
      if (existing.read<String>('phase') != 'held') {
        throw StateError('Transfer no longer awaiting confirmation');
      }
      return;
    }
    final incoming = _unpack(data);
    final (clean, _) = await AssetFiles.prepareCapture(incoming.image);
    final safe = _parcel(clean, incoming.note, incoming.design);
    await _files.reserve(safe.length * 3 + 1024 * 1024);
    await _exec("INSERT INTO transfers VALUES(?,?,?,?,'held',?)", [
      id,
      peer,
      _id(),
      digest,
      safe,
    ]);
  });

  Future<void> acknowledge(String id, String peer, String digest) => _run(
    () => _atomic(() async {
      final row = await _match(id, peer, digest);
      if (row == null) throw StateError('Unknown receipt');
      final d = _delivery(row);
      if (d.phase == 'sent' || d.phase == 'done') return;
      if (d.phase != 'sending') throw StateError('Invalid receipt');
      await _exec(
        'INSERT OR IGNORE INTO cleanup SELECT render_id FROM prints WHERE id=?',
        [d.item],
      );
      await _exec('DELETE FROM prints WHERE id=?', [d.item]);
      await _exec("UPDATE transfers SET phase='sent' WHERE id=?", [id]);
    }),
  );
  Future<void> rejectIncoming(String id, String peer, String digest) =>
      _run(() async {
        if (await _match(id, peer, digest) != null) {
          throw StateError('Already decided');
        }
        await _exec(
          "INSERT INTO transfers(id,peer,item,digest,phase) VALUES(?,?,?,?,'declined')",
          [id, peer, _id(), digest],
        );
      });
  Future<void> confirmRejection(Delivery d) => _run(
    () => _exec(
      "DELETE FROM transfers WHERE id=? AND peer=? AND digest=? AND phase='sending'",
      [d.id, d.peer, d.digest],
    ),
  );
  Future<void> finishSend(Delivery d) => _run(
    () => _exec(
      "UPDATE transfers SET phase='done' WHERE phase='sent' AND id=? AND peer=? AND digest=?",
      [d.id, d.peer, d.digest],
    ),
  );

  Future<void> releaseIncoming(String id, String peer, String digest) =>
      _run(() async {
        final row = await _match(id, peer, digest);
        if (row == null) throw StateError('Missing receipt');
        final d = _delivery(row);
        if (d.phase == 'received') return;
        if (d.phase != 'held') throw StateError('Wrong phase');
        final parcel = _unpack(row.read<Uint8List>('payload'));
        await _prepare('receive:$id', 'receive', '${d.item}:$id', [
          _Output(
            _id(),
            _id(),
            1,
            parcel.image.length,
            AssetFiles.digest(parcel.image),
          ),
        ], input: parcel.image);
      });
  Future<void> _publishGift(
    String transfer,
    String roll,
    _Output out,
    String op,
  ) async {
    final row = await _one(
      "SELECT payload FROM transfers WHERE id=? AND phase='held' AND item=?",
      [transfer, roll],
    );
    final parcel = _unpack(row.read<Uint8List>('payload'));
    final at = _now;
    final giftTitle = tr('จากเพื่อน', 'From friends');
    await _exec(
      "INSERT INTO rolls(id,state,submitted_us,ready_us,label) VALUES(?,'opened',?,?,?)",
      [roll, at - Roll.developmentTime.inMicroseconds, at, giftTitle],
    );
    await _exec("INSERT INTO envelopes VALUES(?,?,?)", [roll, at, at]);
    await _exec('INSERT INTO frames VALUES(?,?,1,NULL)', [out.frame, roll]);
    await _exec(
      "INSERT OR IGNORE INTO albums(id,title) VALUES('gift-inbox',?)",
      [giftTitle],
    );
    await _exec(
      "INSERT INTO prints(id,frame_id,render_id,album_id,note,design,origin,op_id) VALUES(?,?,?,'gift-inbox',?,?,'initial',?)",
      [_id(), out.frame, out.asset, parcel.note, parcel.design, op],
    );
    await _exec(
      "UPDATE transfers SET phase='received',payload=NULL WHERE id=?",
      [transfer],
    );
  }
}
