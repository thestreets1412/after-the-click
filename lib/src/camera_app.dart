import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'camera_device.dart';
import 'film.dart';
import 'camera_controls.dart';
import 'postcard.dart';
import 'domain.dart';
import 'files.dart' show AssetCorrupt;
import 'lab.dart';
import 'shop.dart';
import 'studio_bar.dart';
import 'transfer_page.dart';
import 'albums_page.dart';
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
      appBarTheme: const AppBarTheme(
        backgroundColor: _paper,
        foregroundColor: _ink,
        centerTitle: false,
      ),
      dividerColor: const Color(0xffc9b796),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          foregroundColor: _ink,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      filledButtonTheme: const FilledButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
          ),
          minimumSize: WidgetStatePropertyAll(Size(64, 48)),
        ),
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
  Inventory? _bag;
  StudioTab _tab = StudioTab.camera;
  bool get _lab => _tab == StudioTab.lab;
  bool get _onCamera => _tab == StudioTab.camera;
  bool get _canNavigate => !_busy && _pending == null;
  bool _connected = false;

  void _select(StudioTab next) {
    if (!_canNavigate || next == _tab) return;
    if (_connected) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'ปิดการเชื่อมต่อก่อนเปลี่ยนหน้า เพื่อไม่ให้การรับรูปขาดช่วง',
            ),
          ),
        );
      return;
    }
    _run(() async {
      _tab = next;
      _target = null;
      _requested = false;
      if (!_onCamera && _lens != _Lens.idle) _stop();
    });
  }

  List<Roll> _rolls = [];
  Roll? get _active =>
      _rolls.where((r) => r.submittedAtUtc == null).firstOrNull;
  Film _film = Film.natural;
  int _light = 0;
  bool _wind = false;
  Timer? _deadline;
  bool get _quick => widget.storage?.quickDevelopment ?? false;
  String get _delay => _quick ? '2 นาที' : '48 ชั่วโมง';

  void _scheduleDeadline() {
    _deadline?.cancel();
    if (!_lab || widget.storage == null) return;
    final due =
        _rolls
            .where((r) => r.state == RollState.developing)
            .map((r) => r.readyAtUtc!)
            .toList()
          ..sort();
    if (due.isEmpty) return;
    final wait = due.first.difference(DateTime.now());
    if (wait.isNegative) return;
    _deadline = Timer(wait + const Duration(milliseconds: 80), () {
      if (mounted &&
          _lab &&
          _foreground &&
          !_busy &&
          _error == null &&
          ModalRoute.of(context)?.isCurrent == true) {
        _run();
      }
    });
  }

  _Lens _lens = _Lens.idle;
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
  ({String roll, String token, Uint8List bytes, FilmLook look})? _pending;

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
          (_lab || (_onCamera && _active == null && _bag?.stock == 0)) &&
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
    if (!_busy && _pending == null && !_connected) _run();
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
    _deadline?.cancel();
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
      if (_error == null && !_connected) _run();
    } else {
      setState(_stop);
    }
  }

  Offset? _spot;
  double? _distance;
  double? _queuedDistance;
  bool _focusing = false;
  FocusDevice? get _focus =>
      widget.camera is FocusDevice ? widget.camera as FocusDevice : null;

  Future<void> _focusOn({Offset? spot, double? distance}) async {
    if (_busy || _focus == null || _lens != _Lens.live) return;
    if (_focusing) {
      if (distance != null) _queuedDistance = distance;
      return;
    }
    final generation = _generation;
    final lens = _focus!;
    setState(() => _focusing = true);
    try {
      if (distance != null) {
        await lens.focusLens(distance);
      } else {
        if (_distance != null) await lens.focusLens(null);
        if (generation != _generation) return;
        if (spot != null || _distance == null) await lens.focusAt(spot);
      }
      if (generation == _generation) {
        _distance = distance;
        _spot = spot;
      }
    } catch (_) {
      if (mounted && generation == _generation) {
        _queuedDistance = null;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('กล้องนี้ปรับโฟกัสตามที่เลือกไม่ได้')),
          );
      }
    } finally {
      if (mounted && generation == _generation) {
        setState(() => _focusing = false);
        final next = _queuedDistance;
        _queuedDistance = null;
        if (next != null) unawaited(_focusOn(distance: next));
      }
    }
  }

  void _stop() {
    _spot = null;
    _distance = null;
    _queuedDistance = null;
    _focusing = false;
    _generation++;
    _lens = _Lens.idle;
    unawaited(widget.camera.stop().catchError((Object _) {}));
  }

  Future<void> _open() async {
    if (!_foreground ||
        !_requested ||
        !_onCamera ||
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
      _bag = await widget.storage?.inventory();
      await _syncReminders();
      if (!_connected && _pending == null && _queued != null) {
        final id = _queued;
        _queued = null;
        if (_rolls.any((r) => r.id == id && r.submittedAtUtc != null)) {
          _tab = StudioTab.lab;
          _target = id;
          _requested = false;
        }
      }
      _scheduleDeadline();
      if (_lab && widget.storage != null) {
        _negatives = await widget.storage!.negativeRolls();
      }
      if (!mounted) return;
      if (_active?.state != RollState.shooting || !_onCamera) {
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
        if (!_connected &&
            _queued != null &&
            _pending == null &&
            _error == null) {
          unawaited(_run());
        }
        if (_foreground &&
            _requested &&
            _onCamera &&
            _error == null &&
            _lens == _Lens.idle &&
            _active?.state == RollState.shooting) {
          unawaited(_open());
        }
      }
    }
  }

  void _enter() => _run(() async {
    _tab = StudioTab.camera;
    _requested = true;
    _lens = _Lens.idle;
    if (_active == null) {
      _wind = false;
      await widget.store.start();
    }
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
        look: FilmLook(_film, _light),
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
        final lab = widget.storage;
        if (lab == null) {
          await widget.store.capture(photo.roll, photo.token, photo.bytes);
        } else {
          await lab.capture(
            photo.roll,
            photo.token,
            photo.bytes,
            look: photo.look,
          );
        }
      } on AssetCorrupt {
        _pending = null;
        rethrow;
      }
    }
    _pending = null;
    _wind = true;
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
            '${remaining > 0 ? 'ช่องที่เหลือ $remaining ช่องจะใช้ไม่ได้อีก\n' : ''}ปิดม้วนแล้วรอ $_delay จึงจะรับซองได้',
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
      _wind = false;
      _requested = false;
      _tab = StudioTab.lab;
    });
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _onCamera,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _select(StudioTab.camera);
    },
    child: Scaffold(
      bottomNavigationBar: StudioBar(
        tab: _tab,
        hasLibrary: widget.storage != null,
        onSelect: _canNavigate ? _select : null,
      ),
      body: _page(),
    ),
  );

  Widget _page() {
    final lab = widget.storage;
    if (lab != null && _error == null) {
      switch (_tab) {
        case StudioTab.shop:
          return _bag == null
              ? const Center(child: CircularProgressIndicator())
              : FilmShop(lab: lab, initial: _bag!);
        case StudioTab.albums:
          return AlbumsPage(lab: lab);
        case StudioTab.receive:
          return TransferPage(
            lab: lab,
            onConnection: (value) {
              _connected = value;
              if (!value && _queued != null) _run();
            },
          );
        case StudioTab.lab:
        case StudioTab.camera:
          break;
      }
    }
    final roll = _active;
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    if (landscape &&
        _onCamera &&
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
                      Text(
                        '${roll.count}/12',
                        style: const TextStyle(fontSize: 22, color: _rust),
                      ),
                      const SizedBox(height: 12),
                      _shutter(),
                      _filmButton(),
                      _lightControls(),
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
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: const SizedBox.square(
                        dimension: 36,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage('assets/brand/mark.png'),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'After the Click',
                        style: TextStyle(
                          fontFamily: 'serif',
                          fontWeight: FontWeight.bold,
                          fontSize: 23,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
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

  final _finderKey = GlobalKey();
  Widget _viewfinder() => Container(
    decoration: BoxDecoration(
      color: _ink,
      borderRadius: BorderRadius.circular(17),
    ),
    padding: const EdgeInsets.all(7),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(11),
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Center(
              child: ColorFiltered(
                colorFilter: ColorFilter.matrix(FilmLook(_film, _light).matrix),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: _focus == null
                      ? null
                      : (event) {
                          final box =
                              _finderKey.currentContext?.findRenderObject()
                                  as RenderBox?;
                          if (box == null) return;
                          final p = box.globalToLocal(event.globalPosition);
                          _focusOn(
                            spot: Offset(
                              (p.dx / box.size.width).clamp(0, 1),
                              (p.dy / box.size.height).clamp(0, 1),
                            ),
                          );
                        },
                  child: Stack(
                    key: _finderKey,
                    alignment: Alignment.center,
                    children: [
                      widget.camera.preview(),
                      if (_spot != null)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(painter: SpotMark(_spot!)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const Positioned.fill(
              child: IgnorePointer(child: CustomPaint(painter: FinderMarks())),
            ),
            if (_focus != null)
              Positioned(
                top: 18,
                left: 18,
                right: 18,
                child: LensRing(
                  enabled: !_busy,
                  manual: _focus!.manualFocus,
                  value: _distance,
                  reset: () => _focusOn(),
                  change: (value) => _focusOn(distance: value),
                ),
              ),
            if (_wind)
              const Positioned(
                bottom: 16,
                child: ColoredBox(
                  color: Color(0xcc191916),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Text(
                      'ขึ้นฟิล์มเพื่อถ่ายต่อ',
                      style: TextStyle(color: _paper),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _shutter() => ReleaseButton(
    wind: _wind,
    action: _busy || _focusing
        ? null
        : _wind
        ? () {
            HapticFeedback.selectionClick();
            setState(() => _wind = false);
          }
        : _shoot,
  );

  Widget _filmButton() => TextButton(
    onPressed: _busy
        ? null
        : () async {
            final selected = await pickFilm(context, _film);
            if (selected != null && mounted) {
              HapticFeedback.selectionClick();
              setState(() => _film = selected);
            }
          },
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 24,
          decoration: BoxDecoration(
            color: Color(_film.ink),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Icon(
            Icons.local_movies_outlined,
            color: _paper,
            size: 19,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _film.name,
          style: const TextStyle(
            fontFamily: 'serif',
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: _ink,
          ),
        ),
        const Text('โทนฟิล์ม', style: TextStyle(fontSize: 12, color: _ink)),
      ],
    ),
  );

  Widget _lightControls() => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      IconButton(
        tooltip: 'ลดความสว่าง',
        onPressed: _busy || _light <= -2
            ? null
            : () => setState(() => _light--),
        icon: const Icon(Icons.remove),
      ),
      Flexible(
        child: Semantics(
          label: 'ความสว่าง $_light',
          child: FittedBox(
            child: Row(
              children: [
                for (var i = -2; i <= 2; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 7),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 3,
                          height: i == _light ? 14 : 7,
                          color: i == _light ? _rust : _ink,
                        ),
                        Text(
                          i > 0 ? '+$i' : '$i',
                          style: imprint.copyWith(
                            color: i == _light ? _rust : _ink,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      IconButton(
        tooltip: 'เพิ่มความสว่าง',
        onPressed: _busy || _light >= 2 ? null : () => setState(() => _light++),
        icon: const Icon(Icons.add),
      ),
    ],
  );

  Widget _sendButton(int count) => OutlinedButton(
    onPressed: !_busy && count > 0 ? _submit : null,
    child: const Text('ส่งล้าง'),
  );

  List<Widget> _cameraView(Roll? roll) {
    final count = roll?.count ?? 0;
    final full = count == Roll.exposures;
    final live = _lens == _Lens.live;
    final height = MediaQuery.sizeOf(context).height;
    return [
      const SizedBox(height: 9),
      if (live) ...[
        FrameMeter(count),
        const SizedBox(height: 14),
        SizedBox(
          height: (height - 444).clamp(220, 550).toDouble(),
          child: _viewfinder(),
        ),
        _lightControls(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: _filmButton()),
            _shutter(),
            Expanded(
              child: TextButton(
                onPressed: !_busy && count > 0 ? _submit : null,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.mail_outline, size: 26),
                    SizedBox(height: 6),
                    Text('ส่งล้าง', style: TextStyle(fontSize: 16)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            _busy
                ? 'กำลังเก็บภาพ…'
                : _wind
                ? 'แตะลูกศรเพื่อขึ้นฟิล์ม'
                : 'ดูรูปได้หลังเปิดซองเท่านั้น',
            style: const TextStyle(color: Color(0xff665542)),
          ),
        ),
      ] else if (_lens == _Lens.starting || (_busy && roll == null))
        const LinearProgressIndicator()
      else ...[
        Row(
          children: [
            Expanded(
              child: Text(
                'ROLL  /  ${(_rolls.length + (roll == null ? 1 : 0)).toString().padLeft(2, '0')}',
                style: imprint,
              ),
            ),
            Text(
              _quick ? 'DEBUG  ·  2 MIN' : '12 EXP  ·  48 H',
              style: imprint.copyWith(color: _rust),
            ),
          ],
        ),
        if (_bag != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              'กระเป๋าฟิล์ม  ${_bag!.stock}/${_bag!.bag} ม้วน',
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 14),
        Transform.rotate(
          angle: -.023,
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
            decoration: const BoxDecoration(
              color: Color(0xfffffbef),
              boxShadow: [
                BoxShadow(
                  color: Color(0x3327160e),
                  offset: Offset(1, 4),
                  blurRadius: 8,
                ),
              ],
            ),
            child: const AspectRatio(
              aspectRatio: 350 / 232,
              child: RepaintBoundary(child: CustomPaint(painter: Postcard())),
            ),
          ),
        ),
        const SizedBox(height: 23),
        Text(
          full
              ? 'หมดม้วนพอดี'
              : count > 0
              ? 'กลับมาถ่ายต่อกัน'
              : 'วันนี้อยากเก็บอะไรไว้',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 27,
            height: 1.32,
            color: _ink,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          full
              ? 'ครบ 12 รูปแล้ว ส่งล้างแล้วแวะมารับซองในอีก $_delay'
              : count > 0
              ? 'เหลือ ${12 - count} ช่อง จะถ่ายต่อหรือส่งล้างเลยก็ได้'
              : 'ฟิล์มหนึ่งม้วนเก็บได้ 12 รูป ถ่ายแล้วดูย้อนหลังหรือถ่ายแก้ไม่ได้ ส่งล้างแล้วรอ $_delay',
          style: const TextStyle(fontSize: 16, height: 1.5),
        ),
        const SizedBox(height: 17),
        if (roll != null) ...[FrameMeter(count), const SizedBox(height: 16)],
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
        if (!full)
          SizedBox(
            height: 56,
            child: FilledButton.icon(
              onPressed: _busy
                  ? null
                  : roll == null && _bag?.stock == 0
                  ? () => _select(StudioTab.shop)
                  : _enter,
              icon: const Icon(Icons.camera_alt_outlined),
              label: Text(
                roll == null
                    ? _bag?.stock == 0
                          ? 'ฟิล์มหมด · ไปร้านฟิล์ม'
                          : 'เริ่มม้วนใหม่'
                    : count == 0
                    ? 'เปิดกล้อง'
                    : 'ถ่ายต่อ',
              ),
            ),
          ),
        if (count > 0) ...[const SizedBox(height: 10), _sendButton(count)],
        const SizedBox(height: 18),
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lock_outline, size: 17, color: Color(0xff665542)),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'รูปอยู่ในเครื่องจนกว่าจะเลือกส่งให้เพื่อน หากถอนแอปหรือทำเครื่องหาย ข้อมูลอาจหายถาวร',
                style: TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: Color(0xff665542),
                ),
              ),
            ),
          ],
        ),
      ],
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
  ];

  String _date(DateTime value) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${value.day}/${value.month}/${value.year}  ${two(value.hour)}:${two(value.minute)} น.';
  }
}
