import 'dart:io';

import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as path;

import 'lab.dart';
import 'language.dart';

class BackupPage extends StatefulWidget {
  const BackupPage({super.key, required this.lab});
  final LocalLab lab;
  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  final password = TextEditingController();
  final confirm = TextEditingController();
  bool restore = false;
  bool busy = false;
  String message = '';

  @override
  void dispose() {
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  Future<bool> _replace() async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(
            tr('แทนที่คลังรูปในเครื่องนี้?', 'Replace this library?'),
          ),
          content: Text(
            tr(
              'รูป ลายมือ อัลบั้ม และฟิล์มที่มีอยู่จะถูกแทนที่ทั้งหมด รวมถึงรูปที่ถ่ายหลังสำรอง โปรดเก็บสำเนาปัจจุบันก่อน',
              'All prints, handwriting, albums and rolls will be replaced, including shots taken since the backup. Save a current backup first.',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(tr('ยกเลิก', 'Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(tr('แทนที่คลัง', 'Replace library')),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _submit() async {
    final key = password.text;
    if (busy) return;
    if (key.isEmpty ||
        (!restore && (key.trim().length < 12 || key != confirm.text))) {
      setState(
        () => message = restore
            ? tr('กรอกรหัสผ่าน', 'Enter your password')
            : tr(
                'ตั้งรหัสอย่างน้อย 12 ตัว และกรอกให้ตรงกัน',
                'Use 12 or more characters and match both passwords.',
              ),
      );
      return;
    }
    setState(() {
      busy = true;
      message = '';
    });
    try {
      if (restore) {
        final picked = await FlutterFileDialog.pickFile(
          params: const OpenFileDialogParams(),
        );
        if (picked == null || !mounted || !await _replace()) return;
        await widget.lab.restoreBackup(File(picked), key);
        if (mounted) Navigator.pop(context, true);
      } else {
        final dir = await Directory.systemTemp.createTemp('atc-');
        try {
          final file = File(
            path.join(
              dir.path,
              'After-the-Click-${DateTime.now().millisecondsSinceEpoch}.atc',
            ),
          );
          await widget.lab.createBackup(file, key);
          if (!mounted) return;
          final saved = await FlutterFileDialog.saveFile(
            params: SaveFileDialogParams(
              sourceFilePath: file.path,
              fileName: path.basename(file.path),
            ),
          );
          if (saved != null) {
            message = tr(
              'บันทึกไฟล์สำรองแล้ว เก็บรหัสไว้ในที่ปลอดภัย',
              'Backup saved. Keep the password somewhere safe.',
            );
            password.clear();
            confirm.clear();
          }
        } finally {
          await dir.delete(recursive: true);
        }
      }
    } on TransferConflict {
      message = tr(
        'ตรวจรายการค้างที่แท็บรับรูป หรือเลือกไฟล์ที่มีรูปที่ได้รับครบและไม่มีรูปที่มอบไปแล้ว',
        'Check pending moves in Receive. Choose a backup that keeps your received prints and excludes prints already given away.',
      );
    } on FileSystemException {
      message = tr(
        'ตรวจพื้นที่ว่างและสิทธิ์เข้าถึงไฟล์ แล้วลองใหม่',
        'Check storage space and file access, then try again.',
      );
    } catch (_) {
      message = restore
          ? tr(
              'กู้คืนไม่ได้ ตรวจรหัสผ่านและไฟล์สำรอง',
              'Could not restore. Check your password and backup file.',
            )
          : tr(
              'สำรองไม่สำเร็จ กรุณาลองใหม่',
              'Could not save backup. Try again.',
            );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: Scaffold(
      appBar: AppBar(title: Text(tr('สำรองและกู้คืน', 'Backup & restore'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(tr('สำรอง', 'Back up')),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(tr('กู้คืน', 'Restore')),
                ),
              ],
              selected: {restore},
              onSelectionChanged: busy
                  ? null
                  : (v) => setState(() {
                      restore = v.single;
                      message = '';
                      password.clear();
                      confirm.clear();
                    }),
            ),
            const SizedBox(height: 24),
            Text(
              restore
                  ? tr(
                      'เลือกไฟล์ .atc และใช้รหัสผ่านเดิม ระบบจะตรวจไฟล์ก่อนแทนที่คลัง',
                      'Pick a .atc file and use its original password. The file is verified before replacement.',
                    )
                  : tr(
                      'เก็บรูปทั้งสองด้าน อัลบั้ม เนกาทีฟ และม้วนที่ยังถ่ายหรือรอล้างไว้ในไฟล์เข้ารหัส หากลืมรหัสจะเปิดไฟล์ไม่ได้',
                      'Save both sides of prints, albums, negatives and unfinished rolls in an encrypted file. A lost password cannot be recovered.',
                    ),
            ),
            const SizedBox(height: 16),
            Text(
              tr(
                'ประวัติการโอนและการจับคู่ Bluetooth อยู่ในเครื่องเดิม เครื่องใหม่อาจกู้รูปที่เคยมอบให้เพื่อนจากไฟล์เก่าได้',
                'Bluetooth pairing and transfer history stay on the original device. An older backup on a new device may bring back prints you gave away.',
              ),
            ),
            const SizedBox(height: 20),
            for (final field in [password, if (!restore) confirm])
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: TextField(
                  controller: field,
                  enabled: !busy,
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    labelText: field == confirm
                        ? tr('ยืนยันรหัสผ่าน', 'Confirm password')
                        : tr('รหัสผ่าน', 'Password'),
                    helperText: field == password && !restore
                        ? tr('อย่างน้อย 12 ตัว', 'At least 12 characters')
                        : null,
                  ),
                ),
              ),
            if (busy)
              const LinearProgressIndicator()
            else
              FilledButton(
                onPressed: _submit,
                child: Text(
                  restore
                      ? tr('เลือกไฟล์สำรอง', 'Choose backup file')
                      : tr('สร้างไฟล์สำรอง', 'Create backup'),
                ),
              ),
            if (message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Semantics(liveRegion: true, child: Text(message)),
              ),
          ],
        ),
      ),
    ),
  );
}
