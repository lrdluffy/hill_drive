import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

class Race extends ChangeNotifier {
  WebSocket? _socket;
  List<Map<String, dynamic>> players = [];
  bool host = false, over = false, closed = false;
  int? land;
  String? error;

  Future<void> join(
    String url,
    String room,
    String name, {
    required bool create,
  }) async {
    try {
      final socket = await WebSocket.connect(url)
          .timeout(const Duration(seconds: 6));
      socket.pingInterval = const Duration(seconds: 5);
      _socket = socket;
      socket.listen(_receive, onDone: _lost, onError: (_) => _lost());
      _send({'type': 'join', 'room': room, 'name': name, 'create': create});
    } catch (_) {
      error = 'connect';
      notifyListeners();
    }
  }

  void _receive(dynamic data) {
    final m = jsonDecode(data as String) as Map<String, dynamic>;
    if (m['type'] == 'error') error = m['code'] as String;
    if (m['type'] == 'start') land = m['land'] as int;
    if (m['type'] == 'room') {
      players = List<Map<String, dynamic>>.from(m['players'] as List);
      host = m['host'] as bool;
      over = m['over'] as bool;
    }
    if (!closed) notifyListeners();
  }

  void _lost() {
    if (closed || over) return;
    error = 'lost';
    notifyListeners();
  }

  void _send(Map<String, dynamic> m) {
    if (_socket?.readyState == WebSocket.open) _socket!.add(jsonEncode(m));
  }

  void start(int land) => _send({'type': 'start', 'land': land});
  void report(double x, double time, String status) =>
      _send({'type': 'pos', 'x': x, 'time': time, 'status': status});

  void close() {
    if (closed) return;
    closed = true;
    _socket?.close();
  }
}
