import 'dart:math';
import 'package:flutter/material.dart';
import 'physics.dart';

class GamePainter extends CustomPainter {
  final World w;
  GamePainter(this.w);

  static const k = 34.0;

  @override
  void paint(Canvas canvas, Size size) {
    final ice = w.terrain.grip < 0.5, mud = w.terrain.resist > 1;
    Paint fill(Color c) => Paint()..color = c;

    final sky = ice
        ? const [Color(0xff7fa8d9), Color(0xffeaf6ff)]
        : mud
            ? const [Color(0xff7d8b8f), Color(0xffd6dcc4)]
            : const [Color(0xff4fb3f6), Color(0xffffe8c2)];
    canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: sky)
              .createShader(Offset.zero & size));
    for (var i = 0; i < 4; i++) {
      final span = size.width + 160;
      final cx = (i * span / 4 - w.x * 3) % span - 80;
      final cy = size.height * (i.isEven ? 0.24 : 0.32);
      for (final (dx, r) in [(-24.0, 16.0), (0.0, 24.0), (26.0, 18.0)]) {
        canvas.drawCircle(Offset(cx + dx, cy), r, fill(const Color(0xccffffff)));
      }
    }
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.2), 44,
        fill(const Color(0x55fff3b0)));
    canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.2), 28,
        fill(const Color(0xfffff3b0)));

    // Distant mountains.
    final peaks = Path()..moveTo(0, size.height);
    for (var i = -1; i < size.width / 90 + 2; i++) {
      final px = i * 90.0 - (w.x * k * 0.08) % 180;
      peaks.lineTo(px, size.height * (i.isEven ? 0.34 : 0.48));
    }
    peaks.lineTo(size.width, size.height);
    canvas.drawPath(
        peaks, fill(ice ? const Color(0xffa9c4e8) : const Color(0xff6f9fd0)));

    // Far hills move slower than the road, which gives depth.
    final far = Path()..moveTo(0, size.height);
    for (var px = 0.0; px <= size.width + 16; px += 16) {
      final t = (px + w.x * k * 0.2) / 110;
      far.lineTo(px, size.height * 0.5 - 40 * sin(t) - 18 * sin(t * 2.7));
    }
    far.lineTo(size.width + 16, size.height);
    canvas.drawPath(
        far,
        fill(ice
            ? const Color(0xffb7d3e8)
            : mud ? const Color(0xff8f9a7a) : const Color(0xff8fc98a)));

    // Pine trees on the far hills.
    for (var i = 0; i < size.width / 70 + 2; i++) {
      final px = i * 70.0 - (w.x * k * 0.2) % 70;
      final t = (px + w.x * k * 0.2) / 110;
      final base = size.height * 0.5 - 40 * sin(t) - 18 * sin(t * 2.7) + 14;
      canvas.drawPath(
          Path()
            ..addPolygon([
              Offset(px - 14, base), Offset(px, base - 46), Offset(px + 14, base),
            ], true),
          fill(mud ? const Color(0xff52603c) : const Color(0xff2f7d55)));
    }

    Offset screen(double x, double y) => Offset(
        size.width * 0.35 + (x - w.x) * k, size.height * 0.6 - (y - w.y) * k);

    final ground = Path()..moveTo(0, size.height);
    for (var px = 0.0; px <= size.width + 8; px += 8) {
      final x = w.x + (px - size.width * 0.35) / k;
      ground.lineTo(px, screen(x, w.terrain.height(x)).dy);
    }
    ground.lineTo(size.width + 8, size.height);
    final earth = ice
        ? const [Color(0xffcfe8f5), Color(0xff3f6f95)]
        : mud
            ? const [Color(0xff5a5a36), Color(0xff1f2414)]
            : const [Color(0xff9a6a43), Color(0xff3b2416)];
    canvas.drawPath(
        ground,
        Paint()
          ..shader = LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: earth)
              .createShader(Rect.fromLTWH(0, size.height * 0.45, size.width, size.height * 0.55)));
    final first = ((w.x - size.width * 0.35 / k) / 0.6).floor();
    for (var n = first; n < first + size.width / (0.6 * k) + 2; n++) {
      final x = n * 0.6;
      for (var row = 0; row < 3; row++) {
        final seed = (n * 37 + row * 91) % 17;
        final at = screen(x, w.terrain.height(x) - 0.6 - row * 1.3 - seed * 0.05);
        canvas.drawOval(
            Rect.fromCenter(center: at, width: 5.0 + seed % 7, height: 4.0 + seed % 4),
            fill(seed.isEven ? const Color(0x33000000) : const Color(0x33ffffff)));
      }
    }

    // Coloured top layer: grass, snow or moss.
    final edge = Path();
    for (var px = 0.0; px <= size.width + 8; px += 8) {
      final x = w.x + (px - size.width * 0.35) / k;
      final y = screen(x, w.terrain.height(x)).dy + 5;
      px == 0 ? edge.moveTo(px, y) : edge.lineTo(px, y);
    }
    canvas.drawPath(
        edge,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 11
          ..color = ice
              ? Colors.white
              : mud ? const Color(0xff7c8f3a) : const Color(0xff55b047));

    // Draw only the items around the screen.
    final left = w.x - size.width * 0.35 / k - 1;
    final right = left + size.width / k + 2;
    for (var i = max(0, ((left - World.coinStart) / World.coinGap).ceil());
        w.coinAt(i).$1 <= right;
        i++) {
      if (w.picked.contains(i)) continue;
      final (x, y) = w.coinAt(i);
      final at = screen(x, y);
      canvas.drawCircle(at, 9, fill(const Color(0xffb8860b)));
      canvas.drawCircle(at, 6, fill(const Color(0xffffd54f)));
    }
    for (var i = max(0, ((left - World.canStart) / World.canGap).ceil());
        w.canAt(i).$1 <= right;
        i++) {
      if (w.usedCans.contains(i)) continue;
      final (x, y) = w.canAt(i);
      final at = screen(x, y);
      canvas.drawRect(Rect.fromCenter(center: at, width: 22, height: 28),
          fill(Colors.red.shade700));
      canvas.drawRect(
          Rect.fromLTWH(at.dx - 2, at.dy - 20, 11, 6), fill(Colors.black87));
      canvas.drawCircle(at, 5, fill(Colors.white));
    }

    if (!w.endless) {
      canvas.drawRect(
          Rect.fromLTWH(screen(World.finishX, 0).dx, 0, 6, size.height),
          fill(Colors.amber));
    }

  }

  @override
  bool shouldRepaint(GamePainter old) => true;
}
