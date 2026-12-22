import 'package:material_ui/material_ui.dart';

import 'nav_icons.dart';
import 'language.dart';

enum StudioTab {
  shop('ร้านฟิล์ม', 'Shop'),
  lab('แล็บ', 'Lab'),
  camera('กล้อง', 'Camera'),
  albums('อัลบั้ม', 'Albums'),
  receive('รับรูป', 'Receive');

  const StudioTab(this._thai, this._english);
  final String _thai, _english;
  String get label => tr(_thai, _english);
}

bool _side(BuildContext context) {
  final size = MediaQuery.sizeOf(context);
  return size.width >= 540 && size.width > size.height && size.height <= 520;
}

class StudioScaffold extends StatelessWidget {
  const StudioScaffold({super.key, required this.bar, required this.child});
  final StudioBar bar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final side = _side(context);
    return Scaffold(
      bottomNavigationBar: side ? null : bar,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (side) bar,
          Expanded(
            key: const ValueKey('studio-body'),
            child: Builder(
              builder: (inner) => MediaQuery.removePadding(
                context: inner,
                removeLeft: side,
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StudioBar extends StatelessWidget {
  const StudioBar({
    super.key,
    required this.tab,
    required this.onSelect,
    required this.hasLibrary,
  });
  final StudioTab tab;
  final ValueChanged<StudioTab>? onSelect;
  final bool hasLibrary;

  static const green = Color(0xff183934);
  static const brass = Color(0xffffc16b);
  static const cream = Color(0xfff5e8d0);

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final dest in StudioTab.values)
        if (hasLibrary || dest == StudioTab.lab || dest == StudioTab.camera)
          Expanded(child: _item(context, dest)),
    ];
    if (_side(context)) {
      return Material(
        color: green,
        child: SafeArea(
          right: false,
          child: SizedBox(
            width: 76,
            child: LayoutBuilder(
              builder: (context, box) {
                final minHeight =
                    items.length *
                    (36 + MediaQuery.textScalerOf(context).scale(13) * 1.5);
                return SingleChildScrollView(
                  primary: false,
                  child: SizedBox(
                    height: box.maxHeight < minHeight
                        ? minHeight
                        : box.maxHeight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: items,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
    }
    return Material(
      color: green,
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Row(children: items),
          ),
        ),
      ),
    );
  }

  Widget _item(BuildContext context, StudioTab dest) {
    final active = tab == dest;
    final compact = _side(context) || MediaQuery.sizeOf(context).height < 480;
    return Semantics(
      selected: active,
      button: true,
      label: dest.label,
      child: InkWell(
        key: ValueKey('nav-${dest.index}'),
        onTap: onSelect == null ? null : () => onSelect!(dest),
        child: ExcludeSemantics(
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: compact ? 3 : 7,
              horizontal: 2,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedContainer(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  width: active ? 50 : 36,
                  height: compact ? 28 : 34,
                  decoration: BoxDecoration(
                    color: active ? brass : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: NavIcon(
                    index: dest.index,
                    color: active ? green : cream,
                  ),
                ),
                SizedBox(height: compact ? 1 : 3),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    dest.label,
                    maxLines: 1,
                    style: TextStyle(
                      fontFamily: 'Pridi',
                      color: active ? brass : cream,
                      fontSize: 13,
                      height: 1.5,
                      fontWeight: active ? FontWeight.bold : FontWeight.normal,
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
}
