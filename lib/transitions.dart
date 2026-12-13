import 'package:flutter/material.dart';

/// The page animations used by the Figma prototype.
enum Motion {
  /// Slides in from the right, and back out to the right.
  slide(Duration(milliseconds: 300), Curves.easeOut),

  /// Stands in for Figma's "smart animate" on the page 2 flows.
  fade(Duration(milliseconds: 250), Curves.easeOut),

  /// Sign in: a slow slide with a small overshoot.
  signIn(Duration(milliseconds: 700), Curves.easeInOutBack),

  /// Sign out: a quick slide with a small overshoot.
  signOut(Duration(milliseconds: 300), Curves.easeInOutBack);

  const Motion(this.duration, this.curve);
  final Duration duration;
  final Curve curve;
}

Route<T> motionRoute<T>({required WidgetBuilder builder, Motion motion = Motion.slide}) {
  return PageRouteBuilder<T>(
    transitionDuration: motion.duration,
    reverseTransitionDuration: motion.duration,
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: motion.curve,
        reverseCurve: motion.curve.flipped,
      );
      if (motion == Motion.fade) return FadeTransition(opacity: curved, child: child);
      return SlideTransition(
        position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(curved),
        child: child,
      );
    },
  );
}

/// Keeps every tab alive and slides between them in the direction of travel.
class SlidingTabs extends StatefulWidget {
  const SlidingTabs({super.key, required this.index, required this.children});
  final int index;
  final List<Widget> children;

  @override
  State<SlidingTabs> createState() => _SlidingTabsState();
}

class _SlidingTabsState extends State<SlidingTabs> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Motion.slide.duration,
    value: 1,
  );
  late int _previous = widget.index;

  @override
  void didUpdateWidget(SlidingTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _previous = oldWidget.index;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final current = widget.index;
        final moving = _controller.isAnimating;
        final forward = current > _previous;
        final t = Motion.slide.curve.transform(_controller.value);
        // Going right, the new tab slides in on top. Going left, the old one slides away.
        final above = !moving ? current : (forward ? current : _previous);
        final order = [
          for (var i = 0; i < widget.children.length; i++)
            if (i != above) i,
          above,
        ];
        return ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: [
              for (final i in order)
                Offstage(
                  key: ValueKey(i),
                  offstage: i != current && !(moving && i == _previous),
                  child: IgnorePointer(
                    ignoring: i != current,
                    child: FractionalTranslation(
                      translation: Offset(moving && i == above ? (forward ? 1 - t : t) : 0, 0),
                      child: widget.children[i],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
