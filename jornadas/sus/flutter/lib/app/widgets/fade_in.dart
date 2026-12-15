import 'package:flutter/widgets.dart';
import 'package:palm_treeal_sdk/app/widgets/delayed_curve.dart';

class FadeIn extends StatelessWidget {
  const new({
    required this.child,
    this.opacity = 1,
    this.duration = const Duration(milliseconds: 400),
    this.delay = Duration.zero,
    this.curve = Curves.easeOut,
    super.key,
  });

  final double opacity;
  final Duration duration;
  final Duration delay;
  final Curve curve;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: opacity),
    duration: delay + duration,
    curve: delayedCurve(delay: delay, duration: duration, curve: curve),
    builder: (_, value, child) => Opacity(opacity: value, child: child),
    child: child,
  );
}
