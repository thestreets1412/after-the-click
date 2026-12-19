import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'albums_page.dart' show showCreateAlbumDialog;
import 'export_print.dart';
import 'files.dart';
import 'lab.dart';
import 'transfer_page.dart';
import 'language.dart';
import 'print_back.dart';
import 'print_shop.dart';

/// Only reads through LocalLab, including when launched from an album.
class PrintViewer extends StatefulWidget {
  const PrintViewer({
    super.key,
    required this.lab,
    required this.rollId,
    this.initialPrintId,
    this.albumId,
  });

  final LocalLab lab;
  final String rollId;
  final String? initialPrintId;
  final String? albumId;

  @override
  State<PrintViewer> createState() => _PrintViewerState();
}

class _PrintViewerState extends State<PrintViewer> {
  LocalLab get lab => widget.lab;
  List<AlbumPrintInfo> _items = [];
  int _index = 0;
  AlbumPrintInfo get _item => _items[_index];
  PrintInfo get _print => _item.print;
  Uint8List? _pixels;
  BackDesign _design = BackDesign();
  bool _back = false, _busy = false, _rights = false;
  String? _error;
  final _retryKeys = <String, String>{};

  @override
  void initState() {
    super.initState();
    _run(() => _load(widget.initialPrintId));
  }

  void _say(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on StateError catch (e) {
      if (e.message == 'Album full') {
        _say(
          tr(
            'อัลบั้มเต็ม รูปยังอยู่ที่เดิม',
            'Album full. Your print stayed in place.',
          ),
        );
      } else {
        _error = tr(
          'เปิดรายการไม่ได้ กรุณาตรวจสถานะซองอีกครั้ง',
          'Could not open prints. Check the envelope and try again.',
        );
      }
    } on AssetCorrupt {
      _error = tr(
        'อ่านภาพไม่ได้ กรุณาตรวจไฟล์ต้นฉบับ',
        'Cannot read the image. Check the original file.',
      );
    } catch (_) {
      _error = tr(
        'ทำรายการไม่สำเร็จ ตรวจพื้นที่ว่างแล้วลองอีกครั้ง',
        'Check device storage and try again.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _load(String? focus) async {
    final album = widget.albumId;
    _items = album != null
        ? await lab.albumPrints(album)
        : [
            for (final p in await lab.prints(widget.rollId))
              if (p.albumId == null) (rollId: widget.rollId, print: p),
          ];
    if (_items.isEmpty) return;
    final selected = _items.indexWhere((e) => e.print.id == focus);
    final next = selected < 0 ? min(_index, _items.length - 1) : selected;
    await _show(next, keepSide: selected >= 0);
  }

  Future<void> _show(int index, {bool keepSide = false}) async {
    _index = index;
    if (!keepSide) _back = false;
    _pixels = null;
    _design = BackDesign.decode(await lab.printDesign(_print.id));
    _rights = await lab.canReprint(_item.rollId);
    try {
      _pixels = await lab.readPrint(_print.id);
    } on AssetCorrupt {
      if (!_rights) rethrow;
      await lab.repairPrint(_print.id);
      _pixels = await lab.readPrint(_print.id);
    }
  }

  Future<void> _export() async {
    final mode = await chooseExport(
      context,
      hasNotes: _print.note.isNotEmpty || _design.strokes.isNotEmpty,
    );
    if (mode == null || !mounted) return;
    try {
      final data = await renderExport(mode, _pixels!, _print.note, _design);
      if (!mounted) return;
      final box = context.findRenderObject() as RenderBox;
      await sharePrint(data, box.localToGlobal(Offset.zero) & box.size);
    } on NoteTooLong {
      _say(
        tr(
          'ข้อความยาวเกินกว่าจะรวมในภาพเดียว ลองแชร์เฉพาะด้านหน้า',
          'This note is too long for one image. Try sharing just the photo.',
        ),
      );
    } catch (_) {
      _say(
        tr(
          'แชร์รูปไม่ได้ ตรวจพื้นที่ว่างแล้วลองอีกครั้ง',
          'Could not share. Check available space and try again.',
        ),
      );
    }
  }

  Future<void> _edit() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BackEditor(lab: lab, print: _print, initial: _design),
      ),
    );
    if (saved == true) await _load(_print.id);
  }

  bool _canStep(int step) =>
      _index + step >= 0 && _index + step < _items.length;
  void _step(int step) {
    if (_canStep(step)) _run(() => _show(_index + step));
  }

  Future<void> _full() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, update) => FullPrint(
            key: ValueKey(_print.id),
            showBack: _back,
            front: Image.memory(
              _pixels!,
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
              semanticLabel: tr(
                'ภาพเฟรม ${_print.ordinal}',
                'Photo frame ${_print.ordinal}',
              ),
            ),
            back: PrintBack(note: _print.note, design: _design),
            step: (step) async {
              if (_busy || !_canStep(step)) return;
              await _run(() => _show(_index + step));
              if (!ctx.mounted) return;
              if (_error != null) {
                Navigator.pop(ctx);
                return;
              }
              update(() {});
            },
          ),
        ),
      ),
    );
  }

  double _drag = 0;
  Future<void> _move() async {
    final albums = await lab.albums();
    if (!mounted) return;
    var destination = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(tr('ย้ายรูปพร้อมข้อความ', 'Move print and notes')),
            ),
            if (_print.albumId != null)
              ListTile(
                leading: const Icon(Icons.mail_outline),
                title: Text(tr('กลับไปที่ซอง', 'Back to envelope')),
                onTap: () => Navigator.pop(sheet, ''),
              ),
            for (final album in albums)
              if (album.id != _print.albumId)
                ListTile(
                  leading: const Icon(Icons.photo_album_outlined),
                  title: Text(album.title),
                  subtitle: Text(
                    album.capacity == null
                        ? tr(
                            '${album.count} รูป',
                            '${album.count} ${album.count == 1 ? 'print' : 'prints'}',
                          )
                        : tr(
                            '${album.count}/${album.capacity} รูป',
                            '${album.count}/${album.capacity} prints',
                          ),
                  ),
                  onTap: () => Navigator.pop(sheet, album.id),
                ),
            ListTile(
              leading: const Icon(Icons.add),
              title: Text(tr('สร้างอัลบั้มใหม่', 'New album')),
              onTap: () => Navigator.pop(sheet, 'new'),
            ),
          ],
        ),
      ),
    );
    if (destination == 'new' && mounted) {
      destination = await showCreateAlbumDialog(context, lab);
    }
    if (!mounted || destination == null) return;
    await lab.move(_print.id, destination.isEmpty ? null : destination);
    await _load(null);
    _say(
      destination.isEmpty
          ? tr('ย้ายกลับซองแล้ว', 'Returned to envelope')
          : tr('ย้ายเข้าอัลบั้มแล้ว', 'Moved to album'),
    );
  }

  Future<bool> _confirm(String title, String detail, String label) async =>
      await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(title),
          content: Text(detail),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: Text(tr('ยกเลิก', 'Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: Text(label),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _reprint() async {
    if (!await _confirm(
      tr(
        'อัดเฟรม ${_print.ordinal} เพิ่มไหม?',
        'Reprint frame ${_print.ordinal}?',
      ),
      tr(
        'ใบใหม่จะอยู่ในซองเดิม ด้านหลังว่าง รูปและข้อความใบเดิมยังอยู่',
        'The new print goes in the same envelope with a blank back. Your original and notes stay intact.',
      ),
      tr('อัดเพิ่ม 1 ใบ', 'Add one print'),
    )) {
      return;
    }
    final id = _print.id;
    final key = _retryKeys.putIfAbsent(id, () {
      final rng = Random.secure();
      return List.generate(
        16,
        (_) => rng.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join();
    });
    if (await lab.operationStatus(key) != OperationStatus.done) {
      await lab.reprint(_item.rollId, _print.ordinal, key);
    }
    await _load(id);
    _retryKeys.remove(id);
    _say(
      tr(
        'อัดเพิ่มแล้ว 1 ใบในซองเดิม',
        'One print added to the original envelope',
      ),
    );
  }

  Future<void> _discardPrint() async {
    if (!await _confirm(
      tr('ทิ้งรูปใบนี้ไหม?', 'Discard this print?'),
      tr(
        'รูปใบนี้และข้อความด้านหลังจะหายถาวร ใบอื่นยังอยู่ '
            '${_rights ? 'อัดใหม่ได้แต่ข้อความเดิมจะไม่กลับมา' : 'ไม่มีเนกาทีฟแล้ว จึงอัดใหม่ไม่ได้'}',
        'This permanently deletes the print and its notes. Other prints stay intact. ${_rights ? 'You can reprint the photo, but the notes will be lost.' : 'The negative is gone, so you cannot reprint this photo.'}',
      ),

      tr('ยืนยันทิ้งรูป', 'Discard print'),
    )) {
      return;
    }
    await lab.discardPrint(_print.id);
    await _load(null);
  }

  Future<void> _discardNegative() async {
    final rollId = _item.rollId;
    final count = (await lab.prints(rollId)).length;
    final number = (await lab.rolls()).indexWhere((r) => r.id == rollId) + 1;
    if (!mounted ||
        !await _confirm(
          tr(
            'ทิ้งเนกาทีฟม้วนที่ $number ทั้งม้วนไหม?',
            'Discard all negatives for roll $number?',
          ),
          tr(
            'คืน 1 ช่องในกล่อง รูปอัด $count ใบและข้อความยังอยู่ แต่อัดเพิ่มไม่ได้อีกทุกเฟรมในม้วนนี้',
            'This frees one slot. You keep your prints ($count) and notes but lose the ability to reprint every frame in this roll.',
          ),
          tr('ยืนยันทิ้งเนกาทีฟ', 'Discard negatives'),
        )) {
      return;
    }
    await lab.discardNegative(rollId);
    await _load(_print.id);
    _say(tr('คืนช่องเนกาทีฟแล้ว 1 ช่อง', 'One negative slot freed'));
  }

  @override
  Widget build(BuildContext context) {
    final album = widget.albumId != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          album
              ? tr('รูปในอัลบั้ม', 'Album prints')
              : tr('รูปในซอง', 'Envelope prints'),
        ),
        actions: [
          if (!_busy && _error == null && _items.isNotEmpty)
            IconButton(
              onPressed: () => _run(_export),
              icon: const Icon(Icons.ios_share),
              tooltip: tr('แชร์สำเนา', 'Share a copy'),
            ),
          if (!_busy && _error == null && _items.isNotEmpty)
            IconButton(
              onPressed: () => _run(() async {
                final id = _print.id;
                await Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TransferPage(
                      lab: lab,
                      item: id,
                      print: _print,
                      design: _design,
                    ),
                  ),
                );
                await _load(id);
              }),
              icon: const Icon(Icons.bluetooth),
              tooltip: tr('มอบรูปอัดให้เพื่อน', 'Give this print to a friend'),
            ),
          if (!_busy && _error == null && _items.isNotEmpty)
            IconButton(
              tooltip: tr('ดูเต็มจอ', 'Full screen'),
              onPressed: _full,
              icon: const Icon(Icons.fullscreen),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: _busy
              ? const CircularProgressIndicator()
              : _error != null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_error!, textAlign: TextAlign.center),
                    TextButton(
                      onPressed: () =>
                          _run(() => _load(_items.isEmpty ? null : _print.id)),
                      child: Text(tr('โหลดอีกครั้ง', 'Reload')),
                    ),
                  ],
                )
              : _items.isEmpty
              ? Text(
                  album
                      ? tr('ไม่มีรูปในอัลบั้มนี้แล้ว', 'This album is empty')
                      : tr('ไม่มีรูปในซองนี้แล้ว', 'This envelope is empty'),
                )
              : _viewer(),
        ),
      ),
    );
  }

  Widget _viewer() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                tooltip: tr('ใบก่อนหน้า', 'Previous print'),
                onPressed: _index == 0
                    ? null
                    : () => _run(() => _show(_index - 1)),
                icon: const Icon(Icons.arrow_back),
              ),
              Flexible(
                child: Text(
                  tr(
                    'ใบที่ ${_index + 1}/${_items.length}   ·   เฟรม ${_print.ordinal}',
                    'Print ${_index + 1}/${_items.length}   ·   Frame ${_print.ordinal}',
                  ),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                tooltip: tr('ใบถัดไป', 'Next print'),
                onPressed: _index + 1 == _items.length
                    ? null
                    : () => _run(() => _show(_index + 1)),
                icon: const Icon(Icons.arrow_forward),
              ),
            ],
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _full,
            onDoubleTap: () => setState(() => _back = !_back),
            onHorizontalDragStart: (_) => _drag = 0,
            onHorizontalDragUpdate: (d) => _drag += d.delta.dx,
            onHorizontalDragEnd: (d) {
              if (_drag.abs() > 42 ||
                  d.velocity.pixelsPerSecond.dx.abs() > 350) {
                _step(_drag < 0 ? 1 : -1);
              }
            },
            child: Card(
              color: _back ? const Color(0xfffff9e9) : Colors.white,
              elevation: 5,
              shadowColor: const Color(0x88443522),
              shape: const RoundedRectangleBorder(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                child: SizedBox(
                  height: MediaQuery.sizeOf(context).height * .43,
                  child: _back
                      ? Column(
                          children: [
                            Expanded(
                              child: PrintBack(
                                note: _print.note,
                                design: _design,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => _run(_edit),
                              icon: const Icon(Icons.edit_outlined),
                              label: Text(tr('เขียนข้อความ', 'Write a note')),
                            ),
                          ],
                        )
                      : Image.memory(
                          _pixels!,
                          key: const ValueKey('print-front'),
                          fit: BoxFit.contain,
                          semanticLabel: tr(
                            'ภาพเฟรม ${_print.ordinal}',
                            'Photo frame ${_print.ordinal}',
                          ),
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => setState(() => _back = !_back),
            icon: const Icon(Icons.flip),
            label: Text(
              _back
                  ? tr('ดูด้านหน้า', 'Show front')
                  : tr('พลิกด้านหลัง', 'Flip over'),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton.icon(
                onPressed: () => _run(_move),
                icon: const Icon(Icons.drive_file_move_outline),
                label: Text(tr('ย้ายรูป', 'Move')),
              ),
              if (_rights)
                TextButton.icon(
                  onPressed: () => _run(_reprint),
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(tr('อัดเพิ่ม', 'Reprint')),
                ),
            ],
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.local_printshop_outlined),
            label: Text(
              tr('ร้านอัดรูป · 4×6 และโปสการ์ด', 'Print shop · 4×6 & postcard'),
            ),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => PrintShop(
                  png: _pixels!,
                  note: _print.note,
                  design: _design,
                ),
              ),
            ),
          ),
          const Divider(),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton(
                onPressed: () => _run(_discardPrint),
                child: Text(tr('ทิ้งรูปใบนี้', 'Discard print')),
              ),
              if (_rights)
                TextButton(
                  onPressed: () => _run(_discardNegative),
                  child: Text(tr('ทิ้งเนกาทีฟทั้งม้วน', 'Discard negatives')),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
