import 'package:flutter/material.dart';
import 'audio.dart';
import 'physics.dart';
import 'profile.dart';
import 'style.dart';

class ShopPage extends StatefulWidget {
  final Profile profile;
  final int car;
  final Future<void> Function() save;
  const ShopPage(this.profile, this.car, this.save, {super.key});
  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  late int preview = widget.profile.paint[widget.car];

  DateTime _lastBuy = DateTime(0);

  void buy(bool Function() action) {
    // A quick second tap must not pay again.
    final now = DateTime.now();
    if (now.difference(_lastBuy) < const Duration(milliseconds: 600)) return;
    _lastBuy = now;
    var ok = false;
    setState(() => ok = action());
    if (ok) {
      Sound.effect('buy');
      widget.save();
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('سکه کافی نیست')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile, car = widget.car;
    final owned = p.owned[car].contains(preview);
    Widget item(String image, String title, String effect, String price,
            VoidCallback? onBuy) =>
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(8),
          decoration: card(),
          child: Row(children: [
            Image.asset('assets/$image.png', width: 56, height: 56),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.bold, color: navy)),
                Text(effect, style: const TextStyle(fontSize: 12, color: navy)),
              ]),
            ),
            FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: gold, foregroundColor: navy),
                onPressed: onBuy,
                child: Text(price)),
          ]),
        );
    return Scaffold(
      appBar: AppBar(
          backgroundColor: sky,
          foregroundColor: Colors.white,
          centerTitle: true,
          title: Text('فروشگاه ${cars[car].name}')),
      body: Container(
        decoration: background,
        child: ListView(padding: const EdgeInsets.all(14), children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text('سکه‌ها: ${p.coins}',
              style: const TextStyle(
                  fontSize: 18, color: navy, fontWeight: FontWeight.bold)),
        ),
        for (var i = 0; i < 3; i++)
          item(
              'up$i',
              '${upgradeNames[i]}، سطح ${p.levels[car][i]} از ۳',
              upgradeEffects[i],
              p.levels[car][i] == 3 ? 'کامل' : '${upgradeCosts[p.levels[car][i]]} سکه',
              p.levels[car][i] == 3 ? null : () => buy(() => p.upgrade(car, i))),
        item('nitro', 'نیترو، موجودی ${p.nitro}', '۳ ثانیه شتاب اضافه',
            '$nitroCost سکه', () => buy(p.buyNitro)),
        Center(
          child: Container(
            decoration: const BoxDecoration(
                gradient: RadialGradient(
                    colors: [Colors.white, Color(0x00ffffff)])),
            child: CarImage(car, preview, 240),
          ),
        ),
        Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
          for (var i = 0; i < paints.length; i++)
            ChoiceChip(
                label: Text(paintNames[i]),
                selected: preview == i,
                onSelected: (_) => setState(() => preview = i)),
        ]),
        FilledButton(
          style: FilledButton.styleFrom(
              backgroundColor: const Color(0xff5b3fd1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.all(14)),
          onPressed: p.paint[car] == preview
              ? null
              : () => buy(() => p.choosePaint(car, preview)),
          child: Text(p.paint[car] == preview
              ? 'رنگ فعلی'
              : owned ? 'انتخاب رنگ' : 'خرید با ${paintCosts[preview]} سکه'),
        ),
      ])),
    );
  }
}
