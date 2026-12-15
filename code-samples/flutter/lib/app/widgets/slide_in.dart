import 'package:flutter/widgets.dart';
import 'package:palm_treeal_sdk/app/widgets/delayed_curve.dart';

class SlideIn extends StatelessWidget {
  const new({
    required this.fromY,
    required this.child,
    this.delay = Duration.zero,
    this.curve = Curves.easeOut,
    super.key,
  });

  static const _duration = Duration(milliseconds: 400);

  final double fromY;
  final Duration delay;
  final Curve curve;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: fromY, end: 0),
    duration: delay + _duration,
    curve: delayedCurve(delay: delay, duration: _duration, curve: curve),
    builder: (_, dy, child) =>
        Transform.translate(offset: Offset(0, dy), child: child),
    child: child,
  );
}
