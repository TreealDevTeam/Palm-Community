import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:palm_treeal_sdk/app/assets/app_assets.dart';
import 'package:palm_treeal_sdk/app/widgets/palm_rings.dart';
import 'package:palm_treeal_sdk/app/widgets/spinning_palm_rings.dart';

class UserBadge extends StatelessWidget {
  const new({this.tone = RingsTone.onLight, super.key});

  final RingsTone tone;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: PalmRings.size,
      child: Stack(
        children: [
          SpinningPalmRings(tone: tone),
          PalmRings.inset(
            SvgPicture.asset(
              tone == RingsTone.muted
                  ? AppAssets.userIconMuted
                  : AppAssets.userIcon,
              fit: BoxFit.fill,
            ),
            top: 0.2024,
            right: 0.2416,
            bottom: 0.2024,
            left: 0.2411,
          ),
        ],
      ),
    ),
  );
}
