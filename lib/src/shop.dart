import 'package:material_ui/material_ui.dart';

import 'camera_cabinet.dart';
import 'bangkok_art.dart';
import 'language.dart';
import 'lab.dart';

class FilmShop extends StatefulWidget {
  const FilmShop({super.key, required this.lab, required this.initial});
  final LocalLab lab;
  final Inventory initial;
  @override
  State<FilmShop> createState() => _FilmShopState();
}

class _FilmShopState extends State<FilmShop> {
  late Inventory bag = widget.initial;
  bool busy = false;
  String status = '';
  Future<void> buy(Product product) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final next = await widget.lab.purchase(product);
      if (mounted) {
        setState(() {
          bag = next;
          status = switch (product) {
            Product.film => tr(
              'ใส่ฟิล์มลงกระเป๋าแล้ว · ${bag.stock}/${bag.bag} ม้วน',
              'Added one roll · ${bag.stock}/${bag.bag} rolls',
            ),
            Product.bag => tr(
              'กระเป๋าจุได้ ${bag.bag} ม้วนแล้ว',
              'Your bag now holds ${bag.bag} rolls',
            ),
            Product.box => tr(
              'กล่องเนกาทีฟจุได้ ${bag.slots} ม้วนแล้ว',
              'Your box now holds ${bag.slots} rolls',
            ),
          };
        });
      }
    } catch (_) {
      status = tr(
        'เพิ่มไม่ได้ กรุณาตรวจความจุอีกครั้ง',
        'Check your remaining space and try again',
      );
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget item(Product product, IconData icon, String title, String detail) {
    final full = product == Product.film && bag.stock >= bag.bag;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xfffff5db),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xffdbcbb6)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(7),
              child: Icon(icon, size: 23, color: const Color(0xff36534a)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                Text(detail),
              ],
            ),
          ),
          const SizedBox(width: 6),
          FilledButton(
            onPressed: busy || full || !widget.lab.freeShop
                ? null
                : () => buy(product),
            child: Text(
              full
                  ? tr('เต็มแล้ว', 'Full')
                  : widget.lab.freeShop
                  ? tr('0 พอยต์', '0 points')
                  : tr('เร็ว ๆ นี้', 'Coming soon'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr('ร้านฟิล์ม', 'Film shop'))),
    body: SafeArea(
      child: CabinetLayout(
        preview: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: Color(0xffdbcbb6)),
            ),
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            color: const Color(0xfffff5db),
            child: InkWell(
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute(
                  builder: (_) => CameraCabinet(lab: widget.lab),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const BangkokArt(height: 90),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.camera_alt_outlined,
                          color: Color(0xff994529),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tr('ตู้สะสมกล้อง', 'Camera cabinet'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                              Text(
                                tr(
                                  'ลองโทนฟิล์ม · เลือกกล้อง',
                                  'Preview film · Choose a camera',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xff26463f),
              borderRadius: BorderRadius.circular(14),
            ),
            child: DefaultTextStyle.merge(
              style: const TextStyle(
                fontFamily: 'Pridi',
                color: Color(0xffffefd2),
                fontSize: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('กระเป๋าฟิล์ม', 'Film bag'),
                    style: TextStyle(
                      fontFamily: 'Mali',
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                  Text(
                    tr(
                      '${bag.stock} / ${bag.bag} ม้วน',
                      '${bag.stock} / ${bag.bag} rolls',
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 30,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: List.generate(
                      10,
                      (i) => Expanded(
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          height: 35,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0x88ffedcb)),
                            color: i < (bag.stock * 10 / bag.bag).ceil()
                                ? const Color(0xffe9a84b)
                                : null,
                          ),
                          child: i < (bag.stock * 10 / bag.bag).ceil()
                              ? const FittedBox(
                                  child: Text(
                                    '12',
                                    style: TextStyle(
                                      color: Color(0xff412c1a),
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    tr(
                      'รับฟรีวันละ 1 ม้วนอัตโนมัติจนเต็มกระเป๋า แม้วันที่ไม่ได้เปิดแอป',
                      'Get one free roll every day until your bag is full, even on days you stay away.',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
        ],
        choices: [
          if (widget.lab.freeShop)
            Text(
              tr(
                'โหมดทดลอง · เลือกซื้อได้ฟรี ไม่มีการเรียกเก็บเงิน',
                'Trial mode · All purchases are free',
              ),
            ),
          item(
            Product.film,
            Icons.local_movies_outlined,
            tr('ฟิล์ม 1 ม้วน', '1 roll'),
            tr('ถ่ายได้ 12 รูป', '12 exposures'),
          ),
          const Divider(),
          item(
            Product.bag,
            Icons.shopping_bag_outlined,
            tr('ขยายกระเป๋า', 'Expand bag'),
            tr(
              '${bag.bag} → ${bag.bag + 5} ม้วน',
              '${bag.bag} → ${bag.bag + 5} rolls',
            ),
          ),
          const Divider(),
          item(
            Product.box,
            Icons.inventory_2_outlined,
            tr('ขยายกล่องเนกาทีฟ', 'Expand negative box'),
            tr(
              '${bag.slots} → ${bag.slots + 5} ช่อง',
              '${bag.slots} → ${bag.slots + 5} slots',
            ),
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              status,
              style: const TextStyle(
                color: Color(0xffac3818),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
