import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:palm_treeal_sdk/app/assets/app_assets.dart';
import 'package:palm_treeal_sdk/app/widgets/palm_rings.dart';
import 'package:palm_treeal_sdk/app/widgets/spinning_palm_rings.dart';

class RegistrationBadge extends StatefulWidget {
  const new({super.key});

  @override
  State<RegistrationBadge> createState() => _RegistrationBadgeState();
}

class _RegistrationBadgeState extends State<RegistrationBadge> {
  static const _stepDuration = Duration(milliseconds: 1500);
  static const _fadeDuration = Duration(milliseconds: 400);
  static const _icons = [
    _BadgeIcon(AppAssets.handPrint, left: 0.2431, right: 0.2635),
    _BadgeIcon(AppAssets.userIcon, left: 0.2311, right: 0.2516),
    _BadgeIcon(AppAssets.keyIcon, left: 0.3651, right: 0.3655),
  ];
  static const _sequence = [0, 1, 2, 1];

  late final Timer _timer;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      _stepDuration,
      (_) => setState(() => _step = (_step + 1) % _sequence.length),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icon = _icons[_sequence[_step]];
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: PalmRings.size,
        child: Stack(
          children: [
            SpinningPalmRings(steps: _icons.length),
            Positioned.fill(
              child: AnimatedSwitcher(
                duration: _fadeDuration,
                child: Padding(
                  key: ValueKey(icon.asset),
                  padding: EdgeInsets.fromLTRB(
                    icon.left * PalmRings.size,
                    _BadgeIcon.vertical * PalmRings.size,
                    icon.right * PalmRings.size,
                    _BadgeIcon.vertical * PalmRings.size,
                  ),
                  child: SvgPicture.asset(icon.asset, fit: BoxFit.fill),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeIcon {
  const new(this.asset, {required this.left, required this.right});

  static const vertical = 0.2024;

  final String asset;
  final double left;
  final double right;
}
