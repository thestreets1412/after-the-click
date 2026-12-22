import 'package:material_ui/material_ui.dart';

import 'bangkok_art.dart';
import 'film.dart';
import 'lab.dart';
import 'language.dart';
import 'welcome_art.dart';

const _forest = Color(0xff26463f);
const _paper = Color(0xfffff5db);
const _rust = Color(0xff994529);
const _headline = TextStyle(
  fontFamily: 'Pridi',
  fontSize: 20,
  fontWeight: FontWeight.bold,
);

class CabinetLayout extends StatelessWidget {
  const CabinetLayout({
    super.key,
    required this.preview,
    required this.choices,
  });
  final List<Widget> preview;
  final List<Widget> choices;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1000),
      child: LayoutBuilder(
        builder: (context, constraints) {
          Widget panel(List<Widget> children, String id) =>
              SingleChildScrollView(
                key: PageStorageKey(id),
                primary: false,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              );
          if (constraints.maxWidth >= 608 &&
              MediaQuery.orientationOf(context) == Orientation.landscape) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: panel(preview, 'preview')),
                const VerticalDivider(width: 1, color: Color(0xffdbcbb6)),
                Expanded(child: panel(choices, 'choices')),
              ],
            );
          }
          return ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: panel([...preview, ...choices], 'shelf'),
          );
        },
      ),
    ),
  );
}

class CameraCabinet extends StatefulWidget {
  const CameraCabinet({super.key, required this.lab});
  final LocalLab lab;

  @override
  State<CameraCabinet> createState() => _CameraCabinetState();
}

class _CameraCabinetState extends State<CameraCabinet> {
  CollectionInfo? info;
  bool busy = false;
  bool night = false;
  @override
  void initState() {
    super.initState();
    _apply(widget.lab.collection);
  }

  Future<void> _apply(Future<CollectionInfo> Function() change) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      info = await change();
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

  Future<void> _unlock() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('Bangkok 1998'),
        content: Text(
          tr(
            'ทดลองฟรี 0 พอยต์ ไม่มีการเรียกเก็บเงิน\n\nปลดล็อกกล้อง Pocket 90 โทนฟิล์ม ซอง และปกอัลบั้มถาวรในคลังนี้ ไม่เพิ่มจำนวนม้วน\n\nเลือกกล้องและโทนเองได้หลังปลดล็อก',
            'Free trial unlock · 0 points. No payment.\n\nKeep Pocket 90, the film tone, envelope and album cover in this library. No extra rolls.\n\nChoose your camera and tone after unlocking.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('ใช้ฟรีแบบเดิม', 'Stay with Classic')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('ยืนยัน 0 พอยต์', 'Confirm · 0 points')),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _apply(widget.lab.unlockBangkok);
    if (mounted && info?.unlocked == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'ปลดล็อกแล้ว เลือกกล้องและโทนที่ชอบได้เลย',
              'Unlocked. Choose your camera and film below.',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = info;
    return Scaffold(
      appBar: AppBar(title: Text(tr('ตู้สะสมกล้อง', 'Camera cabinet'))),
      body: SafeArea(
        child: entry == null
            ? Center(
                child: busy
                    ? const CircularProgressIndicator()
                    : TextButton(
                        onPressed: () => _apply(widget.lab.collection),
                        child: Text(
                          tr('เปิดตู้อีกครั้ง', 'Retry opening cabinet'),
                        ),
                      ),
              )
            : CabinetLayout(
                preview: [
                  const ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(10),
                    ),
                    child: BangkokArt(),
                  ),
                  ColoredBox(
                    color: _paper,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _sample(false),
                              const SizedBox(width: 8),
                              _sample(true),
                            ],
                          ),
                          TextButton.icon(
                            onPressed: () => setState(() => night = !night),
                            icon: Icon(
                              night
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                            ),
                            label: Text(
                              night
                                  ? tr('ดูตัวอย่างกลางวัน', 'Try daylight')
                                  : tr('ดูตัวอย่างกลางคืน', 'Try night lights'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
                choices: [
                  Text(tr('กล้องของคุณ', 'Your camera'), style: _headline),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _camera(entry, false),
                      const SizedBox(width: 10),
                      _camera(entry, true),
                    ],
                  ),
                  const SizedBox(height: 18),
                  if (entry.unlocked) ...[
                    SwitchListTile(
                      tileColor: _paper,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      title: Text(
                        tr(
                          'Bangkok 1998 ม้วนถัดไป',
                          'Bangkok 1998 on next roll',
                        ),
                      ),
                      subtitle: Text(
                        tr(
                          'ใช้โทนเดียวทั้งม้วนพร้อมซองพิเศษ แล้วกลับไปเลือกโทนรายรูป',
                          'One tone for the whole roll with a special envelope. Per-frame tones return afterwards.',
                        ),
                      ),
                      value: entry.nextBangkok,
                      onChanged: busy
                          ? null
                          : (v) => _apply(
                              () => widget.lab.selectCollection(nextBangkok: v),
                            ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tr(
                        'ปลดล็อกแล้ว · เลือกปก Bangkok 1998 ได้ในอัลบั้ม',
                        'Unlocked · Choose the Bangkok 1998 cover in Albums.',
                      ),
                      style: const TextStyle(
                        color: _forest,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ] else ...[
                    Text(
                      tr('เลือกแบบที่ชอบ', 'Compare options'),
                      style: _headline,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tr(
                        'ฟรี · Classic และ 6 โทนเดิม',
                        'Free · Classic and all 6 original tones',
                      ),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      tr(
                        'รับฟิล์มฟรีวันละ 1 ม้วนจนเต็มกระเป๋า ม้วนละ 12 รูป',
                        'One free roll daily until your bag is full. 12 shots per roll.',
                      ),
                    ),
                    const Divider(height: 26),
                    const Text(
                      'Bangkok 1998',
                      style: TextStyle(
                        fontFamily: 'Pridi',
                        color: _rust,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      tr(
                        'ราคาเสนอ 99 บาท · จ่ายครั้งเดียว',
                        'Proposed price ฿99 · One-time purchase',
                      ),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      tr(
                        'เพิ่ม Pocket 90 โทน Bangkok 1998 สำหรับทั้งม้วน ซองพิเศษ และปกอัลบั้ม ใช้ซ้ำได้ถาวรในคลังนี้',
                        'Adds Pocket 90, a full-roll Bangkok 1998 tone, matching envelope and album cover. Reuse them permanently in this library.',
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    tr(
                      'ทั้งสองแบบใช้ฟิล์มจากกระเป๋าเดียวกัน เริ่มม้วนใหม่ใช้ 1 ม้วน ชุดนี้ไม่เพิ่มฟิล์ม',
                      'Both options use one roll from your bag each time you start a roll. No extra rolls included.',
                    ),
                  ),
                  if (!entry.unlocked) ...[
                    const SizedBox(height: 16),
                    if (widget.lab.freeShop)
                      FilledButton(
                        onPressed: busy ? null : _unlock,
                        child: Text(
                          tr(
                            'ลองชุดนี้ฟรี · 0 พอยต์',
                            'Try this set · 0 points',
                          ),
                        ),
                      ),
                    Text(
                      tr(
                        'ร้านจำลอง · ไม่มีการเรียกเก็บเงิน',
                        'Mock shop · No payment taken',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _sample(bool special) {
    final film = special ? Film.bangkok : Film.natural;
    return Expanded(
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 1.5,
            child: ColorFiltered(
              colorFilter: ColorFilter.matrix(FilmLook(film).matrix),
              child: CustomPaint(painter: SampleScene(night: night)),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            special ? 'Bangkok 1998' : 'Original',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Pridi',
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _camera(CollectionInfo entry, bool pocket) {
    final selected = entry.pocket90 == pocket;
    final locked = pocket && !entry.unlocked;
    return Expanded(
      child: Material(
        color: selected ? _forest : _paper,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: busy || selected || locked
              ? null
              : () =>
                    _apply(() => widget.lab.selectCollection(pocket90: pocket)),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: selected ? _paper : _forest),
              textAlign: TextAlign.center,
              child: Column(
                children: [
                  AspectRatio(
                    aspectRatio: 1.8,
                    child: CustomPaint(painter: _CameraSketch(pocket)),
                  ),
                  Text(
                    pocket ? 'Pocket 90' : 'Classic',
                    style: const TextStyle(
                      fontSize: 17,
                      fontFamily: 'Pridi',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    pocket
                        ? tr('ขึ้นฟิล์มอัตโนมัติ', 'Auto advance')
                        : tr('ขึ้นฟิล์มเอง', 'Manual wind'),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    selected
                        ? tr('✓ ใช้อยู่', '✓ In use')
                        : locked
                        ? tr('ในชุดพิเศษ', 'In the set')
                        : tr('เลือกกล้องนี้', 'Use this camera'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CameraSketch extends CustomPainter {
  const _CameraSketch(this.pocket);
  final bool pocket;
  @override
  bool shouldRepaint(_CameraSketch oldDelegate) => pocket != oldDelegate.pocket;
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.scale(s.width / 160, s.height / 89);
    final p = Paint();
    const dark = Color(0xff161d1c), gold = Color(0xffdeaa60);
    void box(
      double x,
      double y,
      double w,
      double h,
      Color color, [
      double r = 2,
    ]) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        p..color = color,
      );
    }

    box(17, 14, 126, 71, dark, 12);
    box(26, 7, 22, 10, pocket ? const Color(0xffd43d26) : gold, 4);
    box(
      17,
      12,
      126,
      68,
      pocket ? _paper : const Color(0xffd2bfa3),
      pocket ? 13 : 5,
    );
    box(17, 32, 126, 43, pocket ? _forest : const Color(0xff44362a), 5);
    box(106, 17, 24, 11, dark);
    box(109, 19, 12, 6, const Color(0xff6d938e));
    if (pocket) {
      box(27, 18, 28, 8, gold);
      for (double x = 30; x < 55; x += 4) {
        box(x, 19, 2, 6, _paper);
      }
    } else {
      box(56, 5, 31, 9, dark);
      box(22, 19, 21, 6, dark);
    }
    for (double x = 24; x < 42; x += 4) {
      box(x, 40, 1, 27, dark);
    }
    final center = Offset(pocket ? 91 : 79, 48);
    for (final (radius, color) in [
      (32.0, dark),
      (29.0, gold),
      (27.0, dark),
      (20.0, _forest),
      (17.0, dark),
      (11.0, const Color(0xff31575f)),
      (8.0, dark),
    ]) {
      c.drawCircle(center, radius, p..color = color);
    }
    c.drawCircle(
      center + const Offset(-6, -7),
      4,
      p..color = const Color(0x99ffffff),
    );
    c.restore();
  }
}
