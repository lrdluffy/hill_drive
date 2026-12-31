// Race relay server. Run: dart run server/relay.dart   (port from PORT, default 8080)
import 'dart:convert';
import 'dart:io';

class Player {
  Player(this.socket, this.name);
  final WebSocket socket;
  final String name;
  double x = 0, time = 0;
  String status = 'waiting';
  Map<String, dynamic> get json => {
    'name': name,
    'x': x,
    'time': time,
    'status': status,
  };
}

class Room {
  final players = <Player>[];
  bool started = false;

  void send(Map<String, dynamic> message) {
    for (final p in players) {
      if (p.status != 'left') p.socket.add(jsonEncode(message));
    }
  }

  void update() {
    final present = players.where((p) => p.status != 'left');
    final over = started && present.every((p) => p.status != 'waiting');
    final list = [...players];
    int rank(Player p) => p.status == 'finished' ? 0 : 1;
    if (over)
      list.sort(
        (a, b) => rank(a) != rank(b)
            ? rank(a) - rank(b)
            : rank(a) == 0
            ? a.time.compareTo(b.time)
            : b.x.compareTo(a.x),
      );
    for (final p in present) {
      p.socket.add(
        jsonEncode({
          'type': 'room',
          'players': [for (final q in list) q.json],
          'host': p == present.first,
          'over': over,
        }),
      );
    }
  }
}

final rooms = <String, Room>{};

void handle(WebSocket socket) {
  Room? room;
  Player? me;
  String? code;
  socket.listen(
    (data) {
      try {
        final m = jsonDecode(data as String) as Map<String, dynamic>;
        if (m['type'] == 'join' && me == null) {
          final wanted = m['room'] as String, create = m['create'] as bool;
          final found = rooms[wanted];
          final error = create
              ? (found != null ? 'exists' : null)
              : found == null
              ? 'missing'
              : found.started
              ? 'started'
              : found.players.length >= 4
              ? 'full'
              : null;
          if (error != null) {
            socket.add(jsonEncode({'type': 'error', 'code': error}));
            return;
          }
          code = wanted;
          room = rooms.putIfAbsent(wanted, Room.new);
          me = Player(socket, m['name'] as String);
          room!.players.add(me!);
        } else if (m['type'] == 'start' &&
            room != null &&
            !room!.started &&
            room!.players.length >= 2 &&
            room!.players.first == me) {
          room!.started = true;
          room!.send({'type': 'start', 'land': m['land']});
        } else if (m['type'] == 'pos' && me != null) {
          me!.x = (m['x'] as num).toDouble();
          if (me!.status == 'waiting') {
            me!.time = (m['time'] as num).toDouble();
            me!.status = m['status'] as String;
          }
        }
        room?.update();
      } catch (e) {
        stderr.writeln('bad message: $e');
      }
    },
    onDone: () {
      final r = room, p = me;
      if (r == null || p == null) return;
      if (r.started) {
        if (p.status == 'waiting') p.status = 'left';
      } else {
        r.players.remove(p);
      }
      if (r.players.every((q) => q.socket.readyState != WebSocket.open)) {
        rooms.remove(code);
      } else {
        r.update();
      }
    },
  );
}

Future<void> main() async {
  final port = int.parse(Platform.environment['PORT'] ?? '8080');
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  stdout.writeln('Relay listening on $port');
  await for (final request in server) {
    if (WebSocketTransformer.isUpgradeRequest(request)) {
      final socket = await WebSocketTransformer.upgrade(request);
      socket.pingInterval = const Duration(seconds: 5);
      handle(socket);
    } else {
      request.response.statusCode = HttpStatus.badRequest;
      await request.response.close();
    }
  }
}
