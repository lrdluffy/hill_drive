import 'package:flutter_test/flutter_test.dart';
import 'package:hill_drive/physics.dart';

World drive(Terrain t, double frame, int frames) {
  final w = World(cars[1], t);
  for (var i = 0; i < frames; i++) {
    w.advance(frame, gas: true);
  }
  return w;
}

void main() {
  const dirt = Terrain('d', 0, 0, 0.9, 0.1);
  const ice = Terrain('i', 0, 0, 0.25, 0.04);

  test('frame rate does not change the movement', () {
    expect(drive(dirt, 1 / 30, 90).x, closeTo(drive(dirt, 1 / 60, 180).x, 0.5));
  });

  test('ice gives less traction than dirt', () {
    expect(drive(ice, 1 / 60, 120).x, lessThan(drive(dirt, 1 / 60, 120).x));
  });

  test('a heavier car is slower in mud', () {
    double distance(double mass) {
      final w = World(CarSpec('t', '', mass, 20, 8, 1, 0.45, 1.3, 2),
          const Terrain('m', 0, 0, 0.7, 1.2));
      for (var i = 0; i < 180; i++) {
        w.advance(1 / 60, gas: true);
      }
      return w.x;
    }

    expect(distance(1400), lessThan(distance(900)));
  });

  test('each coin is collected only once', () {
    final w = World(cars[0], dirt);
    final (cx, cy) = w.coinAt(0);
    w
      ..x = cx
      ..y = cy;
    w.advance(0.05);
    w.advance(0.05);
    expect(w.picked, {0});
  });

  test('a fuel can refills the tank once', () {
    final w = World(cars[0], dirt);
    final (cx, cy) = w.canAt(0);
    w
      ..x = cx
      ..y = cy
      ..fuel = 10;
    w.advance(0.05);
    expect(w.fuel, 100);
    w.fuel = 10;
    w.advance(0.05);
    expect(w.fuel, 10);
  });

  test('finish line applies only when the road is not endless', () {
    for (final endless in [false, true]) {
      final w = World(cars[0], dirt, endless: endless)..x = World.finishX + 1;
      w.advance(0.05);
      expect(w.state, endless ? RunState.running : RunState.finished);
    }
  });

  test('wheels are never drawn inside the road after a landing', () {
    final w = World(cars[1], dirt)..y = 5;
    for (var i = 0; i < 120; i++) {
      w.advance(1 / 60);
      for (final side in [-1.0, 1.0]) {
        expect(w.wheelAt(side).$2, greaterThanOrEqualTo(w.car.radius - 0.001));
      }
    }
  });

  test('gas burns fuel', () {
    expect(drive(dirt, 1 / 60, 60).fuel, lessThan(100));
  });

  test('upside-down car ends the run', () {
    final w = World(cars[0], dirt)
      ..angle = 3.14
      ..y = 0.5;
    w.advance(0.1);
    expect(w.state, RunState.flipped);
  });
}
