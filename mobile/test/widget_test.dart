import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:sneaks/main.dart';

void main() {
  test('Air Max favourite promotes both Zoom shoes in the displayed order', () {
    addTearDown(likes.clear);
    likes.add(0);
    expect(rank().take(2), orderedEquals([1, 3]));
  });
  test('Similar models and exclusions', () {
    likes.add(4);
    expect(rank().first, anyOf(5, 6));
    bag['5:40'] = 2;
    expect(rank(6), isNot(contains(anyOf(4, 5, 6))));
    expect(total(bag), 300);
    bag.clear();
    likes.clear();
  });
  testWidgets('Checkout', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const Shop());
    Future<void> hit(String label) async {
      final f = find.text(label).last;
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    await hit('Nike Air Max');
    await hit('40');
    await hit('Ajouter au panier');
    expect(total(bag), 130);
    await hit('Panier');
    await hit('Simuler la commande');
    await hit('Confirmer');
    expect(orders.length, 1);
    expect(bag, isEmpty);
  });
}
