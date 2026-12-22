import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import 'domain.dart';
import 'language.dart';

typedef EnvelopeOrder = ({DateTime? openAtUtc, String letter});

class EnvelopeDialog extends StatefulWidget {
  const EnvelopeDialog({
    super.key,
    required this.count,
    required this.delay,
    this.allowSchedule = true,
    this.time = const Clock(),
  });

  final int count;
  final String delay;
  final bool allowSchedule;
  final Clock time;

  @override
  State<EnvelopeDialog> createState() => _EnvelopeDialogState();
}

class _EnvelopeDialogState extends State<EnvelopeDialog> {
  final _letter = TextEditingController();
  DateTime? _openUtc;
  String? _error;
  bool _scheduled = false;

  @override
  void dispose() {
    _letter.dispose();
    super.dispose();
  }

  void _toggle(bool value) {
    final now = widget.time.now().toLocal();
    setState(() {
      _scheduled = value;
      _error = null;
      _openUtc ??= DateTime(now.year, now.month, now.day + 7, 9).toUtc();
    });
  }

  void _update(DateTime day, TimeOfDay time) {
    final local = DateTime(
      day.year,
      day.month,
      day.day,
      time.hour,
      time.minute,
    );
    setState(() {
      // The OS may normalize a nonexistent daylight-saving time.
      if (!DateUtils.isSameDay(local, day) ||
          TimeOfDay.fromDateTime(local) != time) {
        _error = tr(
          'ไม่มีเวลานี้ในวันที่เลือก กรุณาเลือกใหม่',
          'This time does not exist on that day. Choose another time.',
        );
        return;
      }
      _error = null;
      _openUtc = local.toUtc();
    });
  }

  Future<void> _pickDay() async {
    final local = _openUtc!.toLocal();
    final now = widget.time.now().toLocal();
    final last = DateTime(9999, 12, 31);
    final day = await showDatePicker(
      context: context,
      currentDate: now,
      initialDate: local.isBefore(now) ? now : local,
      firstDate: now,
      lastDate: last,
    );
    if (mounted && day != null) _update(day, TimeOfDay.fromDateTime(local));
  }

  Future<void> _pickTime() async {
    final local = _openUtc!.toLocal();
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(local),
    );
    if (mounted && time != null) _update(local, time);
  }

  void _send() {
    if (_scheduled && !_openUtc!.isAfter(widget.time.now())) {
      setState(
        () => _error = tr(
          'เลือกวันและเวลาในอนาคต',
          'Choose a future date and time.',
        ),
      );
      return;
    }
    Navigator.pop<EnvelopeOrder>(context, (
      openAtUtc: _scheduled ? _openUtc : null,
      letter: _scheduled ? _letter.text.trim() : '',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final remaining = Roll.exposures - widget.count;
    final delay = widget.delay;
    final local = _openUtc?.toLocal();
    final strings = MaterialLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      title: Text(
        tr('ส่งล้าง ${widget.count} รูป?', 'Develop ${widget.count} photos?'),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (remaining > 0)
            Text(
              tr(
                'ช่องที่เหลือ $remaining ช่องจะใช้ไม่ได้อีก',
                'You will lose $remaining unused frames.',
              ),
            ),
          Text(
            _scheduled
                ? tr(
                    'เปิดได้เมื่อถึงเวลาที่เลือกและล้างเสร็จแล้ว (ใช้เวลาล้าง $delay)',
                    'Open at the chosen time or after development ($delay), whichever is later.',
                  )
                : tr(
                    'ปิดม้วนแล้วรอ $delay จึงจะรับซองได้',
                    'Collect your envelope after $delay.',
                  ),
          ),
          if (widget.allowSchedule) ...[
            const SizedBox(height: 12),
            SwitchListTile(
              key: const Key('schedule-envelope'),
              title: Text(
                tr('นัดวันเปิดซอง', 'Open on a future date'),
                style: const TextStyle(
                  fontFamily: 'Pridi',
                  fontSize: 16,
                  color: Color(0xff36534a),
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10),
              tileColor: const Color(0xfff5e8cd),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              value: _scheduled,
              onChanged: _toggle,
            ),
          ],
          if (_scheduled && local != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                OutlinedButton.icon(
                  onPressed: _pickDay,
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text(strings.formatFullDate(local)),
                ),
                OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.schedule, size: 18),
                  label: Text(
                    '${TimeOfDay.fromDateTime(local).format(context)} ${local.timeZoneName}',
                  ),
                ),
              ],
            ),
            if (_error != null)
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('letter-to-self'),
              controller: _letter,
              maxLength: 1000,
              minLines: 2,
              maxLines: 5,
              style: const TextStyle(fontFamily: 'Mali', height: 1.55),
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: tr(
                  'จดหมายถึงตัวเอง (ถ้ามี)',
                  'Letter to myself (optional)',
                ),
                hintText: tr('ถึงฉันในวันนั้น…', 'Dear future me…'),
                floatingLabelBehavior: FloatingLabelBehavior.always,
              ),
            ),
            Text(
              tr(
                'ส่งแล้วเปลี่ยนเวลาไม่ได้ ออฟไลน์จะอิงนาฬิกาเครื่อง ถ้าตั้งเวลาคลาดเคลื่อน ซองอาจเปิดได้เร็วหรือช้าไป',
                'The date is final once sent. Offline, a wrong device clock may unlock the envelope early or late.',
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr('ยกเลิก', 'Cancel')),
        ),
        FilledButton(
          onPressed: _error == null ? _send : null,
          child: Text(tr('ยืนยันส่งล้าง', 'Send to lab')),
        ),
      ],
    );
  }
}
