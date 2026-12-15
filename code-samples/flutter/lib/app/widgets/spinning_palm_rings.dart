import 'package:flutter/widgets.dart';
import 'package:palm_treeal_sdk/app/widgets/palm_rings.dart';

class SpinningPalmRings extends StatefulWidget {
  const new({this.tone = RingsTone.onDark, this.steps = 4, super.key});

  final RingsTone tone;
  final int steps;

  @override
  State<SpinningPalmRings> createState() => _SpinningPalmRingsState();
}

class _SpinningPalmRingsState extends State<SpinningPalmRings>
    with SingleTickerProviderStateMixin {
  static const _stepDuration = Duration(milliseconds: 1500);
  static const _glowDegrees = [0.0, -70.0, -100.0, -150.0];
  static const _dashedDegrees = [0.0, -90.0, -180.0, -270.0];
  static const _arcsDegrees = [0.0, 45.0, 135.0, 225.0];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _stepDuration * (widget.steps - 1),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Animation<double> _turns(List<double> degrees) => _controller.drive(
    TweenSequence<double>([
      for (var i = 0; i < widget.steps - 1; i++)
        TweenSequenceItem(
          tween: Tween(
            begin: degrees[i] / 360,
            end: degrees[i + 1] / 360,
          ).chain(CurveTween(curve: Curves.easeInOut)),
          weight: 1,
        ),
    ]),
  );

  @override
  Widget build(BuildContext context) => PalmRings(
    tone: widget.tone,
    glowTurns: _turns(_glowDegrees),
    dashedTurns: _turns(_dashedDegrees),
    arcsTurns: _turns(_arcsDegrees),
  );
}
