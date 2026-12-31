import 'package:flutter/material.dart';

import 'physics.dart';
import 'race.dart';
import 'strings.dart';
import 'style.dart';

class LobbyPage extends StatefulWidget {
  const LobbyPage({super.key, required this.terrain, required this.onStart});
  final int terrain;
  final Future<void> Function(Race race, int terrain) onStart;
  @override
  State<LobbyPage> createState() => _LobbyPageState();
}

class _LobbyPageState extends State<LobbyPage> {
  final server = TextEditingController(text: 'ws://192.168.1.10:8080'),
      room = TextEditingController(),
      name = TextEditingController();
  Race? race;
  bool busy = false, racing = false;

  Future<void> _join(bool create) async {
    if (room.text.trim().isEmpty || name.text.trim().isEmpty) return;
    race?.close();
    final r = Race()..addListener(_changed);
    setState(() {
      race = r;
      busy = true;
    });
    await r.join(
      server.text.trim(),
      room.text.trim(),
      name.text.trim(),
      create: create,
    );
    if (mounted) setState(() => busy = false);
  }

  Future<void> _changed() async {
    final r = race!;
    if (!mounted) return;
    setState(() {});
    if (r.land != null && !racing) {
      racing = true;
      await widget.onStart(r, r.land!);
      r.close();
      if (mounted)
        setState(() {
          race = null;
          racing = false;
        });
    }
  }

  @override
  void dispose() {
    race?.close();
    server.dispose();
    room.dispose();
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = race;
    final joined = r != null && r.error == null && r.players.isNotEmpty;
    const errors = {
      'connect': 'اتصال به سرور ممکن نشد',
      'lost': 'ارتباط قطع شد',
      'missing': 'اتاق پیدا نشد',
      'exists': 'این اتاق وجود دارد',
      'full': 'اتاق پر است',
      'started': 'مسابقه شروع شده است',
    };
    return Scaffold(
      appBar: AppBar(
        backgroundColor: sky,
        foregroundColor: Colors.white,
        title: Text(tr('مسابقه آنلاین')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!joined) ...[
            TextField(
              controller: server,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(labelText: tr('آدرس سرور')),
            ),
            TextField(
              controller: name,
              decoration: InputDecoration(labelText: tr('نام شما')),
            ),
            TextField(
              controller: room,
              decoration: InputDecoration(labelText: tr('کد اتاق')),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: busy ? null : () => _join(true),
              child: Text(tr('ساخت اتاق')),
            ),
            TextButton(
              onPressed: busy ? null : () => _join(false),
              child: Text(tr('پیوستن')),
            ),
            if (busy) const Center(child: CircularProgressIndicator()),
            if (r?.error != null)
              Text(
                tr(errors[r!.error] ?? 'ارتباط قطع شد'),
                style: const TextStyle(color: Colors.redAccent),
              ),
          ] else ...[
            for (final p in r.players)
              ListTile(
                leading: const Icon(Icons.person),
                title: Text(p['name'] as String),
              ),
            if (r.host)
              FilledButton(
                onPressed: r.players.length >= 2
                    ? () => r.start(widget.terrain)
                    : null,
                child: Text(
                  '${tr('شروع مسابقه')} — ${tr(terrains[widget.terrain].name)}',
                ),
              )
            else
              Text(tr('منتظر شروع میزبان')),
          ],
        ],
      ),
    );
  }
}
