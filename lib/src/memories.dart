import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import 'lab.dart';
import 'language.dart';
import 'print_viewer.dart';

typedef _Pick = ({AlbumInfo album, AlbumPrintInfo item});

/// One rotation per local calendar day. Skip extra copies of the same frame
/// without ever reading pixels or notes from excluded albums.
Future<List<_Pick>> _dailyPicks(LocalLab lab, List<AlbumInfo> albums) async {
  final excluded = await lab.excludedAlbums();
  final frames = <(String, int)>{};
  final picks = <_Pick>[];
  for (final album in albums) {
    if (excluded.contains(album.id) || album.count == 0) continue;
    for (final item in await lab.albumPrints(album.id)) {
      if (frames.add((item.rollId, item.print.ordinal))) {
        picks.add((album: album, item: item));
      }
    }
  }
  if (picks.isEmpty) return picks;
  final now = clock.now().toLocal();
  final day = DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(1970)).inDays;
  final start = day % picks.length;
  return [...picks.skip(start), ...picks.take(start)];
}

class MemoriesPage extends StatefulWidget {
  const MemoriesPage({super.key, required this.lab});
  final LocalLab lab;

  @override
  State<MemoriesPage> createState() => _MemoriesPageState();
}

class _MemoriesPageState extends State<MemoriesPage> {
  List<AlbumInfo> albums = [];
  Set<String> excluded = {};
  bool busy = true;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      albums = await widget.lab.albums();
      excluded = await widget.lab.excludedAlbums();
      failed = false;
    } catch (_) {
      failed = true;
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _save(String id, bool include) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await widget.lab.setAlbumExcluded(id, !include);
      if (include) {
        excluded.remove(id);
      } else {
        excluded.add(id);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr('บันทึกไม่สำเร็จ ลองอีกครั้ง', 'Could not save. Try again.'),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _open() async {
    if (busy) return;
    setState(() => busy = true);
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => _DailyPrint(lab: widget.lab, albums: albums),
      ),
    );
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final available = albums.any(
      (a) => !excluded.contains(a.id) && a.count > 0,
    );
    return Scaffold(
      appBar: AppBar(title: Text(tr('ย้อนดูความทรงจำ', 'Memories'))),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: failed
                ? TextButton(
                    onPressed: _load,
                    child: Text(tr('โหลดอีกครั้ง', 'Try again')),
                  )
                : busy && albums.isEmpty
                ? const CircularProgressIndicator()
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        tr(
                          'วันนี้จะเจอรูปไหนนะ',
                          'Which print will turn up today?',
                        ),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tr(
                          'เราเลือกมาหนึ่งใบทุกวัน ปิดสวิตช์อัลบั้มที่อยากข้ามไว้ได้ รูปในอัลบั้มยังอยู่เหมือนเดิม',
                          'A new pick each day. Switch off any albums you want to skip. Your prints stay in place.',
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: available && !busy ? _open : null,
                        icon: const Icon(Icons.photo_outlined),
                        label: Text(
                          tr('เปิดรูปของวันนี้', 'See today’s print'),
                        ),
                      ),
                      if (!available)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            tr(
                              'เลือกอัลบั้มที่มีรูปอย่างน้อยหนึ่งใบ',
                              'Choose an album with at least one print.',
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      const Divider(),
                      for (final album in albums)
                        SwitchListTile(
                          key: ValueKey('memory-${album.id}'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(album.title),
                          value: !excluded.contains(album.id),
                          onChanged: busy ? null : (v) => _save(album.id, v),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _DailyPrint extends StatefulWidget {
  const _DailyPrint({required this.lab, required this.albums});
  final LocalLab lab;
  final List<AlbumInfo> albums;
  @override
  State<_DailyPrint> createState() => _DailyPrintState();
}

class _DailyPrintState extends State<_DailyPrint> {
  late Future<List<_Pick>> picks = _dailyPicks(widget.lab, widget.albums);
  int index = 0;

  void _refresh() => setState(() {
    picks = _dailyPicks(widget.lab, widget.albums);
  });

  Future<void> _view(_Pick pick) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => PrintViewer(
          lab: widget.lab,
          albumId: pick.album.id,
          rollId: pick.item.rollId,
          initialPrintId: pick.item.print.id,
        ),
      ),
    );
    if (mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('จากวันนั้น', 'From the archives'))),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 470),
          child: FutureBuilder<List<_Pick>>(
            future: picks,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return TextButton(
                  onPressed: _refresh,
                  child: Text(tr('โหลดอีกครั้ง', 'Try again')),
                );
              }
              if (snapshot.connectionState != ConnectionState.done) {
                return const CircularProgressIndicator();
              }
              final entries = snapshot.requireData;
              if (entries.isEmpty) {
                return Text(
                  tr('ยังไม่มีรูปให้ย้อนดู', 'No prints to revisit yet.'),
                );
              }
              final pick = entries[index % entries.length];
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Transform.rotate(
                      angle: -0.028,
                      child: Material(
                        color: const Color(0xfffffbef),
                        elevation: 4,
                        child: InkWell(
                          onTap: () => _view(pick),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(12, 12, 12, 22),
                            child: Column(
                              children: [
                                AspectRatio(
                                  aspectRatio: 1,
                                  child: _Photo(
                                    key: ValueKey(pick.item.print.id),
                                    lab: widget.lab,
                                    id: pick.item.print.id,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  pick.album.title,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    Text(
                      tr(
                        'แตะรูปเพื่อเปิดดูทั้งสองด้าน',
                        'Tap the print to see both sides.',
                      ),
                    ),
                    if (entries.length > 1)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.arrow_forward),
                          label: Text(tr('ดูอีกใบ', 'Another print')),
                          onPressed: () => setState(() => index++),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _Photo extends StatefulWidget {
  const _Photo({super.key, required this.lab, required this.id});
  final LocalLab lab;
  final String id;
  @override
  State<_Photo> createState() => _PhotoState();
}

class _PhotoState extends State<_Photo> {
  late final image = widget.lab.readPrint(widget.id);
  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
    future: image,
    builder: (_, snapshot) {
      if (snapshot.hasError) {
        return Center(child: Text(tr('อ่านรูปไม่ได้', 'Could not read print')));
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      return Image.memory(
        snapshot.requireData,
        fit: BoxFit.contain,
        cacheWidth: 960,
        semanticLabel: tr('เปิดรูป', 'Open print'),
      );
    },
  );
}
