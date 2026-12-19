part of 'lab.dart';

enum BookLayout { single, pair, trio }

typedef BookPage = ({BookLayout layout, List<String> printIds, String caption});

extension BookStorage on LocalLab {
  Future<List<BookPage>> bookPages(String albumId) => _run(() async {
    final slots = <int, List<String>>{};
    for (final row in await _rows(
      '''
      SELECT b.page_no,b.print_id FROM book_slots b
      JOIN prints p ON p.id=b.print_id AND p.album_id=b.album_id
      JOIN frames f ON p.frame_id=f.id JOIN rolls r ON r.id=f.roll_id
      WHERE b.album_id=? AND r.state='opened'
      AND NOT EXISTS (SELECT 1 FROM transfers t WHERE t.phase='sending' AND t.item=p.id)
      ORDER BY b.page_no,b.position
    ''',
      [albumId],
    )) {
      (slots[row.read<int>('page_no')] ??= []).add(
        row.read<String>('print_id'),
      );
    }
    return [
      for (final row in await _rows(
        'SELECT page_no,layout,caption FROM book_pages WHERE album_id=? ORDER BY page_no',
        [albumId],
      ))
        (
          layout: BookLayout.values.byName(row.read('layout')),
          printIds: slots[row.read<int>('page_no')] ?? <String>[],
          caption: row.read<String>('caption'),
        ),
    ];
  });

  Future<void> saveBook(String albumId, List<BookPage> pages) {
    final snapshot = [
      for (final p in pages)
        (layout: p.layout, caption: p.caption, printIds: List.of(p.printIds)),
    ];
    return _run(
      () => _db.transaction(() async {
        await _one('SELECT id FROM albums WHERE id=?', [albumId]);
        // A rejected gift restores its original slot. Do not silently replace
        // the book with a view from which that locked print is temporarily hidden.
        if ((await _rows(
          '''
        SELECT 1 FROM book_slots b JOIN transfers t ON t.item=b.print_id
        WHERE b.album_id=? AND t.phase='sending' LIMIT 1
      ''',
          [albumId],
        )).isNotEmpty) {
          throw StateError('Transfer pending');
        }
        final allowed = {
          for (final row in await _rows(
            '''
          SELECT p.id FROM prints p JOIN frames f ON p.frame_id=f.id
          JOIN rolls r ON f.roll_id=r.id WHERE p.album_id=? AND r.state='opened'
          AND NOT EXISTS (SELECT 1 FROM transfers t WHERE t.phase='sending' AND t.item=p.id)
        ''',
            [albumId],
          ))
            row.read<String>('id'),
        };
        await _exec('DELETE FROM book_pages WHERE album_id=?', [albumId]);
        for (final (index, page) in snapshot.indexed) {
          final ids = page.printIds;
          if (ids.length > page.layout.index + 1 ||
              ids.toSet().length != ids.length ||
              Characters(page.caption).length > 160) {
            throw ArgumentError('Invalid book page');
          }
          if (!allowed.containsAll(ids)) {
            throw StateError('Print no longer available');
          }
          await _exec(
            'INSERT INTO book_pages(album_id,page_no,layout,caption) VALUES(?,?,?,?)',
            [albumId, index, page.layout.name, page.caption],
          );
          for (final (position, id) in ids.indexed) {
            await _exec(
              'INSERT INTO book_slots(album_id,page_no,position,print_id) VALUES(?,?,?,?)',
              [albumId, index, position, id],
            );
          }
        }
      }),
    );
  }

  Future<void> _validateBooks() async {
    for (final page in await _rows('SELECT caption FROM book_pages')) {
      if (Characters(page.read<String>('caption')).length > 160) {
        throw const FormatException('Invalid caption');
      }
    }
    if ((await _rows('''
      SELECT 1 FROM book_slots s
      JOIN book_pages b ON b.album_id=s.album_id AND b.page_no=s.page_no
      JOIN prints p ON p.id=s.print_id
      WHERE p.album_id IS NOT b.album_id OR
        s.position >= CASE b.layout WHEN 'single' THEN 1 WHEN 'pair' THEN 2 ELSE 3 END
      LIMIT 1
    ''')).isNotEmpty) {
      throw const FormatException('Invalid book slot');
    }
  }
}
