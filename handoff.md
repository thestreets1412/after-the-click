# After the Click · ส่งต่องาน M1 บน Windows (WIP)

**สถานะ WIP** มีซอร์สระบบข้อมูลในเครื่องและชุดทดสอบจริงใน branch `feat/m1-local-data` ต่อจาก `prototype/m0-experience` ที่ `68f37cd` ยังไม่ได้ปิด M1 หรือเริ่ม M2 สถานะใน README เดิมเป็นของช่วงวางแผน

ต้นแบบ [M0](docs/M0.md) เปิดและลองใน Chrome บนมือถือแล้ว ยังไม่มีผลครบ U01–U09 ส่วน M1 เป็น Flutter package ที่ทดสอบผ่าน Dart API ยังไม่มีหน้าจอ แอปติดตั้ง กล้อง หรือการแจ้งเตือนจริง อ่าน [แผนรายช่วง](docs/PHASES.md) และ [กติกากับเกณฑ์ตรวจรับ](docs/PROJECT_PLAN.md) ประกอบ

## เริ่มบน PC

เปิด PowerShell ในโฟลเดอร์ที่จะเก็บโครงการ เตรียม Git และ Flutter ใน PATH รุ่นที่ใช้ทดสอบบน Linux คือ Flutter 3.50.3 กับ Dart 3.14.3 ใช้ Dart ที่มากับ Flutter และเก็บ `pubspec.lock` ไว้ การดึง SDK, packages และ native SQLite ครั้งแรกอาจต้องใช้อินเทอร์เน็ต ระบบข้อมูลขณะใช้งานไม่มี backend

```powershell
git clone --branch feat/m1-local-data https://github.com/thestreets1412/after-the-click.git
Set-Location after-the-click
git status --short --branch
flutter --version
dart --version
flutter pub get --enforce-lockfile
dart run build_runner build
git diff -- lib/src/database.g.dart
flutter analyze --no-pub
```

แก้ lint ที่ระบุด้านล่างแล้วตรวจซ้ำ จาก root เดิมใช้คำสั่งต่อไปนี้เพื่อตรวจงานบน Windows คำสั่งสุดท้ายสร้างโปรเซสลูกและข้อมูลสมมติในพื้นที่ทดสอบชั่วคราว ให้เรียกแบบไม่มีอาร์กิวเมนต์

```powershell
flutter analyze --no-pub
flutter test --no-pub --reporter expanded test/migration_test.dart test/recovery_test.dart
flutter test --no-pub --reporter expanded
dart run tool/crash_probe.dart
```

## สถานะงานที่ส่งต่อ

| งาน | มีอะไรใน branch | ตรวจแล้วและข้อจำกัด |
| --- | --- | --- |
| M1-01 | [Roll](lib/src/domain.dart) และ [LocalLab](lib/src/lab.dart) ใช้ Clock ที่ส่งเข้าได้ หนึ่งม้วนกำลังถ่าย 12 เฟรม กำหนดรับ UTC +48 ชั่วโมง รับก่อนเปิด | A02–A04 ทดสอบการถ่ายต่อ ส่งซ้ำ ก่อนและตรงกำหนด ย้อนเวลาแล้วไม่ถอยสถานะ ใช้เวลาจำลอง |
| M1-02 | [Drift schema](lib/src/schema.drift), [migration](lib/src/database.dart) และ database.g.dart ที่สร้างด้วย build_runner | A06–A07 ตรวจกล่องเริ่มที่ 10 ม้วน อัลบั้มกำหนดความจุแยกได้ ยังไม่กำหนดค่าจริง การทิ้งรูปและเนกาทีฟมีผลคนละส่วน |
| M1-03 | [ไฟล์](lib/src/files.dart) และ [journal](lib/src/journal.dart) แปลง JPEG/PNG เป็น PNG ล้าง metadata เขียน staging ตรวจการถอดรหัส ขนาด และ SHA-256 ก่อน rename และ commit ชุดข้อมูล | ตรวจไฟล์ที่ยังมีผู้อ้างอิงก่อนลบ ตรวจซ่อมรูปอัดจากต้นฉบับเมื่อมีสิทธิ์อยู่ ไม่สามารถกู้ภาพหากแหล่งที่ใช้ได้หายหมด |
| M1-04 | [ชุดทดสอบการกู้คืน](test/recovery_test.dart) และ [โปรเซสทดสอบ](tool/crash_probe.dart) | A08–A09 จำลองข้อผิดพลาดระหว่างถ่าย รับ เปิด อัด และทิ้ง รวมพื้นที่ไม่พอและ SQLITE_FULL แบบฉีดข้อผิดพลาด ยังไม่ได้ทำให้ดิสก์จริงเต็ม |

### หลักฐานจากการรันเดิมบน Linux

- สร้างโค้ด Drift สำเร็จ ผลล่าสุดของ `flutter test --no-pub -r expanded` ผ่าน **61/61** รวม domain 10, acceptance 10, files 8, migration 1 และ recovery 32 เป็นผลชั้นข้อมูลด้วยภาพสมมติ ไม่มีการรันชุดใหญ่ซ้ำในรอบส่งต่อ
- [การซ้อม migration](test/migration_test.dart) รอบแรกพบข้อมูลม้วนกำลังล้างขาดเฟรม แก้ fixture แล้วผ่านทั้งรอบแยกและรอบรวม สร้างฐานจริงบนดิสก์จาก [schema v1 สมมติ](test/fixtures/v1.sql) ใส่ข้อมูล ปิดฐานแล้วคัดลอก อัปเกรดสำเนาเป็น v2 เพิ่ม cover_id และ index เปิดซ้ำ ตรวจแถว รูป ข้อความ สิทธิ์ และ integrity/foreign keys ไม่มีประวัติ release v1 จริง
- `dart run tool/crash_probe.dart` ให้โปรเซสลูกออกด้วยรหัส 77 โดยไม่เรียก close แล้วเปิดที่เก็บเดิมสองครั้งต่อจุด ครบ 14 ผลตามตาราง ตัวเลขเป็นผลหลังเปิดแต่ละครั้ง ไม่ครอบคลุมไฟดับจริงหรือการที่ OS มือถือปิดแอป

| จุดหยุด | งาน | เฟรม / แถว assets / ไฟล์ หลังเปิดครั้งที่ 1 และ 2 | สิทธิ์อัดเพิ่ม |
| --- | --- | --- | --- |
| journal | ถ่าย ยังไม่มีไฟล์ครบ | 0 / 0 / 0 | ไม่มี |
| staged, renamed, beforeCommit, committed | ถ่าย ทดสอบแยก 4 จุด | 1 / 1 / 1 ทุกจุด | ยังไม่เปิดซอง |
| beforeCleanup, removed | ทิ้งเนกาทีฟ ทดสอบแยก 2 จุด | 1 / 1 / 1 เหลือภาพอัดที่อ่านได้ | ไม่มี |

### ทำต่อเรียงลำดับ

1. แก้ `curly_braces_in_flow_control_structures` ใน [test/recovery_test.dart](test/recovery_test.dart#L258) โดยใส่วงเล็บปีกกาให้ if ในกรณีจำลอง SQLITE_FULL รอบล่าสุด `flutter analyze` เหลือ info นี้ 1 จุด ยังไม่ผ่านแบบสะอาด
2. ตรวจ codegen, lint และชุดทดสอบบน Windows ตามคำสั่งด้านบน เทียบผล probe ทั้งสองรอบ โดยเฉพาะ file locking, rename และ symlink ซึ่งยังไม่ได้ตรวจบน Windows ห้ามล้างฐานเพื่อแก้ปัญหาการกู้คืน
3. ทบทวนข้อจำกัดก่อนปิด M1 ใช้ [API สาธารณะ](lib/after_the_click.dart) ผ่าน LocalLab.open กับไดเรกทอรีส่วนตัวถาวร หนึ่งเจ้าของต่อที่เก็บใน isolate เดียว คำสั่งถ่ายหรืออัดซ้ำต้องใช้ operation ID เดิมเมื่อ retry และตรวจ operationStatus หากไม่แน่ใจผล commit ระบบต้องให้ host ระบุพื้นที่ที่ยกเว้น backup และส่ง availableBytes เพื่อเช็กพื้นที่ล่วงหน้า ยังไม่ได้ยืนยันการแยก backup พื้นที่จริง หรือการใช้หน่วยความจำกับภาพจากมือถือ เก็บข้อค้างเหล่านี้ไว้ส่งต่อก่อนเริ่มงานกล้อง
