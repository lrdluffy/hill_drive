import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'audio.dart';
import 'game_page.dart';
import 'lobby_page.dart';
import 'physics.dart';
import 'profile.dart';
import 'shop_page.dart';
import 'strings.dart';
import 'style.dart';

void main() {
  Sound.enabled = true;
  runApp(const HillApp());
}

class HillApp extends StatelessWidget {
  const HillApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
            fontFamily: 'Vazirmatn',
            colorSchemeSeed: sky,
            scaffoldBackgroundColor: cream),
        builder: (_, child) => ValueListenableBuilder(
          valueListenable: english,
          builder: (_, en, __) => Directionality(
              textDirection: en ? TextDirection.ltr : TextDirection.rtl, child: child!),
        ),
        home: const HomePage(),
      );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  SharedPreferences? prefs;
  Profile? profile;
  bool failed = false;
  int car = 0, terrain = 0;
  late final lifecycle = AppLifecycleListener(
      onHide: Sound.pause, onShow: () {
    if (profile != null) Sound.apply(profile!);
  });

  @override
  void initState() {
    super.initState();
    lifecycle;
    load();
  }

  @override
  void dispose() {
    lifecycle.dispose();
    super.dispose();
  }

  Future<void> load() async {
    setState(() => failed = false);
    try {
      prefs = await SharedPreferences.getInstance();
      final text = prefs!.getString('profile');
      final loaded = text == null ? Profile() : Profile.decode(text);
      Sound.apply(loaded);
      english.value = loaded.english;
      if (mounted) setState(() => profile = loaded);
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  Future<void> save() async {
    try {
      if (!await prefs!.setString('profile', profile!.encode())) throw Exception();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(tr('ذخیره ناموفق بود. فضای خالی گوشی را بررسی کنید.'))));
      }
    }
  }

  Future<void> open(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    if (mounted) setState(() {});
  }

  void pick(Profile p, int i) {
    final had = p.unlocked.contains(i);
    if (!p.unlock(i)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr('سکه کافی نیست'))));
      return;
    }
    setState(() => car = i);
    if (!had) {
      Sound.effect('buy');
      save();
    }
  }

  Widget bar(String label, double value) => Row(children: [
        SizedBox(width: 64, child: Text(label, style: const TextStyle(fontSize: 12))),
        Expanded(child: LinearProgressIndicator(value: value, minHeight: 6)),
      ]);

  Widget terrainTile(int i, String name) {
    const gradients = [
      [Color(0xffc98a52), Color(0xff6b3f22)], // earth
      [Color(0xffbfe9ff), Color(0xff3f8fc9)], // ice
      [Color(0xff8a9448), Color(0xff333d1c)], // swamp
    ];
    const icons = [Icons.landscape, Icons.ac_unit, Icons.water_drop];
    return GestureDetector(
      onTap: () => setState(() => terrain = i),
      child: Container(
        height: 88,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: gradients[i]),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                width: 4, color: i == terrain ? orange : Colors.transparent)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(i == terrain ? Icons.check_circle : icons[i], color: Colors.white),
          Text(name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(blurRadius: 4)])),
        ]),
      ),
    );
  }

  Widget carCard(Profile p, int i, CarSpec c) => GestureDetector(
        onTap: () => pick(p, i),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(10),
          decoration: card(selected: i == car),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tr(c.name),
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.bold, color: navy)),
                if (!p.unlocked.contains(i)) Text('${tr('قفل')}، ${carCosts[i]} ${tr('سکه')}'),
                bar(tr('سرعت'), c.maxSpeed / 24),
                bar(tr('شتاب'), c.accel / 10),
                bar(tr('چسبندگی'), c.grip / 1.2),
                Text('${tr('وزن')}: ${c.mass.toInt()}', style: const TextStyle(color: navy)),
              ]),
            ),
            const SizedBox(width: 12),
            Container(
              width: 130,
              height: 100,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xffbfe3ff), Color(0xffe8c48f)])),
              child: Stack(children: [
                CarImage(i, p.paint[i], 122),
                if (i == car) const Icon(Icons.check_circle, color: orange),
              ]),
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final p = profile;
    return Scaffold(
      bottomNavigationBar: p == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                child: Row(children: [
                  Expanded(
                    child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                            backgroundColor: orange,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 60),
                            textStyle: const TextStyle(
                                fontFamily: 'Vazirmatn', fontSize: 22)),
                        onPressed: () => open(GamePage(p, car, terrain, save)),
                        icon: const Icon(Icons.flag),
                        label: Text(tr('شروع مسابقه'))),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                      tooltip: tr('فروشگاه و ارتقا'),
                      style: IconButton.styleFrom(
                          backgroundColor: navy, fixedSize: const Size(60, 60)),
                      iconSize: 30,
                      onPressed: () => open(ShopPage(p, car, save)),
                      icon: const Icon(Icons.storefront)),
                ]),
              ),
            ),
      body: failed
          ? Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(tr('خواندن اطلاعات ذخیره‌شده ناموفق بود')),
              FilledButton(onPressed: load, child: Text(tr('تلاش دوباره'))),
              if (prefs != null)
                TextButton(
                    onPressed: () async {
                      await prefs!.remove('profile');
                      await load();
                    },
                    child: Text(tr('حذف پیشرفت و شروع از نو'))),
            ]))
          : p == null
              ? const Center(child: CircularProgressIndicator())
              : Container(
                  decoration: background,
                  child: ListView(padding: const EdgeInsets.all(14), children: [
                  Stack(children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(alignment: Alignment.center, children: [
                        Image.asset('assets/header.png',
                            height: 150, width: double.infinity, fit: BoxFit.cover),
                        Text(tr('تپه‌نورد'),
                            style: TextStyle(
                                fontSize: 52,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                shadows: [
                                  Shadow(color: navy, offset: Offset(0, 4), blurRadius: 8)
                                ])),
                      ]),
                    ),
                    PositionedDirectional(
                      top: 8,
                      start: 8,
                      child: IconButton.filled(
                          tooltip: tr('تنظیمات صدا'),
                          icon: const Icon(Icons.settings),
                          onPressed: () => showModalBottomSheet(
                              context: context,
                              builder: (_) => SoundSettings(p, save))),
                    ),
                  ]),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                        '${tr('سکه‌ها')}: ${p.coins}    ${tr('رکورد این زمین')}: ${p.best[terrain]} ${tr('متر')}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: navy)),
                  ),
                  for (final (i, c) in cars.indexed) carCard(p, i, c),
                  const SizedBox(height: 4),
                  SwitchListTile(
                      title: const Text('English'),
                      value: p.english,
                      onChanged: (v) {
                        setState(() => english.value = p.english = v);
                        save();
                      }),
                  Row(children: [
                    for (final (i, t) in terrains.indexed)
                      Expanded(child: terrainTile(i, tr(t.name))),
                  ]),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                      icon: const Icon(Icons.people),
                      label: Text(tr('مسابقه آنلاین')),
                      onPressed: () => open(LobbyPage(
                          terrain: terrain,
                          onStart: (race, land) =>
                              open(GamePage(p, car, land, save, race: race))))),
                  SwitchListTile(
                      title: Text(tr('مسیر بی‌پایان')),
                      value: p.endless,
                      onChanged: (v) {
                        setState(() => p.endless = v);
                        save();
                      }),
                ])),
    );
  }
}
