import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:share_plus/share_plus.dart';
import 'audio.dart';
import 'painter.dart';
import 'physics.dart';
import 'profile.dart';
import 'race.dart';
import 'strings.dart';
import 'style.dart';

class GamePage extends StatefulWidget {
  final int car, terrain;
  final Profile profile;
  final Future<void> Function() save;
  final Race? race; // set in an online race
  const GamePage(this.profile, this.car, this.terrain, this.save, {super.key, this.race});
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> with SingleTickerProviderStateMixin {
  late World world = newWorld();
  bool recorded = false;

  late List<List<double>> ghost;

  World newWorld() {
    ghost = widget.race == null
        ? widget.profile.ghosts['${widget.car}-${widget.terrain}'] ?? const []
        : const [];
    final l = widget.profile.levels[widget.car];
    return World(cars[widget.car], terrains[widget.terrain],
        engine: l[0], tires: l[1], suspension: l[2], nitro: widget.profile.nitro, endless: widget.race == null && widget.profile.endless);
  }

  double waited = 0, sinceReport = 0;

  void report() => widget.race?.report(
      world.x,
      world.time,
      world.state == RunState.finished
          ? 'finished'
          : world.state == RunState.running && !recorded ? 'waiting' : 'out');

  /// Adds the run's coins exactly once.
  void record() {
    if (recorded) return;
    recorded = true;
    widget.profile.record(widget.terrain, world.x.toInt(), world.coins);
    widget.profile.saveGhost(widget.car, widget.terrain, world.track);
    widget.save();
    report();
  }

  void useNitro() {
    if (paused || !world.useNitro()) return;
    Sound.effect('nitro');
    widget.profile.nitro = world.nitro;
    widget.save();
  }
  late final Ticker ticker;
  Duration last = Duration.zero;
  bool gas = false, brake = false, paused = false;

  late final AppLifecycleListener lifecycle;

  /// The run waits for the player after the app was in the background.
  void onHidden() {
    if (world.state != RunState.running) return;
    if (widget.race != null) {
      leave(); // a race cannot wait for one player
    } else {
      setState(() {
        paused = true;
        gas = brake = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(onHide: onHidden);
    ticker = createTicker((now) {
      final dt = (now - last).inMicroseconds / 1e6;
      last = now;
      if (widget.race != null) {
        sinceReport += dt;
        if (sinceReport > 0.2) {
          sinceReport = 0;
          report();
          setState(() {});
        }
        // Everybody starts after the same three second countdown.
        if (waited < 3) {
          setState(() => waited += dt);
          return;
        }
      }
      if (paused || world.state != RunState.running) return;
      setState(() => world.advance(dt, gas: gas, brake: brake));
      if (world.state != RunState.running) {
        record();
        Sound.effect('end');
      }
    })..start();
  }

  @override
  void dispose() {
    lifecycle.dispose();
    ticker.dispose();
    super.dispose();
  }

  Future<void> share() async {
    try {
      await Share.share('${tr('تپه‌نورد')}: ${tr('با خودروی')} ${tr(world.car.name)} ${tr('در')} ${tr(world.terrain.name)} '
          '${world.x.toInt()} ${tr('متر')} ${tr('رفتم و')} ${world.coins} ${tr('سکه گرفتم.')}');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(tr('پنجرهٔ اشتراک‌گذاری باز نشد. دوباره تلاش کنید.'))));
      }
    }
  }

  /// Places the car picture so that its bottom follows the two wheels.
  Widget carSprite(BuildContext context, BoxConstraints box) {
    const k = GamePainter.k;
    Offset screen((double, double) p) => Offset(
        box.maxWidth * 0.35 + (p.$1 - world.x) * k,
        box.maxHeight * 0.6 - (p.$2 - world.y) * k);
    final rear = screen(world.wheelAt(-1)), front = screen(world.wheelAt(1));
    final axle = front - rear, middle = (front + rear) / 2;
    final car = world.car, r = car.radius * k;
    final width = 2 * (car.halfBase + car.radius + 0.25) * k;
    const height = 2 * k, below = 0.35 * k; // picture space under the axle
    return Stack(children: [
      Positioned(
        left: middle.dx - width / 2,
        top: middle.dy + below - height,
        width: width,
        height: height,
        child: Transform.rotate(
          angle: axle.direction,
          origin: const Offset(0, height / 2 - below),
          child: Image.asset(
              carAsset(widget.car, widget.profile.paint[widget.car]),
              fit: BoxFit.fill),
        ),
      ),
      for (final wheel in [rear, front])
        Positioned(
          left: wheel.dx - r,
          top: wheel.dy - r,
          width: 2 * r,
          height: 2 * r,
          child: Transform.rotate(
              angle: world.x / car.radius,
              child: Image.asset('assets/wheel.png')),
        ),
    ]);
  }

  /// The best earlier run, drawn see-through at the same point in time.
  Widget ghostSprite(BuildContext context, BoxConstraints box) {
    final frame = world.track.length - 1;
    if (frame < 0 || frame >= ghost.length) return const SizedBox();
    const k = GamePainter.k;
    final [x, y, angle] = ghost[frame];
    final c = world.car;
    final width = 2 * (c.halfBase + c.radius + 0.25) * k;
    final axleX = x + World.wheelDrop * sin(angle);
    final axleY = y - World.wheelDrop * cos(angle);
    return Stack(children: [
      Positioned(
        left: box.maxWidth * 0.35 + (axleX - world.x) * k - width / 2,
        top: box.maxHeight * 0.6 - (axleY - world.y) * k - 1.65 * k,
        child: Transform.rotate(
          angle: -angle,
          origin: const Offset(0, 0.65 * k),
          child: Opacity(
              opacity: 0.35,
              child: CarImage(widget.car, widget.profile.paint[widget.car], width)),
        ),
      ),
    ]);
  }

  Widget pedal(String image, String label, bool active, double height,
          void Function(bool) set) =>
      Listener(
        onPointerDown: (_) => set(true),
        onPointerUp: (_) => set(false),
        onPointerCancel: (_) => set(false),
        child: AnimatedScale(
          scale: active ? 0.9 : 1,
          duration: const Duration(milliseconds: 80),
          child: Image.asset('assets/$image.png',
              height: height, semanticLabel: label),
        ),
      );

  Widget pill(IconData icon, Color color, String text) => Container(
        margin: const EdgeInsetsDirectional.only(end: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
            color: const Color(0xdd14285a), borderRadius: BorderRadius.circular(20)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(color: Colors.white)),
        ]),
      );

  void restart() => setState(() {
        record();
        world = newWorld();
        recorded = false;
        paused = gas = brake = false;
      });

  void leave() {
    record();
    setState(() => paused = true);
    Navigator.of(context).pop();
  }

  Widget round(IconData icon, String label, Color color, VoidCallback onTap) =>
      Column(mainAxisSize: MainAxisSize.min, children: [
        IconButton.filled(
            tooltip: label,
            iconSize: 34,
            style: IconButton.styleFrom(
                backgroundColor: color, foregroundColor: Colors.white),
            onPressed: onTap,
            icon: Icon(icon)),
        Text(label, style: const TextStyle(color: navy)),
      ]);

  List<Widget> raceResults() {
    final race = widget.race!;
    if (race.error != null) return [Text(tr('ارتباط قطع شد'))];
    if (!race.over) return [Text(tr('در انتظار نتیجه‌ی دیگران'))];
    return [
      for (final (i, p) in race.players.indexed)
        Text('${i + 1}. ${p['name']}: ${(p['x'] as num).floor()} ${tr('متر')}'),
    ];
  }

  Widget menu(String title, bool done) => Container(
        width: 340,
        clipBehavior: Clip.antiAlias,
        decoration: card(),
        child: Material(
          type: MaterialType.transparency,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [sky, navy])),
              child: Column(children: [
                Icon(done ? Icons.emoji_events : Icons.pause_circle,
                    size: 48, color: gold),
                Text(title,
                    style: const TextStyle(
                        fontSize: 22,
                        color: Colors.white,
                        fontWeight: FontWeight.bold)),
                Text('${tr(world.car.name)} ${tr('در')} ${tr(world.terrain.name)}',
                    style: const TextStyle(color: Colors.white70)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(children: [
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  pill(Icons.route, Colors.lightBlueAccent, '${world.x.toInt()} ${tr('متر')}'),
                  pill(Icons.monetization_on, gold, '${world.coins} ${tr('سکه')}'),
                ]),
                const SizedBox(height: 14),
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  if (!done && widget.race == null)
                    round(Icons.play_arrow, tr('ادامه'), Colors.green,
                        () => setState(() => paused = false)),
                  if (done) round(Icons.share, tr('اشتراک‌گذاری'), Colors.green, share),
                  if (widget.race == null) round(Icons.replay, tr('دوباره'), orange, restart),
                  round(Icons.home, tr('خروج'), navy, leave),
                ]),
                if (widget.race != null && done) ...raceResults(),
                const Divider(),
                SoundSettings(widget.profile, widget.save),
              ]),
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final done = world.state != RunState.running;
    final title = switch (world.state) {
      RunState.finished => tr('به خط پایان رسیدی'),
      RunState.flipped => tr('خودرو واژگون شد'),
      RunState.outOfFuel => tr('سوخت تمام شد'),
      RunState.running => tr('بازی متوقف است'),
    };
    return PopScope(
      canPop: done || widget.race != null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          record();
        } else {
          setState(() => paused = true);
        }
      },
      child: Scaffold(
        body: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: GamePainter(world))),
          Positioned.fill(child: LayoutBuilder(builder: ghostSprite)),
          Positioned.fill(child: LayoutBuilder(builder: carSprite)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Row(children: [
                  pill(Icons.route, Colors.lightBlueAccent, '${world.x.toInt()} ${tr('متر')}'),
                  pill(Icons.monetization_on, Colors.amber, '${world.coins}'),
                  const Spacer(),
                  if (widget.race != null)
                    IconButton.filled(
                        tooltip: tr('خروج'),
                        onPressed: leave,
                        icon: const Icon(Icons.close))
                  else
                  IconButton.filled(
                      tooltip: tr('توقف'),
                      onPressed: () => setState(() => paused = true),
                      icon: const Icon(Icons.pause)),
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.local_gas_station),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: world.fuel / 100,
                        minHeight: 14,
                        backgroundColor: Colors.white70,
                        color: world.fuel < 25 ? Colors.red : Colors.green,
                        semanticsLabel: tr('سوخت'),
                      ),
                    ),
                  ),
                ]),
                for (final p in widget.race?.players ?? const <Map<String, dynamic>>[])
                  Text('${p['name']}: ${(p['x'] as num).floor()} ${tr('متر')}'),
                if (widget.race != null && waited < 3)
                  Text('${(3 - waited).ceil()}', style: const TextStyle(fontSize: 72)),
                const Spacer(),
                FilledButton.icon(
                    onPressed: world.nitro > 0 && world.nitroTime == 0 ? useNitro : null,
                    icon: const Icon(Icons.bolt),
                    label: Text(world.nitroTime > 0
                        ? '${tr('نیترو')} ${world.nitroTime.ceil()} ${tr('ثانیه')}'
                        : '${tr('نیترو')} (${world.nitro})')),
                const SizedBox(height: 12),
                Row(
                  textDirection: TextDirection.ltr,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    pedal('brake', tr('ترمز'), brake, 130,
                        (v) => brake = v),
                    pedal('gas', tr('گاز'), gas, 150,
                        (v) => gas = v),
                  ],
                ),
              ]),
            ),
          ),
          if (paused || done)
            Positioned.fill(
              child: ColoredBox(
                color: const Color(0xaa0a1430),
                child: SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: menu(title, done),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}
