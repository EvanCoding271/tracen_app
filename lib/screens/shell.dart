import 'package:flutter/material.dart';

import '../transitions.dart';
import '../state.dart';
import '../theme.dart';
import 'booking.dart';
import 'home.dart';
import 'menu.dart';
import 'profile.dart';

/// The four bottom tabs. Each tab keeps its own page history.
class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  static const _roots = [HomeScreen(), MenuScreen(), BookingScreen(), ProfileScreen()];

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final keys = state.tabKeys;
    final p = Palette.of(context);
    const items = [
      (Icons.home_outlined, 'Home'),
      (Icons.auto_awesome_outlined, 'Menu'),
      (Icons.confirmation_number_outlined, 'Booking'),
      (Icons.person_outline, 'Profile'),
    ];
    return NavigatorPopHandler(
      onPopWithResult: (_) => keys[state.tab].currentState?.maybePop(),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          // Swiping left or right moves between tabs, like the prototype.
          child: GestureDetector(
            onHorizontalDragEnd: (details) {
              final speed = details.primaryVelocity ?? 0;
              if (speed.abs() < 300) return;
              state.selectTab(state.tab + (speed < 0 ? 1 : -1));
            },
            child: SlidingTabs(
              index: state.tab,
              children: [
                for (var i = 0; i < _roots.length; i++)
                  Navigator(
                    key: keys[i],
                    onGenerateRoute: (_) => motionRoute<void>(builder: (_) => _roots[i]),
                  ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: p.nav,
            border: Border(top: BorderSide(color: p.border)),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var i = 0; i < items.length; i++)
                  InkWell(
                    onTap: () {
                      // Tapping the current tab goes back to its first page.
                      if (state.tab == i) keys[i].currentState?.popUntil((r) => r.isFirst);
                      state.selectTab(i);
                    },
                    child: SizedBox(
                      width: 72,
                      height: 64,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 34,
                            height: 26,
                            decoration: BoxDecoration(
                              color: state.tab == i ? Palette.pink.withValues(alpha: 0.15) : null,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Icon(
                              items[i].$1,
                              size: 19,
                              color: state.tab == i ? Palette.pink : p.faint,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            items[i].$2,
                            style: inter(10, weight: 500, color: state.tab == i ? Palette.pink : p.faint),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
