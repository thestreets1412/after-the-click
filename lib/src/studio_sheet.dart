import 'package:material_ui/material_ui.dart';

const studioPetrol = Color(0xff193d38);
const studioCream = Color(0xfffff3dc);
const studioRust = Color(0xff953a21);
const _hairline = Color(0xffd6c5a7);

/// The same paper stock, brass rule and film leader for every studio tray.
Future<T?> studioSheet<T>(
  BuildContext context, {
  required String title,
  required IconData icon,
  required List<Widget> Function(BuildContext) content,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: studioCream,
  constraints: const BoxConstraints(maxWidth: 720),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
  ),
  clipBehavior: Clip.antiAlias,
  builder: (sheet) => ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: MediaQuery.orientationOf(sheet) == Orientation.landscape
          ? 720
          : 520,
      maxHeight:
          MediaQuery.sizeOf(sheet).height *
          (MediaQuery.orientationOf(sheet) == Orientation.landscape ? .97 : .9),
    ),
    child: SingleChildScrollView(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ColoredBox(
            color: studioPetrol,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 12),
              child: Column(
                children: [
                  ExcludeSemantics(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (int i = 0; i < 15; i++)
                          Container(
                            width: 9,
                            height: 5,
                            decoration: BoxDecoration(
                              color: const Color(0xff718779),
                              borderRadius: BorderRadius.circular(1),
                            ),
                          ),
                        const SizedBox(width: 4),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(icon, color: const Color(0xfff5bb75), size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontFamily: 'Pridi',
                              fontSize: 22,
                              color: studioCream,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: MaterialLocalizations.of(sheet)
                            .closeButtonTooltip,
                        onPressed: () => Navigator.pop(sheet),
                        icon: const Icon(Icons.close, color: studioCream),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(
            height: 3,
            width: double.infinity,
            child: ColoredBox(color: Color(0xffd3904b)),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: content(sheet),
              ),
            ),
          ),
        ],
      ),
    ),
  ),
);

class StudioLabel extends StatelessWidget {
  const StudioLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      children: [
        Flexible(
          child: Semantics(
            header: true,
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'Pridi',
                fontSize: 16,
                color: studioRust,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(child: Divider(color: _hairline)),
      ],
    ),
  );
}

class StudioChoice extends StatelessWidget {
  const StudioChoice({
    super.key,
    required this.leading,
    required this.title,
    required this.onTap,
    this.detail,
    this.trailing,
    this.selected,
    this.toggled,
  });
  final Widget leading;
  final String title;
  final String? detail;
  final Widget? trailing;
  final VoidCallback onTap;
  final bool? selected, toggled;
  @override
  Widget build(BuildContext context) {
    final active = selected == true;
    final ink = active ? studioCream : studioPetrol;
    return Semantics(
      button: true,
      selected: selected,
      toggled: toggled,
      child: Material(
        color: active ? studioPetrol : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Row(
                children: [
                  IconTheme(
                    data: IconThemeData(
                      color: active ? const Color(0xfff5bb75) : studioPetrol,
                      size: 22,
                    ),
                    child: leading,
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: ink,
                          ),
                        ),
                        if (detail != null)
                          Text(
                            detail!,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.4,
                              color: active
                                  ? studioCream
                                  : const Color(0xff67523c),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  trailing ??
                      (toggled != null
                          ? _Lever(toggled!)
                          : Icon(
                              active
                                  ? Icons.check_circle
                                  : selected == null
                                  ? Icons.chevron_right
                                  : Icons.circle_outlined,
                              color: active
                                  ? const Color(0xfff5bb75)
                                  : const Color(0xff816e54),
                              size: 21,
                            )),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Lever extends StatelessWidget {
  const _Lever(this.on);
  final bool on;
  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 26,
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: on ? studioPetrol : const Color(0xff877965),
      borderRadius: BorderRadius.circular(16),
    ),
    child: AnimatedAlign(
      alignment: on ? Alignment.centerRight : Alignment.centerLeft,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: on ? const Color(0xfff5bb75) : studioCream,
        ),
        child: Icon(
          on ? Icons.check : Icons.remove,
          size: 14,
          color: studioPetrol,
        ),
      ),
    ),
  );
}
