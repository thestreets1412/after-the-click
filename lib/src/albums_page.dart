import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'lab.dart';
import 'negative_strip.dart' show editName;
import 'print_viewer.dart';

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
      title: const Text('สร้างอัลบั้ม'),
      content: TextField(
        autofocus: true,
        enabled: !saving,
        decoration: InputDecoration(
          labelText: 'ชื่ออัลบั้ม',
          hintText: 'เช่น เชียงใหม่เดือนธันวาคม',
          errorText: failed
              ? 'สร้างไม่ได้ ตรวจพื้นที่ว่างแล้วลองอีกครั้ง'
              : null,
          errorMaxLines: 3,
        ),
        onChanged: (value) => setState(() => title = value.trim()),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: saving ? null : () => Navigator.pop(context),
          child: const Text('ยกเลิก'),
        ),
        FilledButton(
          onPressed: title.isEmpty || saving ? null : _save,
          child: Text(saving ? 'กำลังสร้าง…' : 'สร้าง'),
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
  late Future<List<AlbumInfo>> albums = widget.lab.albums();

  void _refresh() => setState(() {
    albums = widget.lab.albums();
  });

  Future<void> _create() async {
    final id = await showCreateAlbumDialog(context, widget.lab);
    if (mounted && id != null) _refresh();
  }

  Future<void> _manage(AlbumInfo album, String action) async {
    try {
      if (action == 'rename') {
        final title = await editName(
          context,
          'เปลี่ยนชื่ออัลบั้ม',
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
            title: Text('ทิ้งอัลบั้ม “${album.title}” ไหม?'),
            content: Text(
              ids.isEmpty
                  ? 'อัลบั้มนี้ว่างอยู่ เมื่อลบแล้วจะกู้คืนไม่ได้'
                  : 'รูปที่ยังไม่ได้ย้ายออกทั้ง ${ids.length} ใบ รวมข้อความและลายมือด้านหลังจะหายถาวร หากต้องการเก็บไว้ ให้ย้ายรูปออกก่อน\n\nรูปที่ย้ายออกแล้วและเนกาทีฟที่เก็บไว้จะยังอยู่',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('ยกเลิก'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(
                  ids.isEmpty
                      ? 'ยืนยันทิ้งอัลบั้ม'
                      : 'ทิ้งอัลบั้มและรูป ${ids.length} ใบ',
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
          const SnackBar(content: Text('ตรวจรายการในอัลบั้มอีกครั้งก่อนทำต่อ')),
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
    appBar: AppBar(title: const Text('อัลบั้ม')),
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
              return ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: items.length + 1,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        FilledButton.icon(
                          onPressed: _create,
                          icon: const Icon(Icons.add),
                          label: const Text('สร้างอัลบั้ม'),
                        ),
                        const SizedBox(height: 24),
                        if (items.isEmpty)
                          const Text(
                            'ยังไม่มีอัลบั้ม เมื่อเปิดซองแล้ว คุณสามารถย้ายรูปมาเก็บที่นี่ได้',
                          ),
                      ],
                    );
                  }
                  final album = items[index - 1];
                  final limit = album.capacity;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Container(
                      width: 45,
                      height: 54,
                      decoration: BoxDecoration(
                        color: const Color(0xff455f54),
                        border: const Border(
                          left: BorderSide(color: Color(0xff253f35), width: 5),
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
                          ? '${album.count} รูป'
                          : '${album.count}/$limit รูป${album.count >= limit ? ' · เต็มแล้ว' : ''}',
                    ),
                    trailing: PopupMenuButton<String>(
                      tooltip: 'จัดการอัลบั้ม',
                      onSelected: (action) => _manage(album, action),
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'rename',
                          child: Text('เปลี่ยนชื่ออัลบั้ม'),
                        ),
                        PopupMenuItem(
                          value: 'discard',
                          child: Text(
                            'ทิ้งอัลบั้ม',
                            style: TextStyle(color: Color(0xffac3818)),
                          ),
                        ),
                      ],
                    ),
                    onTap: () => _open(album),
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.album.title)),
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
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'ยังไม่มีรูปในอัลบั้มนี้\nเปิดซองที่แล็บแล้วเลือกรูปที่จะย้ายมา',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 40),
                itemCount: items.length,
                itemBuilder: (ctx, index) {
                  final item = items[index];
                  final large = index % 3 == 0;
                  return Align(
                    alignment: large
                        ? Alignment.center
                        : index.isOdd
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: FractionallySizedBox(
                      widthFactor: large ? .94 : .79,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Transform.rotate(
                          angle: [-.027, .044, -.035][index % 3],
                          child: Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.topCenter,
                            children: [
                              Semantics(
                                label:
                                    'เปิดรูปที่ ${index + 1} จาก ${items.length}',
                                button: true,
                                child: Material(
                                  elevation: 5,
                                  shadowColor: const Color(0x9957412f),
                                  color: const Color(0xfffffcf6),
                                  child: InkWell(
                                    onTap: () => _open(item),
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        10,
                                        10,
                                        10,
                                        12,
                                      ),
                                      child: Column(
                                        children: [
                                          AspectRatio(
                                            aspectRatio: large ? 1.18 : 1,
                                            child: _Thumbnail(
                                              key: ValueKey(item.print.id),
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
                                              if (item.print.note.isNotEmpty)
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
        return const Icon(
          Icons.broken_image_outlined,
          semanticLabel: 'อ่านรูปไม่ได้',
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
      label: const Text('โหลดอัลบั้มไม่ได้ ลองอีกครั้ง'),
    ),
  );
}
