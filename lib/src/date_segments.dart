// Coordinates shared by the finder, menu samples and printed date.
// Bit order runs clockwise from the top, with the centre bar last.
abstract final class DateSegments {
  static const masks = [
    0x3f,
    0x06,
    0x5b,
    0x4f,
    0x66,
    0x6d,
    0x7d,
    0x07,
    0x7f,
    0x6f,
  ];
  static const bars = [
    (2.0, 0.0, true),
    (4.0, 2.0, false),
    (4.0, 6.0, false),
    (2.0, 8.0, true),
    (0.0, 6.0, false),
    (0.0, 2.0, false),
    (2.0, 4.0, true),
  ];
  static const radius = .46;
  static const halfLength = 1.84;
  static const spacing = 6.0;
  static const gap = 2.0;
}
