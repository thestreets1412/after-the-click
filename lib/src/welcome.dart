import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'postcard.dart';
import 'welcome_art.dart';

enum _View { sealed, prints, negatives, album }

/// All sample content is drawn in memory. No roll, storage or camera needed.
class WelcomePage extends StatefulWidget {
  const WelcomePage({
    super.key,
    required this.english,
    required this.onDone,
    required this.onLanguage,
  });
  final bool english;
  final VoidCallback onDone;
  final VoidCallback onLanguage;

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  static const ink = Color(0xff183934);
  static const paper = Color(0xfffffbef);
  static const rust = Color(0xffac3818);
  _View view = _View.sealed;
  int index = 0;
  bool back = false;
  final _sampleKey = GlobalKey();
  final pages = PageController(viewportFraction: .89, keepPage: false);

  String tr(String th, String en) => widget.english ? en : th;
  String get flipLabel =>
      back ? tr('ดูด้านหน้า', 'Show front') : tr('พลิกด้านหลัง', 'Flip print');
  String caption(int i) => [
    tr('รถเที่ยวแรก', 'The first bus'),
    tr('ริมอ่างเก็บน้ำ', 'By the lake'),
    tr('ก่อนกลับบ้าน', 'One last stop'),
  ][i];
  String note(int i) => [
    tr(
      'ตื่นตีห้าเพื่อให้ทันรถ\nสุดท้ายก็หลับมาตลอดทาง',
      'Up at five to catch the bus.\nSlept the whole way.',
    ),
    tr(
      'เรานั่งนับเรือกันจนเย็น\nจำได้ไหมว่าใครชนะ',
      'We counted boats until dusk.\nRemember who won?',
    ),
    tr(
      'ร้านเดิม โต๊ะเดิม\nปีหน้ามากันอีกนะ',
      'Same café, same table.\nLet’s come back next year.',
    ),
  ][i];

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  void show(_View next, {int? sample}) {
    setState(() {
      view = next;
      back = false;
      if (sample != null) index = sample;
    });
    if (sample != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && pages.hasClients) pages.jumpToPage(sample);
      });
    }
  }

  void flip() => setState(() => back = !back);

  @override
  Widget build(BuildContext context) {
    final sealed = view == _View.sealed;
    final title = switch (view) {
      _View.sealed => tr('มีซองรูปมาถึงคุณ', 'A letter for you'),
      _View.prints => tr('รูปในซองตัวอย่าง', 'Sample prints'),
      _View.negatives => tr('เนกาทีฟตัวอย่าง', 'Sample negatives'),
      _View.album => tr('อัลบั้มตัวอย่าง', 'Sample album'),
    };

    final wide =
        MediaQuery.orientationOf(context) == Orientation.landscape &&
        MediaQuery.sizeOf(context).width >= 510;
    const brand = Text(
      'After the Click',
      style: TextStyle(
        fontFamily: 'serif',
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.bold,
        color: rust,
        fontSize: 19,
      ),
    );
    final top = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Flexible(
            child: Align(
              alignment: Alignment.centerLeft,
              heightFactor: 1,
              child: TextButton(
                onPressed: widget.onLanguage,
                child: Text(tr('English', 'ภาษาไทย')),
              ),
            ),
          ),
          if (wide)
            const Expanded(
              flex: 2,
              child: FittedBox(fit: BoxFit.scaleDown, child: brand),
            )
          else
            const Spacer(),
          Flexible(
            child: Align(
              alignment: Alignment.centerRight,
              heightFactor: 1,
              child: TextButton(
                key: const Key('welcome-done'),
                onPressed: widget.onDone,
                child: Text(
                  sealed ? tr('ข้าม', 'Skip') : tr('เสร็จสิ้น', 'Done'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    final heading = <Widget>[
      if (!wide) ...[brand, const SizedBox(height: 10)],
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontFamily: 'Pridi', fontSize: 29, color: ink),
        ),
      ),
      SizedBox(height: wide ? 6 : 20),
    ];
    final preview = sealed
        ? Semantics(
            button: true,
            label: tr('เปิดซองตัวอย่าง', 'Open sample envelope'),
            child: GestureDetector(
              onTap: () => show(_View.prints),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Transform.rotate(
                  angle: -.04,
                  child: const AspectRatio(
                    aspectRatio: 1.29,
                    child: CustomPaint(painter: SampleEnvelope()),
                  ),
                ),
              ),
            ),
          )
        : AspectRatio(
            aspectRatio: 1.34,
            child: PageView.builder(
              key: _sampleKey,
              controller: pages,
              itemCount: 3,
              onPageChanged: (i) => setState(() {
                index = i;
                back = false;
              }),
              itemBuilder: (_, i) => Padding(
                padding: const EdgeInsets.all(7),
                child: view == _View.negatives ? negative(i) : printCard(i),
              ),
            ),
          );
    final finish = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          key: Key(sealed ? 'welcome-open' : 'welcome-finish'),
          onPressed: sealed ? () => show(_View.prints) : widget.onDone,
          child: Text(
            sealed
                ? tr('เปิดซองตัวอย่าง', 'Open sample envelope')
                : tr('จบการทดลอง', 'Finish tour'),
          ),
        ),
      ),
    );
    final actions = <Widget>[
      if (sealed) ...[
        if (!wide) const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Text(
            tr(
              'ลองเปิดดู 3 รูปนี้ได้เลย โดยไม่ใช้ฟิล์มของคุณ',
              'Open these three prints now. Your film stays in the bag.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontFamily: 'Mali',
              color: ink,
            ),
          ),
        ),
      ] else if (view == _View.album)
        ...(wide ? <Widget>[] : album())
      else ...[
        Text(
          '${index + 1} / 3   ·   ${caption(index)}',
          style: const TextStyle(fontFamily: 'Pridi', fontSize: 16, color: ink),
        ),
        Text(
          tr('ปัดซ้ายขวาเพื่อเปลี่ยนรูป', 'Swipe to browse'),
          style: const TextStyle(color: ink),
        ),
        if (view == _View.prints)
          TextButton.icon(
            key: const Key('welcome-flip'),
            onPressed: flip,
            icon: const Icon(Icons.flip),
            label: Text(flipLabel),
          ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              key: const Key('welcome-negative'),
              onPressed: () =>
                  show(view == _View.prints ? _View.negatives : _View.prints),
              child: Text(
                view == _View.prints
                    ? tr('ส่องเนกาทีฟ', 'See negatives')
                    : tr('ดูรูปในซอง', 'See prints'),
              ),
            ),
            OutlinedButton(
              key: const Key('welcome-album'),
              onPressed: () => show(_View.album),
              child: Text(tr('เปิดอัลบั้ม', 'Open album')),
            ),
          ],
        ),
      ],
      if (wide) Padding(padding: const EdgeInsets.only(top: 10), child: finish),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
        child: Text(
          tr(
            'ฟิล์มจริงถ่ายได้ม้วนละ 12 รูป เมื่อส่งล้างแล้ว ปกติรอ 48 ชั่วโมงจึงเปิดซองที่แล็บได้',
            'Each roll holds 12 shots. After you send it to the lab, your prints normally take 48 hours to develop.',
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 15, height: 1.5, color: ink),
        ),
      ),
      if (!wide) finish,
    ];
    final scroll = SingleChildScrollView(
      key: ValueKey(view == _View.album ? 'album' : 'samples'),
      padding: EdgeInsets.symmetric(vertical: wide ? 4 : 20),
      child: Column(
        children: [
          ...heading,
          if (!wide && view != _View.album) preview,
          ...actions,
        ],
      ),
    );
    return Scaffold(
      backgroundColor: const Color(0xfffbefdc),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 980 : 510),
            child: Column(
              children: [
                top,
                Expanded(
                  child: wide
                      ? Row(
                          children: [
                            Expanded(
                              flex: 6,
                              child: view == _View.album
                                  ? SingleChildScrollView(
                                      child: Column(children: album()),
                                    )
                                  : Center(child: preview),
                            ),
                            Expanded(flex: 5, child: scroll),
                          ],
                        )
                      : scroll,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> album() => [
    Text(tr('แตะรูปเพื่อเปิดดู', 'Tap a print to view it')),
    for (int i = 0; i < 3; i++)
      Transform.rotate(
        angle: i.isOdd ? .022 : -.022,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(34, 16, 34, 8),
          child: Material(
            color: paper,
            elevation: 3,
            child: InkWell(
              key: Key('welcome-sample-$i'),
              onTap: () => show(_View.prints, sample: i),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    AspectRatio(aspectRatio: 1.5, child: art(i)),
                    const SizedBox(height: 8),
                    Text(
                      caption(i),
                      style: const TextStyle(fontFamily: 'Mali', fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
  ];

  Widget art(int i) => RepaintBoundary(
    child: CustomPaint(
      painter: i == 1
          ? const Postcard(camera: false)
          : SampleScene(night: i == 2),
    ),
  );

  Widget negative(int i) => CustomPaint(
    painter: const SampleFilm(),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 21),
      child: ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          -.84,
          0,
          0,
          0,
          255,
          0,
          -.68,
          0,
          0,
          206,
          0,
          0,
          -.57,
          0,
          169,
          0,
          0,
          0,
          1,
          0,
        ]),
        child: art(i),
      ),
    ),
  );

  Widget printCard(int i) => Semantics(
    button: true,
    label: flipLabel,
    child: GestureDetector(
      onDoubleTap: flip,
      onTap: flip,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: i == index && back ? pi : 0.0),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 360),
        curve: Curves.easeInOut,
        builder: (_, angle, child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, .001)
            ..rotateY(angle > pi / 2 ? angle - pi : angle),
          child: Material(
            elevation: 3,
            color: paper,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: angle < pi / 2
                  ? child
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            note(i),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Sriracha',
                              fontSize: 21,
                              height: 1.6,
                              color: Color(0xff244b86),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const SizedBox(
                            width: 78,
                            height: 32,
                            child: CustomPaint(painter: InkHeart()),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
        child: art(i),
      ),
    ),
  );
}
