import 'package:flutter/material.dart';

import 'theme.dart';

/// A picture from assets/images, with a plain placeholder if it is missing.
class Art extends StatelessWidget {
  const Art(this.name, {super.key, this.width, this.height, this.fit = BoxFit.cover});
  final String name;
  final double? width, height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/$name.png',
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stack) => Container(
        width: width,
        height: height,
        color: Palette.violet.withValues(alpha: 0.25),
        alignment: Alignment.center,
        child: const Icon(Icons.image_outlined, color: Palette.violet),
      ),
    );
  }
}

class PinkButton extends StatelessWidget {
  const PinkButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.height = 44,
    this.filled = true,
    this.iconAfter = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final double height;

  /// False gives the outlined secondary button.
  final bool filled, iconAfter;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final foreground = filled ? Colors.black : p.text;
    final glyph = icon == null ? null : Icon(icon, size: 18, color: foreground);
    return Opacity(
      opacity: onTap == null ? 0.45 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: filled
              ? const [BoxShadow(color: Color(0x54FF4FA3), blurRadius: 18, offset: Offset(0, 4))]
              : null,
        ),
        child: Material(
          color: filled ? Palette.pink : p.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: filled ? Palette.pink : p.border),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: SizedBox(
              height: height,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (glyph != null && !iconAfter) ...[glyph, const SizedBox(width: 8)],
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: inter(14, weight: 600, color: foreground),
                      ),
                    ),
                    if (glyph != null && iconAfter) ...[const SizedBox(width: 8), glyph],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RoundButton extends StatelessWidget {
  const RoundButton({super.key, required this.icon, required this.onTap, required this.label, this.color});
  final IconData icon;
  final VoidCallback onTap;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return IconButton(
      tooltip: label,
      onPressed: onTap,
      icon: Icon(icon, size: 20, color: color ?? p.text),
      style: IconButton.styleFrom(
        backgroundColor: p.surface,
        fixedSize: const Size(40, 40),
        side: BorderSide(color: p.border),
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
    this.radius = 18,
  });
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Material(
      color: p.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: p.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, this.accent = false});
  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: accent ? Palette.pink.withValues(alpha: 0.08) : p.surface,
        border: Border.all(color: accent ? Palette.pink : p.border),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: inter(10, weight: 700, color: accent ? Palette.pink : p.muted)),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(title, style: inter(17, color: p.text)),
        ),
        if (action != null)
          onAction == null
              ? Text(action!, style: inter(11, color: p.muted))
              : TextButton(
                  onPressed: onAction,
                  child: Text(action!, style: inter(12, weight: 700, color: Palette.pink)),
                ),
      ],
    );
  }
}

/// Minus / number / plus.
class Stepper2 extends StatelessWidget {
  const Stepper2({super.key, required this.value, required this.onChanged, this.min = 1, this.max = 12});
  final int value, min, max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Decrease',
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove, size: 18),
          color: p.text,
        ),
        SizedBox(
          width: 24,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: inter(16, color: p.text),
          ),
        ),
        IconButton(
          tooltip: 'Increase',
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add, size: 18),
          color: Palette.pink,
        ),
      ],
    );
  }
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
