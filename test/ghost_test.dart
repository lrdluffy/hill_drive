import 'package:flutter_test/flutter_test.dart';
import 'package:hill_drive/profile.dart';

void main() {
  test('only a longer run replaces the ghost, and it is saved', () {
    final p = Profile()
      ..saveGhost(0, 0, [[10, 1, 0]])
      ..saveGhost(0, 0, [[5, 1, 0]]);
    expect(Profile.decode(p.encode()).ghosts['0-0']!.last[0], 10);
  });
}
