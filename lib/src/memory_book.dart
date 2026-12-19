import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'lab.dart';
import 'language.dart';

class MemoryBook extends StatefulWidget {
  const MemoryBook({super.key, required this.lab, required this.album});
  final LocalLab lab;
  final AlbumInfo album;

  @override
  State<MemoryBook> createState() => _MemoryBookState();
}

const _paper = Color(0xfff6e6c8);
const _ink = Color(0xff3c332a);
const _rust = Color(0xff9d391f);

class _MemoryBookState extends State<MemoryBook> {
  List<BookPage> pages = [];
  List<AlbumPrintInfo> photos = [];
  bool busy = true, failed = false, suggested = false;
  int index = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      busy = true;
      failed = false;
    });
    try {
      final lab = widget.lab;
      final album = widget.album.id;
      photos = await lab.albumPrints(album);
      pages = await lab.bookPages(album);
      suggested = pages.isEmpty && photos.isNotEmpty;
      if (suggested) {
        pages = [
          for (var i = 0; i < photos.length; i += 2)
            (
              layout: i + 1 < photos.length
                  ? BookLayout.pair
                  : BookLayout.single,
              printIds: photos.skip(i).take(2).map((p) => p.print.id).toList(),
              caption: '',
            ),
        ];
      }
    } catch (_) {
      failed = true;
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _save(List<BookPage> next, int at) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await widget.lab.saveBook(widget.album.id, next);
      pages = next;
      index = at;
      suggested = false;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is StateError && e.message == 'Transfer pending'
                  ? tr(
                      'มีรูปที่กำลังมอบให้เพื่อน จัดการรายการค้างในแท็บรับรูปก่อน',
                      'Finish the pending transfer in Receive before saving.',
                    )
                  : tr(
                      'เก็บหน้านี้ไม่ได้ ตรวจพื้นที่ว่างแล้วลองอีกครั้ง',
                      'Could not save. Check storage and try again.',
                    ),
            ),
          ),
        );
      }
    }
    if (mounted) setState(() => busy = false);
  }

  Future<void> _edit({bool add = false}) async {
    final updated = await Navigator.push<BookPage>(
      context,
      MaterialPageRoute(
        builder: (_) => _Editor(
          lab: widget.lab,
          photos: photos,
          number: add ? pages.length + 1 : index + 1,
          page: add
              ? (layout: BookLayout.single, printIds: <String>[], caption: '')
              : pages[index],
        ),
      ),
    );
    if (mounted && updated != null) {
      final next = [...pages];
      if (add) {
        next.add(updated);
      } else {
        next[index] = updated;
      }
      await _save(next, add ? next.length - 1 : index);
    }
  }

  void _turn(int delta) {
    final next = index + delta;
    if (!busy && next >= 0 && next < pages.length) setState(() => index = next);
  }

  Future<void> _arrange(int delta) async {
    final target = index + delta;
    final next = [...pages];
    if (delta == 0) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(tr('เอาหน้านี้ออกไหม', 'Remove this page?')),
          content: Text(
            tr(
              'คำบรรยายหน้านี้จะหายไป รูปยังอยู่ในอัลบั้ม',
              'The caption will be lost. Your album keeps the prints.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(tr('ยกเลิก', 'Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(tr('เอาหน้าออก', 'Remove page')),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
      next.removeAt(index);
    } else {
      next.insert(target, next.removeAt(index));
    }
    await _save(next, next.isEmpty ? 0 : target.clamp(0, next.length - 1));
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: Scaffold(
      appBar: AppBar(
        title: Text(widget.album.title),
        actions: [
          if (!failed && !busy && pages.isNotEmpty)
            PopupMenuButton<int>(
              tooltip: tr('เรียงหน้า', 'Arrange pages'),
              onSelected: _arrange,
              itemBuilder: (_) => [
                if (index > 0)
                  PopupMenuItem(
                    value: -1,
                    child: Text(tr('เลื่อนหน้าขึ้น', 'Move page earlier')),
                  ),
                if (index < pages.length - 1)
                  PopupMenuItem(
                    value: 1,
                    child: Text(tr('เลื่อนหน้าลง', 'Move page later')),
                  ),
                PopupMenuItem(
                  value: 0,
                  child: Text(tr('เอาหน้าออก', 'Remove page')),
                ),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: busy
                ? const CircularProgressIndicator()
                : failed
                ? TextButton(
                    onPressed: _load,
                    child: Text(tr('โหลดสมุดอีกครั้ง', 'Retry opening book')),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
                    children: [
                      if (pages.isNotEmpty) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              tooltip: tr('หน้าก่อน', 'Previous page'),
                              onPressed: index > 0 ? () => _turn(-1) : null,
                              icon: const Icon(Icons.chevron_left),
                            ),
                            Flexible(
                              child: Text(
                                tr(
                                  'หน้า ${index + 1} / ${pages.length}',
                                  'Page ${index + 1} / ${pages.length}',
                                ),
                                style: const TextStyle(
                                  fontFamily: 'Pridi',
                                  fontSize: 17,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: tr('หน้าถัดไป', 'Next page'),
                              onPressed: index + 1 < pages.length
                                  ? () => _turn(1)
                                  : null,
                              icon: const Icon(Icons.chevron_right),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onHorizontalDragEnd: (d) {
                            if (d.velocity.pixelsPerSecond.dx.abs() > 70) {
                              _turn(d.velocity.pixelsPerSecond.dx < 0 ? 1 : -1);
                            }
                          },
                          child: _Sheet(
                            lab: widget.lab,
                            page: pages[index],
                            number: index + 1,
                          ),
                        ),
                        if (suggested)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Text(
                              tr(
                                'ลองจัดให้จากรูปในอัลบั้ม บันทึกครั้งแรกเพื่อเก็บลำดับนี้',
                                'A first draft from your album. Save to keep this order.',
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        const SizedBox(height: 16),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: () => _edit(),
                              icon: const Icon(Icons.edit_outlined),
                              label: Text(tr('จัดหน้านี้', 'Edit page')),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _edit(add: true),
                              icon: const Icon(Icons.add),
                              label: Text(tr('เพิ่มหน้า', 'Add page')),
                            ),
                          ],
                        ),
                        if (suggested)
                          TextButton(
                            onPressed: () => _save(pages, index),
                            child: Text(
                              tr('เก็บสมุดตามนี้', 'Keep this layout'),
                            ),
                          ),
                      ] else ...[
                        const SizedBox(height: 56),
                        const Icon(Icons.menu_book, size: 64, color: _rust),
                        const SizedBox(height: 12),
                        Text(
                          photos.isEmpty
                              ? tr(
                                  'ย้ายรูปเข้าอัลบั้มเพื่อเริ่มสมุดภาพ',
                                  'Move prints into this album to start your book.',
                                )
                              : tr(
                                  'เริ่มสมุดภาพของคุณ',
                                  'Begin your memory book',
                                ),
                          textAlign: TextAlign.center,
                        ),
                        if (photos.isNotEmpty)
                          FilledButton(
                            onPressed: () => _edit(add: true),
                            child: Text(tr('เพิ่มหน้า', 'Add page')),
                          ),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    ),
  );
}

class _Editor extends StatefulWidget {
  const _Editor({
    required this.lab,
    required this.photos,
    required this.page,
    required this.number,
  });
  final LocalLab lab;
  final List<AlbumPrintInfo> photos;
  final BookPage page;
  final int number;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late BookLayout layout = widget.page.layout;
  late List<String> ids = [...widget.page.printIds];
  late String caption = widget.page.caption;

  Future<void> _pick(int slot) async {
    FocusScope.of(context).unfocus();
    final choice = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(ctx).height * .68,
          child: Column(
            children: [
              ListTile(
                title: Text(tr('เลือกรูปจากอัลบั้ม', 'Choose a print')),
                subtitle: Text(
                  tr(
                    'แตะรูปที่อยู่ในหน้านี้เพื่อสลับที่',
                    'Pick a print already on this page to swap places.',
                  ),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 145,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: widget.photos.length,
                  itemBuilder: (_, i) {
                    final id = widget.photos[i].print.id;
                    final at = ids.indexOf(id);
                    return InkWell(
                      key: ValueKey('book-choice-$id'),
                      onTap: () => Navigator.pop(ctx, id),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _Photo(
                            key: ValueKey(id),
                            id: id,
                            lab: widget.lab,
                            thumb: true,
                          ),
                          if (at >= 0)
                            Align(
                              alignment: Alignment.topRight,
                              child: CircleAvatar(
                                radius: 14,
                                backgroundColor: _rust,
                                foregroundColor: Colors.white,
                                child: Text('${at + 1}'),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              if (slot < ids.length)
                TextButton(
                  onPressed: () => Navigator.pop(ctx, ''),
                  child: Text(
                    tr('เอารูปออกจากหน้านี้', 'Remove from this page'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || choice == null) return;
    setState(() {
      if (choice.isEmpty) {
        ids.removeAt(slot);
      } else {
        final previous = ids.indexOf(choice);
        if (slot >= ids.length) {
          if (previous >= 0) ids.removeAt(previous);
          ids.add(choice);
        } else {
          if (previous >= 0) ids[previous] = ids[slot];
          ids[slot] = choice;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        tr('จัดหน้าที่ ${widget.number}', 'Edit page ${widget.number}'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop<BookPage>(context, (
            layout: layout,
            printIds: ids,
            caption: caption.trim(),
          )),
          child: Text(tr('บันทึก', 'Save')),
        ),
      ],
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Wrap(
                spacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  for (final l in BookLayout.values)
                    ChoiceChip(
                      key: ValueKey('layout-${l.name}'),
                      selected: l == layout,
                      label: Text(
                        [
                          tr('เดี่ยว', 'Solo'),
                          tr('คู่', 'Pair'),
                          tr('สามใบ', 'Trio'),
                        ][l.index],
                      ),
                      onSelected: (_) => setState(() {
                        layout = l;
                        ids = ids.take(l.index + 1).toList();
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _Sheet(
                lab: widget.lab,
                page: (layout: layout, printIds: ids, caption: ''),
                number: widget.number,
                onPick: _pick,
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: caption,
                minLines: 2,
                maxLines: 5,
                maxLength: 160,
                decoration: InputDecoration(
                  labelText: tr('คำบรรยาย', 'Caption'),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (s) => caption = s,
              ),
              Text(
                tr(
                  'แตะกรอบเพื่อเปลี่ยนหรือสลับรูป การจัดหน้าไม่เปลี่ยนรูปต้นฉบับ',
                  'Tap a frame to replace or swap prints. Originals stay unchanged.',
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.lab,
    required this.page,
    required this.number,
    this.onPick,
  });
  final BookPage page;
  final int number;
  final LocalLab lab;
  final ValueChanged<int>? onPick;

  Widget _frame(int slot) {
    final id = page.printIds.elementAtOrNull(slot);
    return Semantics(
      label: tr('ช่องรูปที่ ${slot + 1}', 'Photo slot ${slot + 1}'),
      child: InkWell(
        key: ValueKey('book-slot-$slot'),
        onTap: onPick == null ? null : () => onPick!(slot),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: const BoxDecoration(
            color: Color(0xfffffaf0),
            boxShadow: [
              BoxShadow(
                offset: Offset(1, 3),
                blurRadius: 4,
                color: Color(0x45291308),
              ),
            ],
          ),
          child: id != null
              ? _Photo(key: ValueKey(id), lab: lab, id: id)
              : ColoredBox(
                  color: const Color(0xffe9dbbf),
                  child: Icon(
                    onPick == null
                        ? Icons.photo_outlined
                        : Icons.add_photo_alternate_outlined,
                    color: _rust,
                  ),
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: _paper,
      borderRadius: const BorderRadius.horizontal(right: Radius.circular(10)),
      border: Border.all(color: const Color(0xffd3b993)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x342e1e14),
          blurRadius: 5,
          offset: Offset(1, 4),
        ),
      ],
    ),
    child: IntrinsicHeight(
      child: Row(
        children: [
          Container(
            width: 16,
            decoration: const BoxDecoration(
              color: Color(0xff704936),
              border: Border(
                right: BorderSide(color: Color(0xffc19668), width: 3),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (var i = 0; i < 5; i++)
                  const Icon(Icons.remove, size: 13, color: Color(0xfff7d18c)),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 22, 14, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AspectRatio(
                    aspectRatio: page.layout == BookLayout.pair ? .81 : 1,
                    child: switch (page.layout) {
                      BookLayout.single => _frame(0),
                      BookLayout.pair => Column(
                        children: [
                          Expanded(child: _frame(0)),
                          const SizedBox(height: 12),
                          Expanded(child: _frame(1)),
                        ],
                      ),
                      BookLayout.trio => Column(
                        children: [
                          Expanded(flex: 3, child: _frame(0)),
                          const SizedBox(height: 10),
                          Expanded(
                            flex: 2,
                            child: Row(
                              children: [
                                Expanded(child: _frame(1)),
                                const SizedBox(width: 10),
                                Expanded(child: _frame(2)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    },
                  ),
                  if (page.caption.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 18),
                      child: Text(
                        page.caption,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _ink,
                          fontFamily: 'Mali',
                          fontSize: 18,
                          height: 1.55,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Expanded(child: Divider(color: Color(0xffc5aa82))),
                      Text(
                        '  ${number.toString().padLeft(2, '0')}  ',
                        style: const TextStyle(
                          color: _rust,
                          fontFamily: 'Pridi',
                          fontSize: 14,
                        ),
                      ),
                      const Expanded(child: Divider(color: Color(0xffc5aa82))),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Photo extends StatefulWidget {
  const _Photo({
    super.key,
    required this.lab,
    required this.id,
    this.thumb = false,
  });
  final LocalLab lab;
  final String id;
  final bool thumb;
  @override
  State<_Photo> createState() => _PhotoState();
}

class _PhotoState extends State<_Photo> {
  late final bytes = widget.lab.readPrint(widget.id);
  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
    future: bytes,
    builder: (_, snap) {
      if (snap.hasError) {
        return const Icon(Icons.broken_image_outlined, color: _rust);
      }
      if (!snap.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      return Image.memory(
        snap.requireData,
        fit: widget.thumb ? BoxFit.cover : BoxFit.contain,
        cacheWidth: widget.thumb ? 240 : 960,
        errorBuilder: (_, _, _) =>
            const Icon(Icons.broken_image_outlined, color: _rust),
      );
    },
  );
}
