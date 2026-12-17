import 'dart:math';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'albums_page.dart' show showCreateAlbumDialog;
import 'files.dart';
import 'lab.dart';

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
        _say('อัลบั้มเต็ม รูปยังอยู่ที่เดิม');
      } else {
        _error = 'เปิดรายการไม่ได้ กรุณาตรวจสถานะซองอีกครั้ง';
      }
    } on AssetCorrupt {
      _error = 'อ่านภาพไม่ได้ กรุณาตรวจไฟล์ต้นฉบับ';
    } catch (_) {
      _error = 'ทำรายการไม่สำเร็จ ตรวจพื้นที่ว่างแล้วลองอีกครั้ง';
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
    _rights = await lab.canReprint(_item.rollId);
    try {
      _pixels = await lab.readPrint(_print.id);
    } on AssetCorrupt {
      if (!_rights) rethrow;
      await lab.repairPrint(_print.id);
      _pixels = await lab.readPrint(_print.id);
    }
  }

  Future<void> _edit() async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _NoteDialog(lab: lab, print: _print),
    );
    if (saved == true) await _load(_print.id);
  }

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
            const ListTile(title: Text('ย้ายรูปพร้อมข้อความ')),
            if (_print.albumId != null)
              ListTile(
                leading: const Icon(Icons.mail_outline),
                title: const Text('กลับไปที่ซอง'),
                onTap: () => Navigator.pop(sheet, ''),
              ),
            for (final album in albums)
              if (album.id != _print.albumId)
                ListTile(
                  leading: const Icon(Icons.photo_album_outlined),
                  title: Text(album.title),
                  subtitle: Text(
                    album.capacity == null
                        ? '${album.count} รูป'
                        : '${album.count}/${album.capacity} รูป',
                  ),
                  onTap: () => Navigator.pop(sheet, album.id),
                ),
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('สร้างอัลบั้มใหม่'),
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
    _say(destination.isEmpty ? 'ย้ายกลับซองแล้ว' : 'ย้ายเข้าอัลบั้มแล้ว');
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
              child: const Text('ยกเลิก'),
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
      'อัดเฟรม ${_print.ordinal} เพิ่มไหม?',
      'ใบใหม่จะอยู่ในซองเดิม ด้านหลังว่าง รูปและข้อความใบเดิมยังอยู่',
      'อัดเพิ่ม 1 ใบ',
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
    _say('อัดเพิ่มแล้ว 1 ใบในซองเดิม');
  }

  Future<void> _discardPrint() async {
    if (!await _confirm(
      'ทิ้งรูปใบนี้ไหม?',
      'รูปใบนี้และข้อความด้านหลังจะหายถาวร ใบอื่นยังอยู่ '
          '${_rights ? 'อัดใหม่ได้แต่ข้อความเดิมจะไม่กลับมา' : 'ไม่มีเนกาทีฟแล้ว จึงอัดใหม่ไม่ได้'}',
      'ยืนยันทิ้งรูป',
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
          'ทิ้งเนกาทีฟม้วนที่ $number ทั้งม้วนไหม?',
          'คืน 1 ช่องในกล่อง รูปอัด $count ใบและข้อความยังอยู่ แต่อัดเพิ่มไม่ได้อีกทุกเฟรมในม้วนนี้',
          'ยืนยันทิ้งเนกาทีฟ',
        )) {
      return;
    }
    await lab.discardNegative(rollId);
    await _load(_print.id);
    _say('คืนช่องเนกาทีฟแล้ว 1 ช่อง');
  }

  @override
  Widget build(BuildContext context) {
    final album = widget.albumId != null;
    return Scaffold(
      appBar: AppBar(title: Text(album ? 'รูปในอัลบั้ม' : 'รูปในซอง')),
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
                      child: const Text('โหลดอีกครั้ง'),
                    ),
                  ],
                )
              : _items.isEmpty
              ? Text(
                  album ? 'ไม่มีรูปในอัลบั้มนี้แล้ว' : 'ไม่มีรูปในซองนี้แล้ว',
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
                tooltip: 'ใบก่อนหน้า',
                onPressed: _index == 0
                    ? null
                    : () => _run(() => _show(_index - 1)),
                icon: const Icon(Icons.arrow_back),
              ),
              Flexible(
                child: Text(
                  'ใบที่ ${_index + 1}/${_items.length}   ·   เฟรม ${_print.ordinal}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
              IconButton(
                tooltip: 'ใบถัดไป',
                onPressed: _index + 1 == _items.length
                    ? null
                    : () => _run(() => _show(_index + 1)),
                icon: const Icon(Icons.arrow_forward),
              ),
            ],
          ),
          Card(
            color: Colors.white,
            shape: const RoundedRectangleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height * .43,
                child: _back
                    ? Column(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              child: Text(
                                _print.note.isEmpty
                                    ? 'ด้านหลังยังว่าง'
                                    : _print.note,
                                style: const TextStyle(
                                  color: Color(0xff292621),
                                  fontSize: 19,
                                  height: 1.6,
                                ),
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _run(_edit),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text('เขียนข้อความ'),
                          ),
                        ],
                      )
                    : Image.memory(
                        _pixels!,
                        key: const ValueKey('print-front'),
                        fit: BoxFit.contain,
                        semanticLabel: 'ภาพเฟรม ${_print.ordinal}',
                      ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => setState(() => _back = !_back),
            icon: const Icon(Icons.flip),
            label: Text(_back ? 'ดูด้านหน้า' : 'พลิกด้านหลัง'),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton.icon(
                onPressed: () => _run(_move),
                icon: const Icon(Icons.drive_file_move_outline),
                label: const Text('ย้ายรูป'),
              ),
              if (_rights)
                TextButton.icon(
                  onPressed: () => _run(_reprint),
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: const Text('อัดเพิ่ม'),
                ),
            ],
          ),
          const Divider(),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton(
                onPressed: () => _run(_discardPrint),
                child: const Text('ทิ้งรูปใบนี้'),
              ),
              if (_rights)
                TextButton(
                  onPressed: () => _run(_discardNegative),
                  child: const Text('ทิ้งเนกาทีฟทั้งม้วน'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({required this.lab, required this.print});
  final LocalLab lab;
  final PrintInfo print;

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final _text = TextEditingController(text: widget.print.note);
  bool _saving = false;
  bool _failed = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.lab.writeNote(widget.print.id, _text.text);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _failed = true;
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      scrollable: true,
      title: const Text('ข้อความหลังรูป'),
      content: TextField(
        controller: _text,
        autofocus: true,
        enabled: !_saving,
        minLines: 2,
        maxLines: 5,
        decoration: InputDecoration(
          errorText: _failed ? 'ตรวจพื้นที่ว่างแล้วลองอีกครั้ง' : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('ยกเลิก'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: const Text('บันทึก'),
        ),
      ],
    ),
  );
}
