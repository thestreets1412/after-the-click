import 'package:material_ui/material_ui.dart';

import 'lab.dart';
import 'language.dart';

class StoragePage extends StatefulWidget {
  const StoragePage({super.key, required this.lab});
  final LocalLab lab;

  @override
  State<StoragePage> createState() => _StoragePageState();
}

String _size(int bytes) {
  var value = bytes.toDouble();
  const units = ['B', 'KiB', 'MiB', 'GiB', 'TiB'];
  var index = 0;
  while (value >= 1024 && index < units.length - 1) {
    value /= 1024;
    index++;
  }
  return '${value.toStringAsFixed(index == 0 ? 0 : 1)} ${units[index]}';
}

class _StoragePageState extends State<StoragePage> {
  late Future<StorageUsage> usage = widget.lab.storageUsage();

  void refresh() {
    setState(() {
      usage = widget.lab.storageUsage();
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(tr('พื้นที่จัดเก็บ', 'Storage')),
      actions: [
        IconButton(
          tooltip: tr('ตรวจอีกครั้ง', 'Refresh'),
          onPressed: refresh,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: FutureBuilder<StorageUsage>(
            future: usage,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: TextButton(
                    onPressed: refresh,
                    child: Text(
                      tr(
                        'อ่านข้อมูลไม่ได้ แตะเพื่อลองอีกครั้ง',
                        'Storage unavailable. Tap to retry.',
                      ),
                    ),
                  ),
                );
              }
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              return details(snapshot.requireData);
            },
          ),
        ),
      ),
    ),
  );

  Widget details(StorageUsage data) {
    final shots = data.estimatedShots;
    final free = data.freeBytes;
    final categories = [
      (
        tr('ฟิล์มและเนกาทีฟ', 'Film and negatives'),
        data.sourceBytes,
        const Color(0xffa13c20),
      ),
      (tr('รูปอัด', 'Prints'), data.renderBytes, const Color(0xff284d45)),
      (
        tr('ฐานข้อมูลและบันทึก', 'Database and notes'),
        data.databaseBytes,
        const Color(0xffab7827),
      ),
    ];
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xff26463f),
            borderRadius: BorderRadius.circular(14),
          ),
          child: DefaultTextStyle.merge(
            style: const TextStyle(
              color: Color(0xffffefd2),
              fontFamily: 'Pridi',
              fontSize: 16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr('พื้นที่ว่างในเครื่อง', 'Free on device')),
                Text(
                  free == null ? tr('ตรวจไม่ได้', 'Unavailable') : _size(free),
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (shots != null)
                  Text(
                    shots == 0
                        ? tr(
                            'พื้นที่ใกล้เต็ม ควรเพิ่มพื้นที่ว่างก่อนถ่ายต่อ',
                            'Storage is low. Free up space before shooting.',
                          )
                        : tr(
                            'เก็บเพิ่มได้ประมาณ $shots ภาพ',
                            'Room for about $shots more shots',
                          ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          '${tr("คลังรูป", "Photo library")} · ${_size(data.libraryBytes)}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Row(
            children: [
              for (final (_, bytes, color) in categories)
                if (bytes > 0)
                  Expanded(
                    flex: bytes,
                    child: ColoredBox(
                      color: color,
                      child: const SizedBox(height: 10),
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final (label, bytes, color) in categories)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(Icons.circle, size: 12, color: color),
                const SizedBox(width: 10),
                Expanded(child: Text(label)),
                Text(_size(bytes)),
              ],
            ),
          ),
        const Divider(height: 32),
        if (data.pendingPrintBytes > 0)
          Text(
            tr(
              'เผื่อพื้นที่สำหรับภาพที่ยังไม่ได้เปิดซอง ${_size(data.pendingPrintBytes)}',
              'Space estimated for undeveloped and unopened rolls: ${_size(data.pendingPrintBytes)}',
            ),
          ),
        if (shots != null)
          Text(
            data.sourceCount == 0
                ? tr(
                    'ประเมินจาก 4 MiB ต่อภาพ รวมเนกาทีฟและรูปอัด ขนาดจริงขึ้นอยู่กับภาพ',
                    'Estimate uses 4 MiB per shot including the negative and print. Actual sizes vary.',
                  )
                : tr(
                    'ประเมินจากขนาดเฉลี่ยของภาพในเครื่อง รวมพื้นที่สำหรับเนกาทีฟและรูปอัด',
                    'Estimate uses your average image size and includes space for both negatives and prints.',
                  ),
          ),
        const SizedBox(height: 12),
        Text(
          tr(
            'รูปอัดซ้ำใช้ไฟล์ร่วมกัน ทิ้งเพียงใบเดียวจึงอาจไม่ได้พื้นที่คืน',
            'Reprints share a file. Removing one copy may not free up space.',
          ),
        ),
      ],
    );
  }
}
