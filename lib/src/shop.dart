import 'package:material_ui/material_ui.dart';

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
            Product.film =>
              'ใส่ฟิล์มลงกระเป๋าแล้ว · ${bag.stock}/${bag.bag} ม้วน',
            Product.bag => 'กระเป๋าจุได้ ${bag.bag} ม้วนแล้ว',
            Product.box => 'กล่องเนกาทีฟจุได้ ${bag.slots} ม้วนแล้ว',
          };
        });
      }
    } catch (_) {
      status = 'เพิ่มไม่ได้ กรุณาตรวจความจุอีกครั้ง';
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
          Icon(icon, size: 30, color: const Color(0xff36534a)),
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
                  ? 'เต็มแล้ว'
                  : widget.lab.freeShop
                  ? '0 พอยต์'
                  : 'เร็ว ๆ นี้',
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ร้านฟิล์ม')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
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
                    fontFamily: 'Pridi',
                    color: Color(0xffffefd2),
                    fontSize: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'กระเป๋าฟิล์ม',
                        style: TextStyle(
                          fontFamily: 'Mali',
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                        ),
                      ),
                      Text(
                        '${bag.stock} / ${bag.bag} ม้วน',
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
                                border: Border.all(
                                  color: const Color(0x88ffedcb),
                                ),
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
                      const Text(
                        'รับฟรีวันละ 1 ม้วนอัตโนมัติจนเต็มกระเป๋า แม้วันที่ไม่ได้เปิดแอป',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (widget.lab.freeShop)
                const Text('โหมดทดลอง · เลือกซื้อได้ฟรี ไม่มีการเรียกเก็บเงิน'),
              item(
                Product.film,
                Icons.local_movies_outlined,
                'ฟิล์ม 1 ม้วน',
                'ถ่ายได้ 12 รูป',
              ),
              const Divider(),
              item(
                Product.bag,
                Icons.shopping_bag_outlined,
                'ขยายกระเป๋า',
                '${bag.bag} → ${bag.bag + 5} ม้วน',
              ),
              const Divider(),
              item(
                Product.box,
                Icons.inventory_2_outlined,
                'ขยายกล่องเนกาทีฟ',
                '${bag.slots} → ${bag.slots + 5} ช่อง',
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
      ),
    ),
  );
}
