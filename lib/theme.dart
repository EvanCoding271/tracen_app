import 'package:flutter/material.dart';

/// Colours taken from the dark and light screens in the Figma file.
class Palette {
  const Palette({
    required this.background,
    required this.surface,
    required this.nav,
    required this.border,
    required this.text,
    required this.muted,
    required this.faint,
  });

  final Color background, surface, nav, border, text, muted, faint;

  static const pink = Color(0xFFFF4FA3);
  static const cyan = Color(0xFF35D6E8);
  static const violet = Color(0xFF8B5CFF);
  static const green = Color(0xFF35E0A1);
  static const orange = Color(0xFFFF8D28);

  static const dark = Palette(
    background: Color(0xFF080A12),
    surface: Color(0xFF171C2B),
    nav: Color(0xFF111522),
    border: Color(0xFF2B3247),
    text: Color(0xFFF7F8FF),
    muted: Color(0xFF9AA3BA),
    faint: Color(0xFF667089),
  );

  static const light = Palette(
    background: Color(0xFFFCFCFC),
    surface: Color(0xFFFFFFFF),
    nav: Color(0xFFFCFDFF),
    border: Color(0xFFE3E5ED),
    text: Color(0xFF00020B),
    muted: Color(0xFF5B637A),
    faint: Color(0xFF667089),
  );

  static Palette of(BuildContext context) => Theme.of(context).brightness == Brightness.dark ? dark : light;
}

/// Inter text style. [weight] is 400 to 800.
TextStyle inter(double size, {int weight = 400, Color? color, double? height}) {
  return TextStyle(
    fontFamily: 'Inter',
    fontSize: size,
    fontWeight: FontWeight.values[weight ~/ 100 - 1],
    fontVariations: [FontVariation('wght', weight.toDouble())],
    color: color,
    height: height,
  );
}

ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? Palette.dark : Palette.light;
  final scheme = ColorScheme.fromSeed(
    seedColor: Palette.pink,
    brightness: brightness,
  ).copyWith(primary: Palette.pink, onPrimary: Colors.black, surface: p.background, onSurface: p.text);
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.background,
    fontFamily: 'Inter',
  );
}
