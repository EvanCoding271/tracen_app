import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tracen_restaurant/main.dart';
import 'package:tracen_restaurant/models.dart';
import 'package:tracen_restaurant/state.dart';

void main() {
  test('order total includes upgrades and quantity', () {
    expect(OrderLine(neko, [neko.upgrades.first], 2).total, 308);
    expect(neko.priceWithUpgrades([neko.upgrades.first]), 154);
  });

  test('cannot pick a taken seat or more seats than guests', () {
    final state = AppState();
    expect(state.toggleSeat('A1'), isFalse);
    expect(state.toggleSeat('A3'), isFalse);
    state.setGuests(6);
    expect(state.toggleSeat('A3'), isTrue);
    expect(state.canBook, isTrue);
  });

  test('pickup order, unavailable time and cancelling', () {
    final state = AppState()..addToOrder(OrderLine(dreamCone, [], 1));
    state.placeOrder();
    expect(state.order, isEmpty);
    expect(state.pickupOrderedAt, isNotNull);

    state.setTime(AppState.unavailableTime);
    state.book();
    expect(state.booking, isNull);

    state.setTime(const TimeOfDay(hour: 12, minute: 0));
    state.book();
    expect(state.cancelBooking(), isNotNull);
    expect(state.booking, isNull);
  });

  testWidgets('sign in opens Home and every tab opens', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const TracenApp());
    await tester.enterText(find.byType(TextFormField).first, 'guest@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'password');
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    // The short simulated sign-in request.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Featured game menus'), findsOneWidget);

    for (final (tab, text) in [
      ('Menu', 'Featured Items'),
      ('Booking', 'Your Booking'),
      ('Profile', 'Evan Prodigo'),
    ]) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
