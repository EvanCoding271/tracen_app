import 'package:flutter/material.dart';

import '../transitions.dart';
import '../models.dart';
import '../state.dart';
import 'dish.dart';
import 'reservation.dart';
import 'themed_menu.dart';
import 'umamusume.dart';

/// Closes full-screen pages and shows the first page of a bottom tab.
void goToTab(BuildContext context, int tab) {
  final state = AppScope.of(context);
  Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
  state.tabKeys[tab].currentState?.popUntil((route) => route.isFirst);
  state.selectTab(tab);
}

/// Opens a page inside a tab, so the bottom bar stays visible.
/// [fresh] drops the pages already open in that tab first.
void openInTab(BuildContext context, int tab, Widget page, {bool fresh = false}) {
  final state = AppScope.of(context);
  Navigator.of(context, rootNavigator: true).popUntil((route) => route.isFirst);
  state.selectTab(tab);
  if (fresh) state.tabKeys[tab].currentState?.popUntil((route) => route.isFirst);
  state.tabKeys[tab].currentState?.push(motionRoute<void>(motion: Motion.fade, builder: (_) => page));
}

/// Themed menu keeps the bottom bar, so it opens inside the current tab.
/// Umamusume has its own page in the design.
void openThemedMenu(BuildContext context, World? world) => Navigator.of(context).push(
  motionRoute<void>(
    motion: Motion.fade,
    builder: (_) =>
        world == World.umamusume ? const UmamusumeScreen() : ThemedMenuScreen(initialWorld: world),
  ),
);

/// Dish and reservation pages are full screen.
void openFullScreen(BuildContext context, Widget page, {Motion motion = Motion.slide}) =>
    Navigator.of(context, rootNavigator: true).push(motionRoute<void>(motion: motion, builder: (_) => page));

void openDish(BuildContext context, Dish dish) => openFullScreen(context, DishScreen(dish: dish));

void openReservation(BuildContext context, World world) =>
    openFullScreen(context, ReservationScreen(world: world));
