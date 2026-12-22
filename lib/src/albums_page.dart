import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'bangkok_art.dart';
import 'export_print.dart';
import 'lab.dart';
import 'memories.dart';
import 'memory_book.dart';
import 'negative_strip.dart' show editName;
import 'language.dart';
import 'print_viewer.dart';
import 'studio_sheet.dart';
import 'studio_panels.dart';
import 'postcard.dart';

Future<String?> showCreateAlbumDialog(BuildContext context, LocalLab lab) =>
    showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CreateAlbum(lab),
    );

class _CreateAlbum extends StatefulWidget {
  const _CreateAlbum(this.lab);
  final LocalLab lab;

  @override
  State<_CreateAlbum> createState() => _CreateAlbumState();
}

class _CreateAlbumState extends State<_CreateAlbum> {
  String title = '';
  bool saving = false;
  bool failed = false;

  Future<void> _save() async {
    if (saving || title.isEmpty) return;
    setState(() => saving = true);
    try {
      final id = await widget.lab.createAlbum(title);
      if (mounted) Navigator.pop(context, id);
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !saving,
    child: AlertDialog(
      scrollable: true,
      title: Text(tr('สร้างอัลบั้ม', 'Create album')),
      content: TextField(
        autofocus: true,
        enabled: !saving,
        decoration: InputDecoration(
          labelText: tr('ชื่ออัลบั้ม', 'Album name'),
          hintText: tr('เช่น เชียงใหม่เดือนธันวาคม', 'December in Chiang Mai'),
          errorText: failed
              ? tr(
                  'สร้างไม่ได้ ตรวจพื้นที่ว่างแล้วลองอีกครั้ง',
                  'Could not create album. Check storage and try again.',
                )
              : null,
          errorMaxLines: 3,
        ),
        onChanged: (value) => setState(() => title = value.trim()),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context),
          child: Text(tr('ยกเลิก', 'Cancel')),
        ),
        FilledButton(
          onPressed: title.isEmpty || saving ? null : _save,
          child: Text(
            saving ? tr('กำลังสร้าง…', 'Creating…') : tr('สร้าง', 'Create'),
          ),
        ),
      ],
    ),
  );
}

class AlbumsPage extends StatefulWidget {
  const AlbumsPage({super.key, required this.lab});
  final LocalLab lab;

  @override
  State<AlbumsPage> createState() => _AlbumsPageState();
}

class _AlbumsPageState extends State<AlbumsPage> {
  late Future<List<AlbumInfo>> albums = _load();
  Set<String> covers = {};

  Future<List<AlbumInfo>> _load() async {
    final current = await widget.lab.bangkokCovers();
    final items = await widget.lab.albums();
    covers = current;
    return items;
  }

  void _refresh() => setState(() {
    albums = _load();
  });

  Future<void> _chooseCover(AlbumInfo album) async {
    final owned = (await widget.lab.collection()).unlocked;
    if (!mounted) return;
    final selected = covers.contains(album.id);
    final enabled = await studioSheet<bool>(
      context,
      title: album.title,
      icon: Icons.photo_album_outlined,
      content: (ctx) => [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.photo_album_outlined),
          title: Text(tr('ปกเดิม', 'Classic cover')),
          trailing: !selected ? const Icon(Icons.check) : null,
          onTap: () => Navigator.pop(ctx, false),
        ),
        const BangkokArt(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Bangkok 1998'),
          subtitle: Text(
            owned
                ? tr(
                    'ปกสะสม · ใช้ได้ทุกอัลบั้ม',
                    'Collection cover · Available for all albums',
                  )
                : tr(
                    'ดูชุดทดลองได้ที่ร้านฟิล์ม',
                    'Preview the pack in the film shop',
                  ),
          ),
          trailing: Icon(
            !owned
                ? Icons.lock_outline
                : selected
                ? Icons.check
                : Icons.arrow_forward,
          ),
          onTap: owned ? () => Navigator.pop(ctx, true) : null,
        ),
      ],
    );
    if (enabled != null && enabled != selected) {
      await widget.lab.setBangkokCover(album.id, enabled);
    }
  }

  Future<void> _create() async {
    final id = await showCreateAlbumDialog(context, widget.lab);
    if (mounted && id != null) _refresh();
  }

  Future<void> _manage(AlbumInfo album, String action) async {
    try {
      if (action == 'cover') {
        await _chooseCover(album);
      } else if (action == 'rename') {
        final title = await editName(
          context,
          tr('เปลี่ยนชื่ออัลบั้ม', 'Rename album'),
          album.title,
        );
        if (title == null) return;
        await widget.lab.renameAlbum(album.id, title);
      } else {
        final ids = (await widget.lab.albumPrints(album.id))
            .map((p) => p.print.id)
            .toSet();
        if (!mounted) return;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            scrollable: true,
            title: Text(
              tr(
                'ทิ้งอัลบั้ม “${album.title}” ไหม?',
                'Discard “${album.title}”?',
              ),
            ),
            content: Text(
              ids.isEmpty
                  ? tr(
                      'อัลบั้มนี้ว่างอยู่ เมื่อลบแล้วจะกู้คืนไม่ได้',
                      'This empty album will be permanently deleted.',
                    )
                  : tr(
                      'รูปที่ยังไม่ได้ย้ายออกทั้ง ${ids.length} ใบ รวมข้อความและลายมือด้านหลังจะหายถาวร หากต้องการเก็บไว้ ให้ย้ายรูปออกก่อน\n\nรูปที่ย้ายออกแล้วและเนกาทีฟที่เก็บไว้จะยังอยู่',
                      'All remaining prints (${ids.length}), notes and handwriting will be permanently deleted. Move any prints you want to keep first.\n\nPrints already moved and saved negatives will stay intact.',
                    ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(tr('ยกเลิก', 'Cancel')),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(
                  ids.isEmpty
                      ? tr('ยืนยันทิ้งอัลบั้ม', 'Discard album')
                      : tr(
                          'ทิ้งอัลบั้มและรูป ${ids.length} ใบ',
                          'Discard album and prints (${ids.length})',
                        ),
                ),
              ),
            ],
          ),
        );
        if (confirmed != true) return;
        await widget.lab.discardAlbum(album.id, ids);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(
                'ตรวจรายการในอัลบั้มอีกครั้งก่อนทำต่อ',
                'Check the album contents again before continuing.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) _refresh();
    }
  }

  Future<void> _open(AlbumInfo album) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => _AlbumPage(widget.lab, album)),
    );
    if (mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('อัลบั้ม', 'Albums'))),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: FutureBuilder<List<AlbumInfo>>(
            future: albums,
            builder: (context, snapshot) {
              if (snapshot.hasError) return _Retry(_refresh);
              if (!snapshot.hasData) return const CircularProgressIndicator();
              final items = snapshot.requireData;
              final create = FilledButton.icon(
                onPressed: _create,
                icon: const Icon(Icons.add),
                label: Text(tr('สร้างอัลบั้ม', 'Create album')),
              );
              if (items.isEmpty) {
                return Center(
                  child: StudioPanels(
                    summary: [
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: Transform.rotate(
                            angle: -.045,
                            child: Material(
                              color: const Color(0xfffffcf0),
                              elevation: 3,
                              shadowColor: const Color(0x66292621),
                              child: const Padding(
                                padding: EdgeInsets.fromLTRB(7, 7, 7, 17),
                                child: AspectRatio(
                                  aspectRatio: 350 / 232,
                                  child: CustomPaint(
                                    painter: Postcard(camera: false),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                    actions: [
                      const SizedBox(height: 12),
                      Text(
                        tr('อัลบั้มแรกของคุณ', 'Your first album'),
                        style: Theme.of(context).appBarTheme.titleTextStyle,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tr(
                          'ยังไม่มีอัลบั้ม เมื่อเปิดซองแล้ว คุณสามารถย้ายรูปมาเก็บที่นี่ได้',
                          'Open an envelope to move prints into your first album.',
                        ),
                      ),

                      const SizedBox(height: 20),
                      create,
                    ],
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: items.length + 1,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        create,
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.history),
                          label: Text(tr('ย้อนดูความทรงจำ', 'Memories')),
                          onPressed: () async {
                            await Navigator.push<void>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MemoriesPage(lab: widget.lab),
                              ),
                            );
                            if (mounted) _refresh();
                          },
                        ),
                        const SizedBox(height: 24),
                      ],
                    );
                  }
                  final album = items[index - 1];
                  final limit = album.capacity;
                  final tile = ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: covers.contains(album.id)
                        ? null
                        : Container(
                            width: 45,
                            height: 54,
                            decoration: BoxDecoration(
                              color: const Color(0xff455f54),
                              border: const Border(
                                left: BorderSide(
                                  color: Color(0xff253f35),
                                  width: 5,
                                ),
                              ),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: const Icon(
                              Icons.photo_album_outlined,
                              color: Color(0xfffbefdc),
                            ),
                          ),
                    title: Text(album.title),
                    subtitle: Text(
                      limit == null
                          ? tr(
                              '${album.count} รูป',
                              '${album.count} ${album.count == 1 ? 'print' : 'prints'}',
                            )
                          : tr(
                              '${album.count}/$limit รูป${album.count >= limit ? ' · เต็มแล้ว' : ''}',
                              '${album.count}/$limit prints${album.count >= limit ? ' · Full' : ''}',
                            ),
                    ),
                    trailing: PopupMenuButton<String>(
                      tooltip: tr('จัดการอัลบั้ม', 'Manage album'),
                      onSelected: (action) => _manage(album, action),
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'cover',
                          child: Text(
                            tr('เลือกปกอัลบั้ม', 'Choose album cover'),
                          ),
                        ),
                        PopupMenuItem(
                          value: 'rename',
                          child: Text(tr('เปลี่ยนชื่ออัลบั้ม', 'Rename album')),
                        ),
                        PopupMenuItem(
                          value: 'discard',
                          child: Text(
                            tr('ทิ้งอัลบั้ม', 'Discard album'),
                            style: TextStyle(color: Color(0xffac3818)),
                          ),
                        ),
                      ],
                    ),
                    onTap: () => _open(album),
                  );
                  if (!covers.contains(album.id)) return tile;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      InkWell(
                        onTap: () => _open(album),
                        child: const BangkokArt(),
                      ),
                      tile,
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _AlbumPage extends StatefulWidget {
  const _AlbumPage(this.lab, this.album);
  final LocalLab lab;
  final AlbumInfo album;

  @override
  State<_AlbumPage> createState() => _AlbumPageState();
}

class _AlbumPageState extends State<_AlbumPage> {
  final _selected = <String>{};
  bool _selecting = false;
  bool _sharing = false;

  void _cancelSelection() {
    if (_sharing) return;
    setState(() {
      _selected.clear();
      _selecting = false;
    });
  }

  void _toggle(String id) {
    if (_sharing) return;
    setState(() {
      _selecting = true;
      if (!_selected.add(id)) _selected.remove(id);
    });
  }

  Future<void> _shareSelected() async {
    if (_sharing || _selected.isEmpty) return;
    final box = context.findRenderObject() as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    setState(() => _sharing = true);
    try {
      final photos = Stream.fromIterable(_selected.toList())
          .asyncMap(widget.lab.readPrint);
      await sharePngs(photos, origin);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(
                'แชร์สำเนาไม่ได้ ตรวจรูปและพื้นที่ว่างแล้วลองอีกครั้ง',
                'Could not share. Check the selected photos and available space.',
              ),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  late Future<List<AlbumPrintInfo>> prints = widget.lab.albumPrints(
    widget.album.id,
  );

  void _refresh() => setState(() {
    prints = widget.lab.albumPrints(widget.album.id);
  });

  Future<void> _open(AlbumPrintInfo item) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => PrintViewer(
          lab: widget.lab,
          rollId: item.rollId,
          albumId: widget.album.id,
          initialPrintId: item.print.id,
        ),
      ),
    );
    if (mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_selecting,
    onPopInvokedWithResult: (popped, _) {
      if (!popped && _selecting) _cancelSelection();
    },
    child: Scaffold(
      appBar: AppBar(
        leading: _selecting
            ? IconButton(
                onPressed: _sharing ? null : _cancelSelection,
                tooltip: tr('ยกเลิก', 'Cancel'),
                icon: const Icon(Icons.close),
              )
            : null,
        title: Text(
          _selecting
              ? tr(
                  'เลือก ${_selected.length} ใบ',
                  '${_selected.length} selected',
                )
              : widget.album.title,
        ),
        actions: [
          if (!_selecting)
            TextButton.icon(
              label: Text(tr('สมุดภาพ', 'Book')),
              icon: const Icon(Icons.menu_book_outlined),
              onPressed: () async {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) =>
                        MemoryBook(lab: widget.lab, album: widget.album),
                  ),
                );
                if (mounted) _refresh();
              },
            ),
          if (!_selecting && widget.album.count > 0)
            IconButton(
              onPressed: () => setState(() => _selecting = true),
              tooltip: tr('เลือกรูปเพื่อแชร์สำเนา', 'Select photos to share'),
              icon: const Icon(Icons.checklist),
            ),
        ],
      ),
      bottomNavigationBar: _selecting
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      tr(
                        'แชร์เฉพาะภาพด้านหน้าเต็มความละเอียด รูปอัดยังอยู่กับคุณ',
                        'Full-resolution fronts only. You keep the prints.',
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: _selected.isEmpty || _sharing
                          ? null
                          : _shareSelected,
                      icon: const Icon(Icons.ios_share),
                      label: Text(
                        _sharing
                            ? tr('กำลังเตรียมรูป…', 'Preparing photos…')
                            : tr('แชร์สำเนา PNG', 'Share PNG copies'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      body: SafeArea(
        child: FutureBuilder<List<AlbumPrintInfo>>(
          future: prints,
          builder: (context, snapshot) {
            if (snapshot.hasError) return _Retry(_refresh);
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final items = snapshot.requireData;
            if (items.isEmpty) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    tr(
                      'ยังไม่มีรูปในอัลบั้มนี้\nเปิดซองที่แล็บแล้วเลือกรูปที่จะย้ายมา',
                      'This album is empty\nOpen an envelope at the lab and move prints here.',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            final wide =
                MediaQuery.orientationOf(context) == Orientation.landscape;
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: wide ? 1100 : 620),
                child: ListView.builder(
                  scrollDirection: wide ? Axis.horizontal : Axis.vertical,

                  padding: wide
                      ? const EdgeInsets.symmetric(horizontal: 12)
                      : const EdgeInsets.fromLTRB(18, 18, 18, 40),
                  itemCount: items.length,
                  itemBuilder: (ctx, index) {
                    final item = items[index];
                    final selected = _selected.contains(item.print.id);
                    final large = index % 3 == 0;
                    return Align(
                      alignment: large
                          ? Alignment.center
                          : index.isOdd
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: FractionallySizedBox(
                        widthFactor: wide
                            ? null
                            : large
                            ? .94
                            : .79,
                        child: Padding(
                          padding: wide
                              ? const EdgeInsets.all(10)
                              : const EdgeInsets.symmetric(vertical: 16),
                          child: Transform.rotate(
                            angle: [-.027, .044, -.035][index % 3],
                            child: Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.topCenter,
                              children: [
                                Semantics(
                                  selected: _selecting ? selected : null,
                                  label: _selecting
                                      ? tr(
                                          'รูปที่ ${index + 1}',
                                          'Print ${index + 1}',
                                        )
                                      : tr(
                                          'เปิดรูปที่ ${index + 1} จาก ${items.length}',
                                          'Open print ${index + 1} of ${items.length}',
                                        ),
                                  button: true,
                                  child: Material(
                                    elevation: 5,
                                    shadowColor: const Color(0x9957412f),
                                    color: const Color(0xfffffcf6),
                                    child: InkWell(
                                      onTap: _selecting
                                          ? () => _toggle(item.print.id)
                                          : () => _open(item),
                                      onLongPress: () => _toggle(item.print.id),
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          10,
                                          10,
                                          10,
                                          12,
                                        ),
                                        child: SizedBox(
                                          width: wide ? 224 : null,
                                          child: Column(
                                            children: [
                                              if (wide)
                                                Expanded(
                                                  child: _Thumbnail(
                                                    key: ValueKey(
                                                      item.print.id,
                                                    ),
                                                    lab: widget.lab,
                                                    id: item.print.id,
                                                  ),
                                                )
                                              else
                                                AspectRatio(
                                                  aspectRatio: large ? 1.18 : 1,
                                                  child: _Thumbnail(
                                                    key: ValueKey(
                                                      item.print.id,
                                                    ),
                                                    lab: widget.lab,
                                                    id: item.print.id,
                                                  ),
                                                ),
                                              const SizedBox(height: 12),
                                              Row(
                                                children: [
                                                  Text(
                                                    'Nº ${(index + 1).toString().padLeft(2, '0')}',
                                                    style: const TextStyle(
                                                      fontFamily: 'monospace',
                                                      color: Color(0xff935039),
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                  if (item
                                                      .print
                                                      .note
                                                      .isNotEmpty)
                                                    const Icon(
                                                      Icons.edit_note,
                                                      size: 19,
                                                      color: Color(0xff815b46),
                                                    ),
                                                  const SizedBox(width: 8),
                                                  const Icon(
                                                    Icons.open_in_full,
                                                    size: 17,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (_selecting)
                                  Positioned(
                                    right: 16,
                                    top: 16,
                                    child: IgnorePointer(
                                      child: CircleAvatar(
                                        backgroundColor: const Color(
                                          0xfffffcf6,
                                        ),
                                        foregroundColor: const Color(
                                          0xff183934,
                                        ),
                                        child: Icon(
                                          selected
                                              ? Icons.check_circle
                                              : Icons.radio_button_unchecked,
                                        ),
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  top: -9,
                                  child: IgnorePointer(
                                    child: Transform.rotate(
                                      angle: index.isEven ? .04 : -.06,
                                      child: Container(
                                        width: 79,
                                        height: 22,
                                        color: const Color(0xabcdb58b),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

class _Thumbnail extends StatefulWidget {
  const _Thumbnail({super.key, required this.lab, required this.id});
  final LocalLab lab;
  final String id;

  @override
  State<_Thumbnail> createState() => _ThumbnailState();
}

class _ThumbnailState extends State<_Thumbnail> {
  // Only fetch visible tiles, via the same opened-envelope check as the viewer.
  late final image = widget.lab.readPrint(widget.id);

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
    future: image,
    builder: (_, snapshot) {
      if (snapshot.hasError) {
        return Icon(
          Icons.broken_image_outlined,
          semanticLabel: tr('อ่านรูปไม่ได้', 'Could not read print'),
        );
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      return Image.memory(
        snapshot.requireData,
        fit: BoxFit.cover,
        cacheWidth: 480,
      );
    },
  );
}

class _Retry extends StatelessWidget {
  const _Retry(this.retry);
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => Center(
    child: TextButton.icon(
      onPressed: retry,
      icon: const Icon(Icons.refresh),
      label: Text(
        tr('โหลดอัลบั้มไม่ได้ ลองอีกครั้ง', 'Could not load albums. Try again'),
      ),
    ),
  );
}
