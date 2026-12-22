import 'package:material_ui/material_ui.dart';

/// Keep fields mounted when a phone rotates or the keyboard opens.
class StudioPanels extends StatelessWidget {
  const StudioPanels({super.key, required this.summary, required this.actions});
  final List<Widget> summary, actions;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide =
          box.maxWidth >= 540 &&
          MediaQuery.orientationOf(context) == Orientation.landscape;
      final width = box.maxWidth.clamp(0.0, wide ? 980.0 : 560.0);
      return SingleChildScrollView(
        child: Center(
          child: SizedBox(
            width: width,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 24,
                runSpacing: 16,
                children: [
                  for (final part in [summary, actions])
                    SizedBox(
                      width: wide ? (width - 56) / 2 : width - 32,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: part,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
