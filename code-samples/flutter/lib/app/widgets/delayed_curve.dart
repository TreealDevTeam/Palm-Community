import 'package:flutter/animation.dart';

Curve delayedCurve({
  required Duration delay,
  required Duration duration,
  required Curve curve,
}) {
  final total = delay + duration;
  return Interval(delay.inMilliseconds / total.inMilliseconds, 1, curve: curve);
}
