import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:palm_treeal_sdk/app/assets/app_assets.dart';
import 'package:palm_treeal_sdk/app/widgets/palm_rings.dart';
import 'package:palm_treeal_sdk/app/widgets/spinning_palm_rings.dart';

class PalmScannerHand extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: PalmRings.size,
      child: Stack(
        children: [
          const SpinningPalmRings(),
          PalmRings.inset(
            SvgPicture.asset(AppAssets.handPrint, fit: BoxFit.fill),
            top: 0.2024,
            right: 0.2635,
            bottom: 0.2024,
            left: 0.2431,
          ),
        ],
      ),
    ),
  );
}
