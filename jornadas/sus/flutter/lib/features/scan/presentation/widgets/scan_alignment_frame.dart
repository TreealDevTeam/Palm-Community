import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:palm_treeal_sdk/app/assets/app_assets.dart';
import 'package:palm_treeal_sdk/app/theme/app_colors.dart';
import 'package:palm_treeal_sdk/app/widgets/palm_rings.dart';

class ScanAlignmentFrame extends StatefulWidget {
  const new({super.key});

  @override
  State<ScanAlignmentFrame> createState() => _ScanAlignmentFrameState();
}

class _ScanAlignmentFrameState extends State<ScanAlignmentFrame>
    with SingleTickerProviderStateMixin {
  static const _stepDuration = Duration(milliseconds: 1500);
  static const _offsets = [0.0, 1.0, 2.0, 1.0, 0.0];
  static const List<Color> _colors = [
    AppColors.tertiaryLighter,
    AppColors.secondary,
    AppColors.tertiaryLighter,
    AppColors.secondary,
    AppColors.tertiaryLighter,
  ];
  static const _handShift = 6.35;
  static const _lineShift = 0.0596;
  static const _handOrigin = Offset(93.6, 71.1);
  static const _handSize = Size(157.4, 190.5);
  static const _lineThickness = 1.0;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _stepDuration * (_offsets.length - 1),
  )..repeat();

  late final Animation<double> _offset = _controller.drive(
    TweenSequence<double>([
      for (var i = 0; i < _offsets.length - 1; i++)
        TweenSequenceItem(
          tween: Tween(
            begin: _offsets[i],
            end: _offsets[i + 1],
          ).chain(CurveTween(curve: Curves.easeInOut)),
          weight: 1,
        ),
    ]),
  );

  late final Animation<Color?> _lineColor = _controller.drive(
    TweenSequence<Color?>([
      for (var i = 0; i < _colors.length - 1; i++)
        TweenSequenceItem(
          tween: ColorTween(
            begin: _colors[i],
            end: _colors[i + 1],
          ).chain(CurveTween(curve: Curves.easeInOut)),
          weight: 1,
        ),
    ]),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: PalmRings.size,
      child: AnimatedBuilder(
        animation: _controller,
        child: Transform.flip(
          flipX: true,
          child: SvgPicture.asset(AppAssets.handPrintScan, fit: BoxFit.fill),
        ),
        builder: (context, hand) {
          final shift = _offset.value;
          final linePosition =
              (0.5 + _lineShift * (shift - 1)) * PalmRings.size;
          final color = _lineColor.value;
          return Stack(
            children: [
              Positioned(
                left: _handOrigin.dx - _handShift * shift,
                top: _handOrigin.dy - _handShift * shift,
                width: _handSize.width,
                height: _handSize.height,
                child: hand!,
              ),
              const Opacity(opacity: 0.3, child: PalmRings()),
              Positioned(
                left: linePosition,
                top: 0,
                bottom: 0,
                width: _lineThickness,
                child: ColoredBox(color: color!),
              ),
              Positioned(
                top: linePosition,
                left: 0,
                right: 0,
                height: _lineThickness,
                child: ColoredBox(color: color),
              ),
            ],
          );
        },
      ),
    ),
  );
}
