import 'dart:ui';

import 'package:flutter/material.dart';

import 'screens/login.dart';
import 'state.dart';
import 'theme.dart';

void main() => runApp(const TracenApp());

class TracenApp extends StatefulWidget {
  const TracenApp({super.key});

  @override
  State<TracenApp> createState() => _TracenAppState();
}

class _TracenAppState extends State<TracenApp> {
  final _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: Builder(
        builder: (context) => MaterialApp(
          title: 'Tracen Restaurant',
          debugShowCheckedModeBanner: false,
          themeAnimationDuration: Duration.zero,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: AppScope.of(context).themeMode,
          // Lets a mouse drag lists and swipe tabs in the web version.
          scrollBehavior: const MaterialScrollBehavior().copyWith(
            dragDevices: PointerDeviceKind.values.toSet(),
          ),
          builder: (context, child) => _PhoneWidth(child: child!),
          home: const LoginScreen(),
        ),
      ),
    );
  }
}

/// Keeps a phone-shaped column when the app runs in a wide browser window.
class _PhoneWidth extends StatelessWidget {
  const _PhoneWidth({required this.child});
  final Widget child;

  static const _width = 430.0;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width <= 600) return child;
    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: SizedBox(
          width: _width,
          child: MediaQuery(
            data: media.copyWith(size: Size(_width, media.size.height)),
            child: ClipRect(child: child),
          ),
        ),
      ),
    );
  }
}
