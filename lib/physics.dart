import 'dart:math';

class CarSpec {
  final String name, info;
  final double mass, maxSpeed, accel, grip, radius, halfBase, stability;
  const CarSpec(this.name, this.info, this.mass, this.maxSpeed, this.accel,
      this.grip, this.radius, this.halfBase, this.stability);
}

class Terrain {
  final String name;
  final double amp, freq, grip, resist;
  const Terrain(this.name, this.amp, this.freq, this.grip, this.resist);

  double height(double x) {
    final ramp = ((x - 8) / 15).clamp(0.0, 1.0);
    return amp * ramp * (sin(x * freq) + 0.4 * sin(x * freq * 2.3));
  }

  double slope(double x) => (height(x + 0.05) - height(x - 0.05)) / 0.1;
}

const cars = [
  CarSpec('آفرود', 'چرخ بزرگ و چسبنده، سرعت کمتر', 1400, 14, 7, 1.1, 0.6, 1.3, 2.0),
  CarSpec('مسابقه‌ای', 'سریع و پرشتاب، ضعیف در باتلاق', 900, 24, 9.5, 0.95, 0.38, 1.2, 1.2),
  CarSpec('خرچنگی', 'پهن و متعادل، شتاب کم', 1100, 17, 6.5, 1.0, 0.48, 1.7, 3.0),
];

const terrains = [
  Terrain('تپه‌های خاکی', 1.2, 0.22, 0.9, 0.10),
  Terrain('مسیر یخی', 0.7, 0.18, 0.25, 0.04),
  Terrain('باتلاق', 0.8, 0.25, 0.7, 1.2),
];

enum RunState { running, finished, flipped, outOfFuel }

class World {
  static const step = 1 / 120, gravity = 9.81, wheelDrop = 0.6, finishX = 250.0;
  static const maxSamples = 3000;
  final CarSpec car;
  final Terrain terrain;
  double x = 0, y = 0, vx = 0, vy = 0, angle = 0, spin = 0, fuel = 100;
  double _pending = 0, nitroTime = 0;
  final int engine, tires, suspension;
  int nitro;
  final bool endless;
  RunState state = RunState.running;

  /// Car position and angle, ten samples per second, for the ghost car.
  final track = <List<double>>[];
  int _ticks = 0;
  double get time => _ticks * step;
  static const coinStart = 12.0, coinGap = 8.0, canStart = 50.0, canGap = 100.0;
  final picked = <int>{}, usedCans = <int>{};

  (double, double) coinAt(int i) {
    final cx = coinStart + i * coinGap;
    return (cx, terrain.height(cx) + 1.0);
  }

  (double, double) canAt(int i) {
    final cx = canStart + i * canGap;
    return (cx, terrain.height(cx) + 1.0);
  }

  bool _touches((double, double) item) =>
      (item.$1 - x).abs() < 1.4 && (item.$2 - y).abs() < 1.4;

  World(this.car, this.terrain,
      {this.engine = 0, this.tires = 0, this.suspension = 0, this.nitro = 0, this.endless = false}) {
    y = terrain.height(0) + wheelDrop + car.radius;
  }

  int get coins => max(0, x ~/ 10) + picked.length;

  bool useNitro() {
    if (nitro <= 0 || nitroTime > 0 || fuel <= 0 || state != RunState.running) {
      return false;
    }
    nitro--;
    nitroTime = 3;
    return true;
  }

  /// Fixed time step, so the result does not depend on the frame rate.
  void advance(double dt, {bool gas = false, bool brake = false}) {
    _pending += min(dt, 0.25);
    while (_pending >= step && state == RunState.running) {
      _tick(gas, brake);
      _pending -= step;
    }
  }

  (double, double) toWorld(double lx, double ly) => (
        x + lx * cos(angle) - ly * sin(angle),
        y + lx * sin(angle) + ly * cos(angle)
      );

  /// Where to draw a wheel: the suspension gives way, so it stays on the road.
  (double, double) wheelAt(double side) {
    final (wx, wy) = toWorld(side * car.halfBase, -wheelDrop);
    final s = terrain.slope(wx), len = sqrt(1 + s * s);
    final depth = max(0.0, car.radius - (wy - terrain.height(wx)) / len);
    return (wx - s / len * depth, wy + depth / len);
  }

  void _tick(bool gas, bool brake) {
    if (_ticks++ % 12 == 0 && track.length < maxSamples) {
      track.add([for (final v in [x, y, angle]) (v * 100).round() / 100]);
    }
    final m = car.mass;
    final boost = nitroTime > 0;
    final driving = (gas || boost) && fuel > 0;
    nitroTime = max(0, nitroTime - step);
    var fx = 0.0, fy = -m * gravity, torque = 0.0;
    var grounded = false;

    for (final side in [-1.0, 1.0]) {
      final (wx, wy) = toWorld(side * car.halfBase, -wheelDrop);
      final s = terrain.slope(wx), len = sqrt(1 + s * s);
      final nx = -s / len, ny = 1 / len, tx = 1 / len, ty = s / len;
      final depth = car.radius - (wy - terrain.height(wx)) / len;
      if (depth <= 0) continue;
      grounded = true;
      final rx = wx - nx * car.radius - x, ry = wy - ny * car.radius - y;
      final pvx = vx - spin * ry, pvy = vy + spin * rx;
      final vn = pvx * nx + pvy * ny, vt = pvx * tx + pvy * ty;
      final normal = max(0.0, m * 90 * depth - m * 7 * (1 + 0.25 * suspension) * vn);
      var drive = 0.0;
      final top = car.maxSpeed * (1 + 0.08 * engine) * (boost ? 1.4 : 1);
      if (driving && vt < top) {
        drive = m * car.accel * (1 + 0.12 * engine) * (boost ? 1.8 : 1) / 2;
      }
      if (brake) drive = -vt.clamp(-1.0, 1.0) * m * 5;
      final limit = car.grip * (1 + 0.15 * tires) * terrain.grip * normal;
      // Weight and small wheels make a car sink on soft ground.
      final mud = terrain.resist * (m / 1100) * pow(0.45 / car.radius, 2);
      final f = drive.clamp(-limit, limit) - vt * mud * m / 2;
      final px = normal * nx + f * tx, py = normal * ny + f * ty;
      fx += px;
      fy += py;
      torque += rx * py - ry * px;
    }

    var spinAccel = torque / (m * 1.2) - spin * car.stability * (1 + 0.25 * suspension);
    if (!grounded) spinAccel += (driving ? 2.5 : 0) - (brake ? 2.5 : 0);
    vx += fx / m * step;
    vy += fy / m * step;
    spin += spinAccel * step;
    x += vx * step;
    y += vy * step;
    angle += spin * step;
    if (driving) fuel = max(0, fuel - 3 * step);

    // Only the nearest item can be in reach, so the road can be endless.
    final coin = ((x - coinStart) / coinGap).round();
    if (coin >= 0 && _touches(coinAt(coin))) picked.add(coin);
    final can = ((x - canStart) / canGap).round();
    if (can >= 0 && !usedCans.contains(can) && _touches(canAt(can))) {
      usedCans.add(can);
      fuel = 100;
    }

    final (hx, hy) = toWorld(0, 0.8);
    if (hy <= terrain.height(hx)) {
      state = RunState.flipped;
    } else if (!endless && x >= finishX) {
      state = RunState.finished;
    } else if (fuel <= 0 && vx.abs() < 0.5) {
      state = RunState.outOfFuel;
    }
  }
}
