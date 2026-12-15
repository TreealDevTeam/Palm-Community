import 'package:flutter/widgets.dart';

class ActionButtonRow extends StatelessWidget {
  const new({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 504),
    child: Row(
      spacing: 24,
      children: [for (final child in children) Expanded(child: child)],
    ),
  );
}
