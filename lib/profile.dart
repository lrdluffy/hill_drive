import 'dart:convert';
import 'dart:math';

const upgradeNames = ['موتور', 'لاستیک', 'تعلیق'];
const upgradeEffects = [
  'هر سطح: ۱۲٪ شتاب و ۸٪ سرعت بیشتر',
  'هر سطح: ۱۵٪ چسبندگی بیشتر',
  'هر سطح: ضربه‌گیری و تعادل بهتر',
];
const upgradeCosts = [40, 80, 150];
const nitroCost = 15;
const carCosts = [0, 100, 200];
const paints = [0xffff5722, 0xff1e88e5, 0xff8e24aa, 0xfffdd835];
const paintNames = ['نارنجی', 'آبی', 'بنفش', 'زرد'];
const paintCosts = [0, 2, 3, 5];

/// Saved progress. Every purchase checks and pays in one synchronous step.
class Profile {
  int coins = 0, nitro = 0;
  double music = 0.5, sfx = 0.8;
  bool muted = false, endless = false, english = false;
  final unlocked = <int>{0};
  final levels = List.generate(3, (_) => [0, 0, 0]);
  final owned = List.generate(3, (_) => <int>{0});
  final paint = [0, 0, 0];
  final best = [0, 0, 0];

  /// Best run of every car and terrain pair.
  final ghosts = <String, List<List<double>>>{};

  void saveGhost(int car, int terrain, List<List<double>> track) {
    final old = ghosts['$car-$terrain'];
    if (track.isNotEmpty && (old == null || track.last[0] > old.last[0])) {
      ghosts['$car-$terrain'] = List.of(track);
    }
  }

  Profile();

  bool _pay(int cost) {
    if (coins < cost) return false;
    coins -= cost;
    return true;
  }

  bool upgrade(int car, int part) {
    final level = levels[car][part];
    if (level >= upgradeCosts.length || !_pay(upgradeCosts[level])) return false;
    levels[car][part]++;
    return true;
  }

  bool buyNitro() {
    if (!_pay(nitroCost)) return false;
    nitro++;
    return true;
  }

  bool unlock(int car) {
    if (unlocked.contains(car)) return true;
    if (!_pay(carCosts[car])) return false;
    unlocked.add(car);
    return true;
  }

  /// Buys the color if needed, then selects it.
  bool choosePaint(int car, int color) {
    if (!owned[car].contains(color)) {
      if (!_pay(paintCosts[color])) return false;
      owned[car].add(color);
    }
    paint[car] = color;
    return true;
  }

  void record(int terrain, int distance, int earned) {
    coins += earned;
    best[terrain] = max(best[terrain], distance);
  }

  String encode() => jsonEncode({
        'coins': coins,
        'nitro': nitro,
        'levels': levels,
        'owned': [for (final s in owned) s.toList()],
        'paint': paint,
        'best': best,
        'unlocked': unlocked.toList(),
        'music': music,
        'sfx': sfx,
        'muted': muted,
        'endless': endless,
        'english': english,
        'ghosts': ghosts,
      });

  Profile.decode(String text) {
    final j = jsonDecode(text) as Map<String, dynamic>;
    coins = j['coins'] as int;
    unlocked.addAll((j['unlocked'] as List? ?? []).cast<int>());
    music = (j['music'] as num? ?? 0.5).toDouble();
    sfx = (j['sfx'] as num? ?? 0.8).toDouble();
    muted = j['muted'] as bool? ?? false;
    endless = j['endless'] as bool? ?? false;
    english = j['english'] as bool? ?? false;
    nitro = j['nitro'] as int;
    for (final e in (j['ghosts'] as Map? ?? {}).entries) {
      ghosts[e.key as String] = [
        for (final s in e.value as List) [for (final v in s as List) (v as num).toDouble()]
      ];
    }
    for (var i = 0; i < 3; i++) {
      levels[i].setAll(0, (j['levels'][i] as List).cast<int>());
      owned[i].addAll((j['owned'][i] as List).cast<int>());
    }
    paint.setAll(0, (j['paint'] as List).cast<int>());
    best.setAll(0, (j['best'] as List).cast<int>());
  }
}
