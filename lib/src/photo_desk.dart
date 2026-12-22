import 'package:material_ui/material_ui.dart';

/// In landscape, leave the print in view while scrolling through the tools.
class PhotoDesk extends StatelessWidget {
  const PhotoDesk({
    super.key,
    required this.preview,
    this.before = const [],
    required this.after,
    this.maxWidth = 560,
    this.scrollPreview = false,
  });
  final Widget? preview;
  final List<Widget> before, after;
  final double maxWidth;
  final bool scrollPreview;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final print = preview;
      if (print == null ||
          box.maxWidth < 520 ||
          MediaQuery.orientationOf(context) == Orientation.portrait) {
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [...before, ?print, ...after],
            ),
          ),
        );
      }
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: scrollPreview
                      ? Center(
                          child: SingleChildScrollView(
                            primary: false,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: (box.maxHeight * .91).clamp(220, 480),
                              ),
                              child: print,
                            ),
                          ),
                        )
                      : print,
                ),
              ),
              const VerticalDivider(width: 1, color: Color(0xffc7b594)),
              SizedBox(
                width: (box.maxWidth * .4).clamp(252, 374),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
                  children: [...before, ...after],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
