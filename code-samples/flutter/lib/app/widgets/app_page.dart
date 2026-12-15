import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:palm_treeal_sdk/app/theme/app_colors.dart';
import 'package:palm_treeal_sdk/app/widgets/design_canvas.dart';

class AppPage extends StatelessWidget {
  const new({required this.child, this.dark = true, super.key});

  final bool dark;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    child: Scaffold(
      backgroundColor: dark ? AppColors.primaryDark : AppColors.whiteCloud,
      body: SafeArea(child: DesignCanvas(child: child)),
    ),
  );
}
