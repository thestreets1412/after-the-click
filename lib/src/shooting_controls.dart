import 'package:material_ui/material_ui.dart';

import 'language.dart';

class ShootingControls extends StatelessWidget {
  const ShootingControls({
    super.key,
    required this.seconds,
    required this.grid,
    required this.flash,
    required this.front,
    required this.stamp,
    required this.enabled,
    required this.onTimer,
    required this.onFlash,
    required this.onSwitch,
    required this.onGrid,
    required this.onStamp,
  });
  final int seconds;
  final bool grid, enabled;
  final bool? front;
  final String? flash;
  final String stamp;
  final ValueChanged<int> onTimer;
  final ValueChanged<String> onFlash, onStamp;
  final VoidCallback onSwitch, onGrid;

  @override
  Widget build(BuildContext context) {
    const brass = Color(0xfffaba61);
    const paper = Color(0xffffefd6);
    final off = tr('ปิด', 'Off');
    final timer = tr('ตั้งเวลา', 'Self-timer');
    final stampLabel = tr('ตราวันที่', 'Date stamp');
    Widget menu<T>(
      String label,
      Widget child,
      Map<T, String> options,
      T value,
      ValueChanged<T> change,
    ) => PopupMenuButton<T>(
      enabled: enabled,
      tooltip: label,
      initialValue: value,
      onSelected: change,
      itemBuilder: (_) => [
        for (final entry in options.entries)
          CheckedPopupMenuItem(
            value: entry.key,
            checked: entry.key == value,
            child: Text(entry.value),
          ),
      ],
      child: SizedBox(width: 52, height: 48, child: Center(child: child)),
    );
    return Material(
      color: const Color(0xff243e38),
      borderRadius: BorderRadius.circular(12),
      child: IconTheme(
        data: const IconThemeData(color: paper, size: 22),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            menu<int>(
              timer,
              seconds == 0
                  ? const Icon(Icons.timer_outlined)
                  : Text(
                      '${seconds}s',
                      style: const TextStyle(
                        color: brass,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
              {
                0: off,
                for (final s in [3, 5, 10, 15])
                  s: tr('$s วินาที', '$s seconds'),
              },
              seconds,
              onTimer,
            ),
            if (flash != null)
              menu<String>(
                tr('แฟลช', 'Flash'),
                Icon(switch (flash) {
                  'always' => Icons.flash_on,
                  'auto' => Icons.flash_auto,
                  _ => Icons.flash_off,
                }, color: flash == 'off' ? paper : brass),
                {
                  'off': off,
                  'auto': tr('อัตโนมัติ', 'Auto'),
                  'always': tr('เปิด', 'On'),
                },
                flash!,
                onFlash,
              ),
            IconButton(
              tooltip: tr('เส้นแบ่งสามส่วน', 'Rule of thirds'),
              isSelected: grid,
              onPressed: enabled ? onGrid : null,
              icon: Icon(Icons.grid_3x3, color: grid ? brass : paper),
            ),
            menu<String>(
              stampLabel,
              stamp == 'off'
                  ? const Icon(Icons.calendar_today_outlined)
                  : Text(
                      stamp == 'be' ? tr('พ.ศ.', 'BE') : tr('ค.ศ.', 'CE'),
                      style: const TextStyle(
                        color: brass,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
              {
                'off': off,
                'ce': tr('ค.ศ.', 'Gregorian (CE)'),
                'be': tr('พ.ศ.', 'Buddhist (BE)'),
              },
              stamp,
              onStamp,
            ),
            if (front != null)
              IconButton(
                tooltip: front!
                    ? tr('ใช้กล้องหลัง', 'Rear camera')
                    : tr('ใช้กล้องหน้า', 'Front camera'),
                icon: Icon(
                  Icons.cameraswitch_outlined,
                  color: front! ? brass : paper,
                ),
                onPressed: enabled ? onSwitch : null,
              ),
          ],
        ),
      ),
    );
  }
}
