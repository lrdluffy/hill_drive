import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hill_drive/main.dart';
import 'package:hill_drive/profile.dart';
import 'package:hill_drive/shop_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('home loads with locked cars', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const HillApp());
    await tester.pumpAndSettle();
    expect(find.text('قفل، 100 سکه'), findsOneWidget);
  });

  testWidgets('double tap buys one nitro', (tester) async {
    final p = Profile()..coins = 100;
    await tester.pumpWidget(MaterialApp(home: ShopPage(p, 0, () async {})));
    await tester.tap(find.text('15 سکه'));
    await tester.tap(find.text('15 سکه'));
    expect([p.nitro, p.coins], [1, 85]);
  });

  test('car unlock is paid once and persisted', () {
    final p = Profile();
    expect(p.unlock(1), isFalse);
    p.coins = 150;
    expect(p.unlock(1), isTrue);
    expect(p.unlock(1), isTrue);
    final q = Profile.decode(p.encode());
    expect([q.coins, q.unlocked.contains(1)], [50, true]);
  });
}
