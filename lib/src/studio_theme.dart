import 'package:material_ui/material_ui.dart';

import 'studio_sheet.dart';

ThemeData studioTheme() {
  const paper = Color(0xfffbefdc),
      ink = Color(0xff292621),
      rule = Color(0xffc9b796),
      brass = Color(0xffffc16b);
  const edge = BorderSide(color: rule);
  const radius = BorderRadius.all(Radius.circular(9));
  const shape = RoundedRectangleBorder(borderRadius: radius);
  const panel = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(16)),
    side: edge,
  );
  const heading = TextStyle(
    fontFamily: 'Pridi',
    fontSize: 21,
    color: studioPetrol,
    height: 1.45,
  );
  const button = Size(64, 48);
  final scheme = ColorScheme.fromSeed(
    seedColor: studioRust,
    primary: studioRust,
    secondary: studioPetrol,
    secondaryContainer: studioPetrol,
    onSecondaryContainer: studioCream,
    surface: paper,
    onSurface: ink,
    onSurfaceVariant: Color(0xff574939),
    surfaceContainerHighest: Color(0xffecddc3),
    surfaceContainerLow: studioCream,
    outline: Color(0xff907958),
    outlineVariant: rule,
    surfaceTint: Colors.transparent,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: paper,
      foregroundColor: studioPetrol,
      titleTextStyle: heading,
      centerTitle: false,
      scrolledUnderElevation: 0,
      shape: Border(bottom: edge),
    ),
    dividerTheme: const DividerThemeData(color: rule),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: button, shape: shape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: button,
        shape: shape,
        foregroundColor: studioPetrol,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: shape,
      ),
    ),
    dialogTheme: const DialogThemeData(
      shape: panel,
      backgroundColor: studioCream,
      titleTextStyle: heading,
      insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    ),
    cardTheme: const CardThemeData(
      color: studioCream,
      shape: panel,
      elevation: 0,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: studioCream,
      dragHandleColor: studioRust,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
    ),
    popupMenuTheme: const PopupMenuThemeData(
      color: studioCream,
      shape: panel,
      elevation: 5,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: studioPetrol,
      actionTextColor: brass,
      contentTextStyle: TextStyle(color: studioCream, fontSize: 15),
      behavior: SnackBarBehavior.floating,
      shape: shape,
    ),
    inputDecorationTheme: const InputDecorationThemeData(
      filled: true,
      fillColor: Color(0xfffffaf0),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xff907958)),
        borderRadius: radius,
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: studioPetrol, width: 2),
        borderRadius: radius,
      ),
      border: OutlineInputBorder(borderRadius: radius),
      floatingLabelStyle: TextStyle(
        color: studioPetrol,
        fontWeight: FontWeight.bold,
      ),
    ),
    chipTheme: const ChipThemeData(
      shape: shape,
      backgroundColor: studioCream,
      selectedColor: Color(0xffffd595),
      checkmarkColor: studioPetrol,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        shape: shape,
        selectedBackgroundColor: studioPetrol,
        selectedForegroundColor: studioCream,
        backgroundColor: studioCream,
        foregroundColor: studioPetrol,
      ),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled)
            ? null
            : s.contains(WidgetState.selected)
            ? studioPetrol
            : rule,
      ),
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.disabled)
            ? null
            : s.contains(WidgetState.selected)
            ? brass
            : studioCream,
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: studioRust,
      linearTrackColor: rule,
      borderRadius: radius,
    ),
    sliderTheme: const SliderThemeData(
      activeTrackColor: studioPetrol,
      inactiveTrackColor: rule,
      thumbColor: studioRust,
      trackHeight: 3,
    ),
    timePickerTheme: const TimePickerThemeData(
      backgroundColor: studioCream,
      shape: panel,
      dialHandColor: studioPetrol,
      dialBackgroundColor: Color(0xffecddc3),
      hourMinuteShape: shape,
      dayPeriodShape: shape,
    ),
    tooltipTheme: const TooltipThemeData(
      decoration: BoxDecoration(color: studioPetrol, borderRadius: radius),
      textStyle: TextStyle(color: studioCream, fontSize: 14),
    ),
    datePickerTheme: const DatePickerThemeData(
      backgroundColor: studioCream,
      headerBackgroundColor: studioPetrol,
      headerForegroundColor: studioCream,
      shape: panel,
    ),
  );
}
