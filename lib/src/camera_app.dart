import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'camera_device.dart';
import 'domain.dart';
import 'files.dart' show AssetCorrupt;
import 'lab.dart';
import 'lab_panel.dart';
import 'reminders.dart';

const _paper = Color(0xfffbefdc);
const _ink = Color(0xff292621);
const _rust = Color(0xffac3818);

/// The viewfinder never receives access to stored images.
typedef CameraStore = ({
  Future<List<Roll>> Function() rolls,
  Future<Roll> Function() start,
  Future<void> Function(String, String, Uint8List) capture,
  Future<OperationStatus?> Function(String) status,
  Future<void> Function(String) submit,
});

class CameraApp extends StatelessWidget {
  CameraApp({super.key, required this.camera, required LocalLab lab})
    : storage = lab,
      store = (
        rolls: lab.rolls,
        start: lab.startRoll,
        capture: lab.capture,
        status: lab.operationStatus,
        submit: lab.submit,
      );

  @visibleForTesting
  const CameraApp.withStore({
    super.key,
    required this.camera,
    required this.store,
  }) : storage = null;

  final LocalLab? storage;
  final CameraDevice camera;
  final CameraStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'After the Click',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      scaffoldBackgroundColor: _paper,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _rust,
        primary: _rust,
        surface: _paper,
        onSurface: _ink,
      ),
      filledButtonTheme: const FilledButtonThemeData(
        style: ButtonStyle(minimumSize: WidgetStatePropertyAll(Size(64, 48))),
      ),
    ),
    home: _Studio(camera, store, storage),
  );
}

class _Studio extends StatefulWidget {
  const _Studio(this.camera, this.store, this.storage);
  final LocalLab? storage;
  final CameraDevice camera;
  final CameraStore store;

  @override
  State<_Studio> createState() => _StudioState();
}

enum _Lens { idle, starting, live, denied, failed }

class _StudioState extends State<_Studio> with WidgetsBindingObserver {
  List<Roll> _rolls = [];
  Roll? get _active =>
      _rolls.where((r) => r.submittedAtUtc == null).firstOrNull;
  _Lens _lens = _Lens.idle;
  bool _lab = false;
  bool _busy = false;
  bool _foreground = true;
  bool _requested = false;
  int _generation = 0;
  Timer? _timer;
  Reminders? _reminders;
  String? _target;
  String? _queued;
  bool _notify = false, _notificationError = false;
  Set<String> _negatives = {};
  String? _error;
  ({String roll, String token, Uint8List bytes})? _pending;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.storage != null) {
      final reminders = _reminders = Reminders();
      reminders.taps.listen(_handleTap);
      unawaited(_initialTap(reminders));
    }
    _run();
    _timer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (_foreground &&
          _lab &&
          _error == null &&
          ModalRoute.of(context)?.isCurrent == true) {
        _run();
      }
    });
  }

  Future<void> _initialTap(Reminders reminders) async {
    try {
      final id = await reminders.initialRoll();
      if (id != null && mounted) _handleTap(id);
    } on Exception {
      // A platform without reminders can still collect every envelope.
    }
  }

  void _handleTap(String id) {
    if (!mounted) return;
    _queued = id;
    if (!_busy && _pending == null) _run();
  }

  Future<void> _syncReminders() async {
    final service = _reminders;
    if (service == null) return;
    try {
      _notify = await service.enabled();
      await service.sync(_rolls);
      _notificationError = false;
    } on Exception {
      _notificationError = true;
    }
  }

  Future<void> _toggle(bool value) => _run(() async {
    try {
      final enabled = await _reminders!.setEnabled(value);
      if (value && !enabled && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'ยังไม่ได้รับสิทธิ์แจ้งเตือน รับซองที่แล็บได้ตามเดิม',
            ),
          ),
        );
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('เปลี่ยนการแจ้งเตือนไม่สำเร็จ')),
        );
      }
    }
  });

  @override
  void dispose() {
    _reminders?.dispose();
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final resumed = state == AppLifecycleState.resumed;
    if (_foreground == resumed) return;
    _foreground = resumed;
    if (resumed) {
      if (_error == null) _run();
    } else {
      setState(_stop);
    }
  }

  void _stop() {
    _generation++;
    _lens = _Lens.idle;
    unawaited(widget.camera.stop().catchError((Object _) {}));
  }

  Future<void> _open() async {
    if (!_foreground ||
        !_requested ||
        _lab ||
        _lens != _Lens.idle ||
        _active?.state != RollState.shooting) {
      return;
    }
    final generation = ++_generation;
    setState(() => _lens = _Lens.starting);
    try {
      await widget.camera.start();
      if (mounted && generation == _generation) {
        setState(() => _lens = _Lens.live);
      }
    } catch (e) {
      if (!mounted) return;
      // Android's permission dialog may have triggered inactive/resumed.
      if (e is CameraPermissionDenied) {
        _requested = false;
        setState(() => _lens = _Lens.denied);
      } else if (generation == _generation) {
        setState(() => _lens = _Lens.failed);
      }
    }
  }

  Future<void> _run([Future<void> Function()? command]) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (command != null) await command();
      _rolls = await widget.store.rolls();
      await _syncReminders();
      if (_pending == null && _queued != null) {
        final id = _queued;
        _queued = null;
        if (_rolls.any((r) => r.id == id && r.submittedAtUtc != null)) {
          _lab = true;
          _target = id;
          _requested = false;
        }
      }
      if (_lab && widget.storage != null) {
        _negatives = await widget.storage!.negativeRolls();
      }
      if (!mounted) return;
      if (_active?.state != RollState.shooting || _lab) {
        if (_lens != _Lens.idle) _stop();
      } else {
        await _open();
      }
    } catch (e) {
      if (!mounted) return;
      if (_lens == _Lens.live) _stop();
      _error = _pending == null ? 'ทำรายการไม่สำเร็จ ลองตรวจสถานะอีกครั้ง' : 'ยังยืนยันการบันทึกไม่ได้ ตรวจพื้นที่ว่างแล้วลองบันทึกรูปเดิมอีกครั้ง';
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        if (_queued != null && _pending == null && _error == null) {
          unawaited(_run());
        }
        if (_foreground &&
            _requested &&
            !_lab &&
            _error == null &&
            _lens == _Lens.idle &&
            _active?.state == RollState.shooting) {
          unawaited(_open());
        }
      }
    }
  }

  void _enter() => _run(() async {
    _lab = false;
    _requested = true;
    _lens = _Lens.idle;
    if (_active == null) await widget.store.start();
  });

  Future<void> _settings() async {
    _requested = true;
    try {
      await widget.camera.openSettings();
    } catch (_) {
      if (mounted) setState(() => _lens = _Lens.failed);
    }
  }

  void _shoot() {
    final roll = _active;
    if (_busy ||
        _pending != null ||
        _lens != _Lens.live ||
        roll?.state != RollState.shooting) {
      return;
    }
    _run(() async {
      final Uint8List bytes;
      try {
        bytes = await widget.camera.takePhoto();
      } catch (e) {
        if (!mounted) return;
        _stop();
        _requested = false;
        _lens = e is CameraPermissionDenied ? _Lens.denied : _Lens.failed;
        return;
      }
      final random = Random.secure();
      _pending = (
        roll: roll!.id,
        token: List.generate(
          4,
          (_) => random.nextInt(1 << 32).toRadixString(16).padLeft(8, '0'),
        ).join(),
        bytes: bytes,
      );
      await _save();
    });
  }

  Future<void> _save() async {
    final photo = _pending!;
    final status = await widget.store.status(photo.token);
    if (status == OperationStatus.pending) throw StateError('Pending');
    if (status != OperationStatus.done) {
      try {
        await widget.store.capture(photo.roll, photo.token, photo.bytes);
      } on AssetCorrupt {
        _pending = null;
        rethrow;
      }
    }
    _pending = null;
    unawaited(HapticFeedback.mediumImpact());
  }

  void _submit() {
    final roll = _active;
    if (roll == null || roll.count == 0 || _pending != null || _busy) return;
    _run(() async {
      final remaining = Roll.exposures - roll.count;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('ส่งล้าง ${roll.count} รูป?'),
          content: Text(
            '${remaining > 0 ? 'ช่องที่เหลือ $remaining ช่องจะใช้ไม่ได้อีก\n' : ''}ปิดม้วนแล้วต้องรอ 48 ชั่วโมงจึงจะรับซองได้',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('ยกเลิก'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('ยืนยันส่งล้าง'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      await widget.store.submit(roll.id);
      _requested = false;
      _lab = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final roll = _active;
    final canNavigate = !_busy && _pending == null;
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    if (landscape &&
        !_lab &&
        _error == null &&
        _lens == _Lens.live &&
        roll != null) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              Expanded(child: _viewfinder()),
              SizedBox(
                width: 164,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _labButton(canNavigate),
                      Text(
                        '${roll.count}/12',
                        style: const TextStyle(fontSize: 22, color: _rust),
                      ),
                      const SizedBox(height: 12),
                      _shutter(),
                      const SizedBox(height: 12),
                      _sendButton(roll.count),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: ListView(
              key: ValueKey((_lab, _target)),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                Row(
                  children: [
                    const Icon(Icons.camera, color: _rust, size: 26),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'After the Click',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontWeight: FontWeight.bold,
                          fontSize: 21,
                        ),
                      ),
                    ),
                    _labButton(canNavigate),
                  ],
                ),
                const Divider(color: _ink),
                if (_error != null) ...[
                  Text(_error!, style: const TextStyle(color: _rust)),
                  FilledButton(
                    onPressed: _busy
                        ? null
                        : () => _run(_pending == null ? null : _save),
                    child: Text(
                      _pending == null ? 'ตรวจสถานะ' : 'ลองบันทึกอีกครั้ง',
                    ),
                  ),
                ] else if (_lab && widget.storage != null)
                  LabPanel(
                    lab: widget.storage!,
                    rolls: _rolls,
                    negatives: _negatives,
                    target: _target,
                    enabled: _notify,
                    busy: _busy,
                    notificationError: _notificationError,
                    onToggle: _toggle,
                    refresh: _run,
                    onCamera: () => setState(() {
                      _lab = false;
                      _target = null;
                    }),
                  )
                else if (_lab)
                  ..._labView()
                else
                  ..._cameraView(roll),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _labButton(bool enabled) => TextButton(
    onPressed: enabled
        ? () => _run(() async {
            _lab = !_lab;
            _target = null;
            _requested = false;
          })
        : null,
    child: Text(_lab ? 'กล้อง' : 'แล็บ'),
  );

  Widget _viewfinder() => ColoredBox(
    color: Colors.black,
    child: Center(child: widget.camera.preview()),
  );

  Widget _shutter() => IconButton.filled(
    tooltip: 'ถ่ายรูป',
    onPressed: _busy ? null : _shoot,
    iconSize: 54,
    icon: const Icon(Icons.radio_button_checked),
  );

  Widget _sendButton(int count) => OutlinedButton(
    onPressed: !_busy && count > 0 ? _submit : null,
    child: const Text('ส่งล้าง'),
  );

  List<Widget> _cameraView(Roll? roll) {
    final count = roll?.count ?? 0;
    final full = count == Roll.exposures;
    final live = _lens == _Lens.live;
    return [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              full ? 'ม้วนเต็มแล้ว' : 'เหลือ ${Roll.exposures - count} ช่อง',
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
            ),
            Semantics(
              liveRegion: true,
              child: Text(
                '$count/12',
                style: const TextStyle(
                  fontSize: 26,
                  color: _rust,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
      Row(
        children: List.generate(
          Roll.exposures,
          (i) => Expanded(
            child: Container(
              height: 7,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              color: i < count ? _rust : const Color(0xffd9cbb6),
            ),
          ),
        ),
      ),
      const SizedBox(height: 18),
      if (live) ...[
        SizedBox(
          height: MediaQuery.sizeOf(context).height * .49,
          child: _viewfinder(),
        ),
        const SizedBox(height: 16),
        Center(child: _shutter()),
        Center(
          child: Text(_busy ? 'กำลังทำรายการ…' : 'ดูรูปได้หลังเปิดซองเท่านั้น'),
        ),
      ] else if (_lens == _Lens.starting || (_busy && roll == null))
        const LinearProgressIndicator()
      else if (!full) ...[
        const SizedBox(height: 24),
        const Text(
          'ถ่ายวันนี้\nอีกสองวันค่อยเปิดซอง',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 31,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'ฟิล์มหนึ่งม้วนถ่ายได้ 12 รูป ดูย้อนหลังหรือถ่ายแก้ไม่ได้ ส่งล้างเมื่อพร้อม แล้วรอ 48 ชั่วโมง',
          style: TextStyle(fontSize: 17),
        ),
        const SizedBox(height: 18),
        const Text(
          'รูปและข้อความเก็บไว้ในเครื่องนี้เท่านั้น หากถอนแอปหรือทำเครื่องหาย อาจสูญหายถาวร',
          style: TextStyle(color: _rust),
        ),
        const SizedBox(height: 22),
        if (_lens == _Lens.denied || _lens == _Lens.failed) ...[
          Text(
            _lens == _Lens.denied
                ? 'กรุณาอนุญาตให้ใช้กล้องเพื่อถ่ายรูป'
                : 'เปิดกล้องไม่ได้ โปรดลองอีกครั้ง',
          ),
          TextButton(
            onPressed: _busy ? null : _settings,
            child: const Text('เปิดการตั้งค่า'),
          ),
        ],
        FilledButton.icon(
          onPressed: _busy ? null : _enter,
          icon: const Icon(Icons.camera_alt_outlined),
          label: Text(
            roll == null
                ? 'เริ่มม้วนใหม่'
                : count == 0
                ? 'เปิดกล้อง'
                : 'ถ่ายต่อ',
          ),
        ),
      ],
      const SizedBox(height: 12),
      if (roll != null) _sendButton(count),
    ];
  }

  List<Widget> _labView() => [
    const Text(
      'แล็บ',
      style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
    ),
    const SizedBox(height: 16),
    if (_rolls.every((r) => r.submittedAtUtc == null))
      const Text('ยังไม่มีม้วนที่ส่งล้าง'),
    for (final (i, roll) in _rolls.indexed.toList().reversed)
      if (roll.submittedAtUtc != null) ...[
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.mail_outline, color: _rust),
          title: Text('ม้วนที่ ${i + 1} · ${roll.count} รูป'),
          subtitle: Text(switch (roll.state) {
            RollState.developing =>
              'กำลังล้าง · รับได้ ${_date(roll.readyAtUtc!.toLocal())}',
            RollState.ready => 'พร้อมรับซอง',
            RollState.sealed => 'รับซองแล้ว',
            RollState.opened => 'เปิดซองแล้ว',
            _ => '',
          }),
        ),
        const Divider(),
      ],
    const SizedBox(height: 20),
    FilledButton(
      onPressed: _busy ? null : () => setState(() => _lab = false),
      child: Text(_active == null ? 'ไปเริ่มม้วนใหม่' : 'กลับไปที่ม้วนเดิม'),
    ),
  ];

  String _date(DateTime value) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${value.day}/${value.month}/${value.year}  ${two(value.hour)}:${two(value.minute)} น.';
  }
}
