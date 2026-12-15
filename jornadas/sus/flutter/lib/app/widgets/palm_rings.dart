import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:palm_treeal_sdk/app/assets/app_assets.dart';

enum RingsTone {
  onDark(
    glow: AppAssets.handRingGlow,
    dashed: AppAssets.handRingDashed,
    arcs: AppAssets.handRings,
  ),
  onLight(
    glow: AppAssets.ringGlowDark,
    dashed: AppAssets.ringDashedDark,
    arcs: AppAssets.ringArcsDark,
  ),
  muted(
    glow: AppAssets.ringGlowMuted,
    dashed: AppAssets.ringDashedMuted,
    arcs: AppAssets.ringArcsMuted,
  );

  new({required this.glow, required this.dashed, required this.arcs});

  final String glow;
  final String dashed;
  final String arcs;
}

class PalmRings extends StatelessWidget {
  const new({
    this.tone = RingsTone.onDark,
    this.glowTurns = kAlwaysDismissedAnimation,
    this.dashedTurns = kAlwaysDismissedAnimation,
    this.arcsTurns = kAlwaysDismissedAnimation,
    super.key,
  });

  static const size = 320.0;

  final RingsTone tone;
  final Animation<double> glowTurns;
  final Animation<double> dashedTurns;
  final Animation<double> arcsTurns;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      children: [
        inset(
          RotationTransition(
            turns: glowTurns,
            child: Image.asset(tone.glow, fit: BoxFit.fill),
          ),
          top: 0.0462,
          right: 0.0448,
          bottom: 0.0448,
          left: 0.0462,
        ),
        inset(
          RotationTransition(
            turns: dashedTurns,
            child: SvgPicture.asset(tone.dashed, fit: BoxFit.fill),
          ),
          top: 0.0933,
          right: 0.0933,
          bottom: 0.0933,
          left: 0.0933,
        ),
        inset(
          RotationTransition(
            turns: arcsTurns,
            child: Image.asset(tone.arcs, fit: BoxFit.fill),
          ),
        ),
      ],
    ),
  );

  static Widget inset(
    Widget child, {
    double top = 0,
    double right = 0,
    double bottom = 0,
    double left = 0,
  }) => Positioned(
    top: top * size,
    right: right * size,
    bottom: bottom * size,
    left: left * size,
    child: child,
  );
}
