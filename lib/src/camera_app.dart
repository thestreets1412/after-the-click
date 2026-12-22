import 'dart:async';
import 'dart:io' show FileSystemException;
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'camera_device.dart';
import 'shooting_controls.dart';
import 'shutter_hardware.dart';
import 'seven_date.dart';
import 'film.dart';
import 'camera_controls.dart';
import 'postcard.dart';
import 'domain.dart';
import 'envelope_dialog.dart';
import 'files.dart' show AssetCorrupt;
import 'lab.dart';
import 'shop.dart';
import 'studio_bar.dart';
import 'transfer_page.dart';
import 'albums_page.dart';
import 'lab_panel.dart';
import 'reminders.dart';
import 'language.dart';
import 'studio_sheet.dart';
import 'studio_theme.dart';
import 'welcome.dart';
import 'backup_page.dart';
import 'storage_page.dart';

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
  CameraApp({
    super.key,
    required this.camera,
    required LocalLab lab,
    this.preferences,
  }) : storage = lab,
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
  }) : storage = null,
       preferences = null;
  final StudioPreferences? preferences;

  final LocalLab? storage;
  final CameraDevice camera;
  final CameraStore store;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<String>(
    valueListenable: language,
    builder: (_, code, _) => MaterialApp(
      locale: Locale(code),
      supportedLocales: const [Locale('th'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      title: 'After the Click',
      debugShowCheckedModeBanner: false,
      theme: studioTheme(),
      home: _Studio(camera, store, storage, preferences),
    ),
  );
}

class _Studio extends StatefulWidget {
  const _Studio(this.camera, this.store, this.storage, this.preferences);
  final StudioPreferences? preferences;
  final LocalLab? storage;
  final CameraDevice camera;
  final CameraStore store;

  @override
  State<_Studio> createState() => _StudioState();
}

enum _Lens { idle, starting, live, denied, failed }

class _StudioState extends State<_Studio> with WidgetsBindingObserver {
  late bool _tour = widget.preferences?.showWelcome ?? false;

  Future<void> _savePreferences() async {
    try {
      await widget.preferences!.save();
    } on FileSystemException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(
                'บันทึกการตั้งค่าไม่ได้ กรุณาตรวจพื้นที่ว่าง',
                'Settings could not be saved. Check free space.',
              ),
            ),
          ),
        );
      }
    }
  }

  void _language() {
    language.value = isEnglish ? 'th' : 'en';
    unawaited(_savePreferences());
    if (!_busy) _run();
  }

  void _finishTour() {
    setState(() => _tour = false);
    widget.preferences!.showWelcome = false;
    unawaited(_savePreferences());
  }

  Future<void> _settingsSheet() async {
    final prefs = widget.preferences!;
    final action = await studioSheet<String>(
      context,
      title: tr('ตั้งค่าและคู่มือ', 'Settings & guide'),
      icon: Icons.tune,
      content: (sheet) => [
        StudioLabel(tr('กล้อง', 'Camera')),
        for (final sound in [true, false])
          StatefulBuilder(
            builder: (_, refresh) => StudioChoice(
              leading: Icon(sound ? Icons.volume_up_outlined : Icons.vibration),
              title: sound
                  ? tr('เสียงชัตเตอร์และขึ้นฟิล์ม', 'Shutter and film sounds')
                  : tr('แรงสั่นกล้อง', 'Camera vibration'),
              toggled: sound ? prefs.cameraSound : prefs.vibration,
              onTap: () {
                refresh(() {
                  if (sound) {
                    prefs.cameraSound = !prefs.cameraSound;
                  } else {
                    prefs.vibration = !prefs.vibration;
                  }
                });
                unawaited(_savePreferences());
              },
            ),
          ),
        StudioLabel(tr('แอปและคลังรูป', 'App & library')),
        StudioChoice(
          leading: const Icon(Icons.language),
          title: tr('ภาษา', 'Language'),
          detail: isEnglish ? 'ภาษาไทย' : 'English',
          onTap: () => Navigator.pop(sheet, 'language'),
        ),
        StudioChoice(
          leading: const Icon(Icons.lock_outline),
          title: tr('สำรองและกู้คืน', 'Backup & restore'),
          onTap: () => Navigator.pop(sheet, 'backup'),
        ),
        StudioChoice(
          leading: const Icon(Icons.storage_outlined),
          title: tr('พื้นที่จัดเก็บ', 'Storage'),
          onTap: () => Navigator.pop(sheet, 'storage'),
        ),
        StudioLabel(tr('คู่มือม้วนแรก', 'First roll guide')),
        StudioChoice(
          leading: const Icon(Icons.mail_outline),
          title: tr('เปิดซองตัวอย่าง', 'Explore sample envelope'),
          detail: tr(
            'ลองพลิกรูปและส่องเนกาทีฟโดยไม่ใช้ฟิล์ม',
            'Try prints and negatives without using film',
          ),
          onTap: () => Navigator.pop(sheet, 'sample'),
        ),
        const SizedBox(height: 10),
        DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xfff6e4c5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              for (final step in [
                _pocket
                    ? tr(
                        'ถ่ายได้ 12 รูปต่อม้วน Pocket 90 ขึ้นฟิล์มให้อัตโนมัติ',
                        'Pocket 90 advances automatically after each of your 12 shots.',
                      )
                    : tr(
                        'เริ่มม้วนใหม่ ถ่ายได้ 12 รูป ขึ้นฟิล์มหลังถ่ายแต่ละครั้ง',
                        'Start a 12-shot roll. Wind the film after each shot.',
                      ),
                tr(
                  'ส่งล้างได้แม้ถ่ายไม่ครบ รอ $_delay แล้วไปรับซองที่แล็บ',
                  'Send even a partial roll to the lab. Collect it after $_delay.',
                ),
                tr(
                  'เปิดซอง แตะสองครั้งเพื่อพลิกรูป แล้วเลือกย้ายเข้าอัลบั้ม',
                  'Open the envelope, double-tap to flip a print and move it into an album.',
                ),
              ].indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '0${step.$1 + 1}',
                        style: const TextStyle(
                          color: studioRust,
                          fontFamily: 'Pridi',
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          step.$2,
                          style: const TextStyle(
                            color: studioPetrol,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
    if (!mounted || action == null) return;
    if (action == 'language') {
      _language();
      return;
    }
    _requested = false;
    if (_lens != _Lens.idle) _stop();
    if (action == 'backup' || action == 'storage') {
      setState(() {});
      final restored = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => action == 'backup'
              ? BackupPage(lab: widget.storage!)
              : StoragePage(lab: widget.storage!),
        ),
      );
      if (!mounted) return;
      if (restored == true) {
        _target = null;
        _wind = false;
        _tab = StudioTab.lab;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('กู้คืนคลังรูปแล้ว', 'Library restored'))),
        );
      }
      await _run();
      return;
    }
    setState(() => _tour = true);
  }

  Inventory? _bag;
  CollectionInfo? _collection;
  bool get _pocket => _collection?.pocket90 == true;
  bool get _lockedTone => _active?.bangkok == true;
  Film get _effectiveFilm => _lockedTone ? Film.bangkok : _film;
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
          SnackBar(
            content: Text(
              tr(
                'ปิดการเชื่อมต่อก่อนเปลี่ยนหน้า เพื่อไม่ให้การรับรูปขาดช่วง',
                'Disconnect before switching tabs to avoid interrupting the transfer.',
              ),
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
  String get _delay =>
      _quick ? tr('2 นาที', '2 minutes') : tr('48 ชั่วโมง', '48 hours');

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
          SnackBar(
            content: Text(
              tr(
                'ยังไม่ได้รับสิทธิ์แจ้งเตือน รับซองที่แล็บได้ตามเดิม',
                'Notifications are off. Collect your envelope at the lab.',
              ),
            ),
          ),
        );
      }
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(
                'เปลี่ยนการแจ้งเตือนไม่สำเร็จ',
                'Could not update notifications',
              ),
            ),
          ),
        );
      }
    }
  });

  @override
  void dispose() {
    _hardware.dispose();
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
    if (_busy || _counting || _focus == null || _lens != _Lens.live) return;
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
            SnackBar(
              content: Text(
                tr(
                  'กล้องนี้ปรับโฟกัสตามที่เลือกไม่ได้',
                  'This camera cannot focus at that setting.',
                ),
              ),
            ),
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
    _cancelTimer();
    _hardware.arm(false);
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
      _collection = await widget.storage?.collection();
      if (_pocket) _wind = false;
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
      _error = _pending == null
          ? tr(
              'ทำรายการไม่สำเร็จ ลองตรวจสถานะอีกครั้ง',
              'Something went wrong. Check status and try again.',
            )
          : tr(
              'ยังยืนยันการบันทึกไม่ได้ ตรวจพื้นที่ว่างแล้วลองบันทึกรูปเดิมอีกครั้ง',
              'Save unconfirmed. Check free space and retry saving this shot.',
            );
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

  late final ShutterHardware _hardware = ShutterHardware(_hardwarePress);
  late bool _grid = widget.preferences?.grid ?? false;
  late String _stamp = widget.preferences?.stamp ?? 'off';
  int _seconds = 0;
  int _remaining = 0;
  Timer? _countdown;
  bool get _counting => _countdown != null;
  bool get _adjustable => !_busy && !_counting && !_focusing;
  LensControls? get _lenses =>
      widget.camera is LensControls ? widget.camera as LensControls : null;

  void _feedback({required bool wind}) => _hardware.feedback(
    sound: widget.preferences?.cameraSound ?? true,
    vibration: widget.preferences?.vibration ?? true,
    wind: wind,
  );

  void _cancelTimer() {
    _countdown?.cancel();
    _countdown = null;
    _remaining = 0;
  }

  void _hardwarePress() {
    if (!mounted ||
        !_foreground ||
        _lens != _Lens.live ||
        ModalRoute.of(context)?.isCurrent != true ||
        _wind ||
        !_adjustable) {
      return;
    }
    _release();
  }

  void _release() {
    if (!_adjustable || !_foreground || _lens != _Lens.live || _wind) return;
    if (_seconds == 0) {
      _shoot();
      return;
    }
    setState(() {
      _remaining = _seconds;
      _countdown = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) return;
        if (timer.tick < _seconds) {
          setState(() => _remaining = _seconds - timer.tick);
          return;
        }
        setState(_cancelTimer);
        if (_foreground &&
            _onCamera &&
            ModalRoute.of(context)?.isCurrent == true) {
          _shoot();
        }
      });
    });
  }

  Future<void> _changeLens({String? flash}) async {
    final lens = _lenses;
    if (lens == null || !_adjustable || _lens != _Lens.live) return;
    final generation = _generation;
    await _run(() async {
      try {
        if (flash == null) {
          _spot = null;
          _distance = null;
          _queuedDistance = null;
          await lens.switchLens();
        } else {
          await lens.setFlash(flash);
        }
      } catch (_) {
        if (!mounted || _generation != generation) return;
        if (flash == null && !lens.canSwitch) {
          _stop();
          _requested = false;
          _lens = _Lens.failed;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              flash == null
                  ? tr(
                      'สลับกล้องไม่ได้ ลองอีกครั้ง',
                      'Could not switch cameras. Try again.',
                    )
                  : tr(
                      'กล้องนี้ใช้แฟลชโหมดนี้ไม่ได้',
                      'Flash mode unavailable on this camera.',
                    ),
            ),
          ),
        );
      }
    });
  }

  Widget _tools() {
    final lens = _lenses;
    return ShootingControls(
      seconds: _seconds,
      grid: _grid,
      stamp: _stamp,
      flash: lens != null && lens.flashAvailable ? lens.flashMode : null,
      front: lens != null && lens.canSwitch ? lens.frontFacing : null,
      enabled: _adjustable,
      onTimer: (v) => setState(() => _seconds = v),
      onFlash: (v) => _changeLens(flash: v),
      onSwitch: () => _changeLens(),
      onGrid: () {
        setState(() => _grid = !_grid);
        widget.preferences?.grid = _grid;
        if (widget.preferences != null) unawaited(_savePreferences());
      },
      onStamp: (v) {
        setState(() => _stamp = v);
        widget.preferences?.stamp = v;
        if (widget.preferences != null) unawaited(_savePreferences());
      },
    );
  }

  FilmLook get _look => FilmLook.capture(
    _effectiveFilm,
    _light,
    stamp: _stamp == 'off' ? null : DateTime.now(),
    buddhist: _stamp == 'be',
  );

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
      final look = _look;
      try {
        await widget.storage?.checkCaptureSpace();
      } on FileSystemException {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                tr(
                  'พื้นที่ไม่พอ กรุณาเพิ่มพื้นที่ก่อนถ่าย',
                  'Free up space before taking a photo.',
                ),
              ),
            ),
          );
        }
        return;
      }
      if (!mounted || _lens != _Lens.live) return;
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
        look: look,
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
    _wind = !_pocket;
    if (mounted && _foreground) {
      _feedback(wind: false);
      if (_pocket && (_active?.count ?? 0) < Roll.exposures - 1) {
        // Keep the release locked until the advance finishes, including
        // hardware button repeats. This never initiates a second exposure.
        await Future<void>.delayed(const Duration(milliseconds: 300));
        if (mounted && _foreground) _feedback(wind: true);
      }
    }
  }

  void _submit() {
    final roll = _active;
    if (roll == null || roll.count == 0 || _pending != null || _busy) return;
    _run(() async {
      final lab = widget.storage;
      final order = await showDialog<EnvelopeOrder>(
        context: context,
        builder: (_) => EnvelopeDialog(
          count: roll.count,
          delay: _delay,
          allowSchedule: lab != null,
        ),
      );
      if (order == null || !mounted) return;
      if (lab != null && order.openAtUtc != null) {
        await lab.submit(
          roll.id,
          openAtUtc: order.openAtUtc,
          letter: order.letter,
        );
      } else {
        await widget.store.submit(roll.id);
      }
      _wind = false;
      _requested = false;
      _tab = StudioTab.lab;
    });
  }

  @override
  Widget build(BuildContext context) {
    _hardware.arm(
      _foreground &&
          !_tour &&
          _onCamera &&
          _lens == _Lens.live &&
          ModalRoute.isCurrentOf(context) == true,
    );
    return _tour
        ? WelcomePage(
            english: isEnglish,
            onLanguage: _language,
            onDone: _finishTour,
          )
        : PopScope(
            canPop: _onCamera && !_counting,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && _counting) {
                setState(_cancelTimer);
                return;
              }
              if (!didPop) _select(StudioTab.camera);
            },
            child: StudioScaffold(
              bar: StudioBar(
                tab: _tab,
                hasLibrary: widget.storage != null,
                onSelect: _canNavigate ? _select : null,
              ),
              child: _page(),
            ),
          );
  }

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
        _lens != _Lens.live &&
        MediaQuery.sizeOf(context).width >= 540) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 940),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 6, 8, 14),
                      child: Column(
                        children: [
                          _masthead(),
                          const Divider(color: _ink),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: SizedBox(width: 400, child: _postcard()),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _cameraView(roll, wide: true),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    if (landscape &&
        _onCamera &&
        _error == null &&
        _lens == _Lens.live &&
        roll != null) {
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    _tools(),
                    Expanded(child: _viewfinder()),
                  ],
                ),
              ),
              SizedBox(
                width: 176,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      if (_pocket)
                        PocketMeter(roll.count)
                      else
                        Text(
                          '${roll.count}/12',
                          style: const TextStyle(fontSize: 22, color: _rust),
                        ),
                      const SizedBox(height: 5),
                      _shutter(),
                      _filmButton(compact: true),
                      _lightControls(compact: true),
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
            constraints: BoxConstraints(
              maxWidth:
                  MediaQuery.orientationOf(context) == Orientation.landscape
                  ? 1000
                  : 580,
            ),
            child: ListView(
              key: ValueKey((_lab, _target)),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                _masthead(),
                const Divider(color: _ink),
                if (_error != null) ...[
                  Text(_error!, style: const TextStyle(color: _rust)),
                  FilledButton(
                    onPressed: _busy
                        ? null
                        : () => _run(_pending == null ? null : _save),
                    child: Text(
                      _pending == null
                          ? tr('ตรวจสถานะ', 'Check status')
                          : tr('ลองบันทึกอีกครั้ง', 'Retry saving'),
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
      color: _pocket ? pocketGreen : _ink,
      borderRadius: BorderRadius.circular(_pocket ? 26 : 17),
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
                colorFilter: ColorFilter.matrix(_look.matrix),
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
                      if (_grid)
                        const Positioned.fill(
                          child: IgnorePointer(
                            child: CustomPaint(
                              painter: FinderMarks(grid: true),
                            ),
                          ),
                        ),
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
            if (!_grid)
              const Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: FinderMarks()),
                ),
              ),
            if (_focus != null)
              Positioned(
                top: 18,
                left: 18,
                right: 18,
                child: LensRing(
                  enabled: !_busy && !_counting,
                  manual: _focus!.manualFocus,
                  value: _distance,
                  reset: () => _focusOn(),
                  change: (value) => _focusOn(distance: value),
                ),
              ),
            if (_stamp != 'off')
              Positioned(
                bottom: 10,
                right: 14,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0x880f0a05),
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 3,
                      ),
                      child: SevenDate(text: _look.stampText!),
                    ),
                  ),
                ),
              ),
            if (_counting)
              Center(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    ' $_remaining ',
                    style: const TextStyle(
                      color: _paper,
                      fontSize: 48,
                      backgroundColor: Color(0x99000000),
                    ),
                  ),
                ),
              ),
            if (_wind)
              Positioned(
                bottom: 16,
                child: ColoredBox(
                  color: Color(0xcc191916),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Text(
                      tr('ขึ้นฟิล์มเพื่อถ่ายต่อ', 'Wind to continue'),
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

  Widget _shutter() => _counting
      ? SizedBox.square(
          dimension: 78,
          child: IconButton.filled(
            tooltip: tr('ยกเลิกตั้งเวลา', 'Cancel timer'),
            onPressed: () => setState(_cancelTimer),
            icon: const Icon(Icons.close, size: 32),
          ),
        )
      : ReleaseButton(
          pocket: _pocket,
          wind: _wind,
          action: _busy || _focusing
              ? null
              : _wind
              ? () {
                  _feedback(wind: true);
                  setState(() => _wind = false);
                }
              : _release,
        );

  Widget _filmButton({bool compact = false}) => TextButton(
    onPressed: _busy || _counting || _lockedTone
        ? null
        : () async {
            final selected = await pickFilm(context, _film);
            if (selected != null && mounted) {
              if (widget.preferences?.vibration ?? true) {
                HapticFeedback.selectionClick();
              }
              setState(() => _film = selected);
            }
          },
    child: compact
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _lockedTone ? Icons.lock_outline : Icons.local_movies_outlined,
                color: Color(_effectiveFilm.ink),
                size: 19,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  _effectiveFilm.name,
                  style: const TextStyle(
                    fontFamily: 'serif',
                    color: _ink,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 24,
                decoration: BoxDecoration(
                  color: Color(_effectiveFilm.ink),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Icon(
                  _lockedTone
                      ? Icons.lock_outline
                      : Icons.local_movies_outlined,
                  color: _paper,
                  size: 19,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _effectiveFilm.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'serif',
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: _ink,
                ),
              ),
              Text(
                _lockedTone
                    ? tr('ตลอดม้วน', 'Whole roll')
                    : tr('โทนฟิล์ม', 'Film tone'),
                style: TextStyle(fontSize: 12, color: _ink),
              ),
            ],
          ),
  );

  Widget _lightControls({bool compact = false}) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      IconButton(
        tooltip: tr('ลดความสว่าง', 'Darker'),
        onPressed: _busy || _counting || _light <= -2
            ? null
            : () => setState(() => _light--),
        icon: const Icon(Icons.remove),
      ),
      Flexible(
        child: Semantics(
          label: tr('ความสว่าง $_light', 'Exposure $_light'),
          child: compact
              ? Text(
                  'EV ${_light > 0 ? '+' : ''}$_light',
                  style: imprint.copyWith(color: _rust),
                )
              : FittedBox(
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
        tooltip: tr('เพิ่มความสว่าง', 'Brighter'),
        onPressed: _busy || _counting || _light >= 2
            ? null
            : () => setState(() => _light++),
        icon: const Icon(Icons.add),
      ),
    ],
  );

  Widget _sendButton(int count) => OutlinedButton(
    onPressed: !_busy && !_counting && count > 0 ? _submit : null,
    child: Text(tr('ส่งล้าง', 'Develop')),
  );

  Widget _masthead() => Row(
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
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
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
      ),
      if (widget.preferences != null)
        IconButton(
          key: const ValueKey('studio-settings'),
          tooltip: tr('ตั้งค่าและคู่มือ', 'Settings & guide'),
          icon: const Icon(Icons.settings_outlined),
          onPressed: _canNavigate && !_counting ? _settingsSheet : null,
        ),
    ],
  );

  Widget _postcard() => Transform.rotate(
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
  );

  List<Widget> _cameraView(Roll? roll, {bool wide = false}) {
    final count = roll?.count ?? 0;
    final full = count == Roll.exposures;
    final live = _lens == _Lens.live;
    final height = MediaQuery.sizeOf(context).height;
    return [
      const SizedBox(height: 9),
      if (live) ...[
        if (_pocket) PocketMeter(count) else FrameMeter(count),
        const SizedBox(height: 6),
        _tools(),
        const SizedBox(height: 6),
        SizedBox(
          height: (height - 490).clamp(220, 550).toDouble(),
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
                onPressed: !_busy && !_counting && count > 0 ? _submit : null,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.mail_outline, size: 26),
                    SizedBox(height: 6),
                    Text(
                      tr('ส่งล้าง', 'Develop'),
                      style: TextStyle(fontSize: 16),
                    ),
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
                ? tr('กำลังเก็บภาพ…', 'Saving…')
                : _wind
                ? tr('แตะลูกศรเพื่อขึ้นฟิล์ม', 'Tap the arrow to wind')
                : _pocket
                ? tr(
                    'ขึ้นฟิล์มอัตโนมัติ · ดูรูปได้หลังเปิดซอง',
                    'Auto advance · View after opening',
                  )
                : tr(
                    'ดูรูปได้หลังเปิดซองเท่านั้น',
                    'View photos after opening the envelope',
                  ),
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
              tr(
                'กระเป๋าฟิล์ม  ${_bag!.stock}/${_bag!.bag} ม้วน',
                'Film bag  ${_bag!.stock}/${_bag!.bag} rolls',
              ),
              textAlign: TextAlign.center,
            ),
          ),
        if (_collection?.unlocked == true)
          TextButton.icon(
            onPressed: _canNavigate ? () => _select(StudioTab.shop) : null,
            icon: const Icon(Icons.camera_alt_outlined, size: 18),
            label: Text(
              [
                _pocket ? 'Pocket 90' : 'Classic',
                if (roll?.bangkok ?? _collection!.nextBangkok)
                  tr('Bangkok 1998 ทั้งม้วน', 'Bangkok 1998 whole roll')
                else
                  tr('เลือกโทนต่อภาพ', 'Tone per shot'),
              ].join('  ·  '),
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 14),
        if (!wide) ...[_postcard(), const SizedBox(height: 23)],
        Text(
          full
              ? tr('หมดม้วนพอดี', 'End of the roll')
              : count > 0
              ? tr('กลับมาถ่ายต่อกัน', 'Pick up where you left off')
              : tr('วันนี้อยากเก็บอะไรไว้', 'What will you remember today?'),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: wide ? 22 : 27,
            height: 1.32,
            color: _ink,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          full
              ? tr(
                  'ครบ 12 รูปแล้ว ส่งล้างแล้วแวะมารับซองในอีก $_delay',
                  'All 12 frames exposed. Send to the lab and collect after $_delay.',
                )
              : count > 0
              ? tr(
                  'เหลือ ${12 - count} ช่อง จะถ่ายต่อหรือส่งล้างเลยก็ได้',
                  '${12 - count} frames left. Keep shooting or send to the lab.',
                )
              : tr(
                  'ฟิล์มหนึ่งม้วนเก็บได้ 12 รูป ถ่ายแล้วดูย้อนหลังหรือถ่ายแก้ไม่ได้ ส่งล้างแล้วรอ $_delay',
                  '12 shots per roll. No previews or retakes. Developing takes $_delay after you send the roll.',
                ),
          style: const TextStyle(fontSize: 16, height: 1.5),
        ),
        const SizedBox(height: 17),
        if (roll != null) ...[
          if (_pocket) PocketMeter(count) else FrameMeter(count),
          const SizedBox(height: 16),
        ],
        if (_lens == _Lens.denied || _lens == _Lens.failed) ...[
          Text(
            _lens == _Lens.denied
                ? tr(
                    'กรุณาอนุญาตให้ใช้กล้องเพื่อถ่ายรูป',
                    'Allow camera access to take a photo.',
                  )
                : tr(
                    'เปิดกล้องไม่ได้ โปรดลองอีกครั้ง',
                    'Camera unavailable. Try again.',
                  ),
          ),
          TextButton(
            onPressed: _busy ? null : _settings,
            child: Text(tr('เปิดการตั้งค่า', 'Open settings')),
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
                          ? tr(
                              'ฟิล์มหมด · ไปร้านฟิล์ม',
                              'Out of film · Visit shop',
                            )
                          : tr('เริ่มม้วนใหม่', 'Start a new roll')
                    : count == 0
                    ? tr('เปิดกล้อง', 'Open camera')
                    : tr('ถ่ายต่อ', 'Keep shooting'),
              ),
            ),
          ),
        if (count > 0) ...[const SizedBox(height: 10), _sendButton(count)],
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lock_outline, size: 17, color: Color(0xff665542)),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                tr(
                  'รูปอยู่ในเครื่องจนกว่าจะเลือกส่งให้เพื่อน หากถอนแอปหรือทำเครื่องหาย ข้อมูลอาจหายถาวร',
                  'Photos stay here until you give them to a friend. Losing this device or deleting the app may erase them permanently.',
                ),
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
    Text(
      tr('แล็บ', 'Lab'),
      style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
    ),
    const SizedBox(height: 16),
    if (_rolls.every((r) => r.submittedAtUtc == null))
      Text(tr('ยังไม่มีม้วนที่ส่งล้าง', 'No rolls at the lab yet')),
    for (final (i, roll) in _rolls.indexed.toList().reversed)
      if (roll.submittedAtUtc != null) ...[
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.mail_outline, color: _rust),
          title: Text(
            tr(
              'ม้วนที่ ${i + 1} · ${roll.count} รูป',
              'Roll ${i + 1} · ${roll.count} photos',
            ),
          ),
          subtitle: Text(switch (roll.state) {
            RollState.developing => tr(
              'กำลังล้าง · รับได้ ${_date(roll.readyAtUtc!.toLocal())}',
              'Developing · Ready ${_date(roll.readyAtUtc!.toLocal())}',
            ),
            RollState.ready => tr('พร้อมรับซอง', 'Ready for pickup'),
            RollState.sealed => tr('รับซองแล้ว', 'Collected'),
            RollState.opened => tr('เปิดซองแล้ว', 'Opened'),
            _ => '',
          }),
        ),
        const Divider(),
      ],
  ];

  String _date(DateTime value) {
    String two(int n) => n.toString().padLeft(2, '0');
    return tr(
      '${value.day}/${value.month}/${value.year}  ${two(value.hour)}:${two(value.minute)} น.',
      '${value.day}/${value.month}/${value.year}  ${two(value.hour)}:${two(value.minute)}',
    );
  }
}
