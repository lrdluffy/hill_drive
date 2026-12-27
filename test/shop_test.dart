import 'package:flutter_test/flutter_test.dart';
import 'package:hill_drive/physics.dart';
import 'package:hill_drive/profile.dart';

void main() {
  test('purchases respect balance and level limit', () {
    final p = Profile();
    expect(p.upgrade(0, 0), isFalse);
    p.coins = 1000;
    for (var i = 0; i < 3; i++) {
      expect(p.upgrade(0, 0), isTrue);
    }
    expect(p.upgrade(0, 0), isFalse);
    expect(p.coins, 1000 - 270);
  });

  test('progress survives encoding', () {
    final p = Profile()..coins = 50;
    p.choosePaint(1, 2);
    p.buyNitro();
    final q = Profile.decode(p.encode());
    expect([q.coins, q.nitro, q.paint[1]], [32, 1, 2]);
  });

  test('one nitro is consumed once while active', () {
    final w = World(cars[0], terrains[0], nitro: 2);
    expect(w.useNitro(), isTrue);
    expect(w.useNitro(), isFalse);
    expect(w.nitro, 1);
  });

  test('tire upgrade helps on ice', () {
    double distance(int tires) {
      final w = World(cars[1], const Terrain('i', 0, 0, 0.25, 0.04), tires: tires);
      for (var i = 0; i < 120; i++) {
        w.advance(1 / 60, gas: true);
      }
      return w.x;
    }

    expect(distance(3), greaterThan(distance(0)));
  });
}
