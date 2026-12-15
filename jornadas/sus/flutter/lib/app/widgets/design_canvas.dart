import 'package:flutter/widgets.dart';

class DesignCanvas extends StatelessWidget {
  const new({required this.child, this.designWidth = 720, super.key});

  final double designWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth <= 0 || constraints.maxHeight <= 0) {
        return const SizedBox.shrink();
      }
      final scale = constraints.maxWidth / designWidth;
      return FittedBox(
        fit: BoxFit.fitWidth,
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: designWidth,
          height: constraints.maxHeight / scale,
          child: child,
        ),
      );
    },
  );
}
